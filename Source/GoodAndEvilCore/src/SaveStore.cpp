#include "GoodAndEvil/SaveStore.h"

#include <array>
#include <fstream>
#include <limits>
#include <system_error>

namespace goodandevil {
namespace {

constexpr std::array<std::uint8_t, 8> Magic{{'G','A','E','S','A','V','E','1'}};
constexpr std::uint32_t HeaderBytes = 8u + 4u + 4u + 8u + 8u + 8u + 4u;

void Put32(std::ostream& out, std::uint32_t value) {
    for (unsigned i = 0; i < 4; ++i) out.put(static_cast<char>((value >> (i * 8u)) & 0xffu));
}
void Put64(std::ostream& out, std::uint64_t value) {
    for (unsigned i = 0; i < 8; ++i) out.put(static_cast<char>((value >> (i * 8u)) & 0xffu));
}
bool Get32(std::istream& in, std::uint32_t& value) {
    value = 0;
    for (unsigned i = 0; i < 4; ++i) {
        const int c = in.get();
        if (c == EOF) return false;
        value |= static_cast<std::uint32_t>(static_cast<unsigned char>(c)) << (i * 8u);
    }
    return true;
}
bool Get64(std::istream& in, std::uint64_t& value) {
    value = 0;
    for (unsigned i = 0; i < 8; ++i) {
        const int c = in.get();
        if (c == EOF) return false;
        value |= static_cast<std::uint64_t>(static_cast<unsigned char>(c)) << (i * 8u);
    }
    return true;
}

std::uint32_t Crc32(const std::vector<std::uint8_t>& bytes) {
    std::uint32_t crc = 0xffffffffu;
    for (const auto byte : bytes) {
        crc ^= byte;
        for (unsigned bit = 0; bit < 8; ++bit) {
            const std::uint32_t mask = 0u - (crc & 1u);
            crc = (crc >> 1u) ^ (0xedb88320u & mask);
        }
    }
    return ~crc;
}

SaveResult WriteCandidate(const std::filesystem::path& path, const SaveSnapshot& snapshot) {
    std::ofstream out(path, std::ios::binary | std::ios::trunc);
    if (!out) return {SaveStatus::IoError, "Could not open temporary save for writing."};

    out.write(reinterpret_cast<const char*>(Magic.data()), static_cast<std::streamsize>(Magic.size()));
    Put32(out, SaveStore::FormatVersion);
    Put32(out, snapshot.schema_version);
    Put64(out, snapshot.revision);
    Put64(out, snapshot.parent_cloud_revision);
    Put64(out, static_cast<std::uint64_t>(snapshot.payload.size()));
    Put32(out, Crc32(snapshot.payload));
    if (!snapshot.payload.empty()) {
        out.write(reinterpret_cast<const char*>(snapshot.payload.data()),
                  static_cast<std::streamsize>(snapshot.payload.size()));
    }
    out.flush();
    if (!out) return {SaveStatus::IoError, "Writing the temporary save failed."};
    out.close();
    if (!out) return {SaveStatus::IoError, "Closing the temporary save failed."};
    return {SaveStatus::Ok, "Temporary snapshot written."};
}

LoadResult ReadOne(const std::filesystem::path& path) {
    std::ifstream in(path, std::ios::binary);
    if (!in) return {SaveStatus::IoError, {}, path, "Save file could not be opened."};

    std::array<std::uint8_t, 8> magic{};
    in.read(reinterpret_cast<char*>(magic.data()), static_cast<std::streamsize>(magic.size()));
    if (!in || magic != Magic) return {SaveStatus::Corrupt, {}, path, "Save header is invalid."};

    std::uint32_t format = 0, schema = 0, crc = 0;
    std::uint64_t revision = 0, parent = 0, payload_size = 0;
    if (!Get32(in, format) || !Get32(in, schema) || !Get64(in, revision) ||
        !Get64(in, parent) || !Get64(in, payload_size) || !Get32(in, crc)) {
        return {SaveStatus::Corrupt, {}, path, "Save header is incomplete."};
    }
    if (format != SaveStore::FormatVersion) {
        return {SaveStatus::UnsupportedVersion, {}, path, "Save container version is unsupported."};
    }
    if (payload_size > SaveStore::MaxPayloadBytes ||
        payload_size > static_cast<std::uint64_t>(std::numeric_limits<std::size_t>::max())) {
        return {SaveStatus::Corrupt, {}, path, "Save payload exceeds the supported size limit."};
    }

    SaveSnapshot snapshot;
    snapshot.schema_version = schema;
    snapshot.revision = revision;
    snapshot.parent_cloud_revision = parent;
    snapshot.payload.resize(static_cast<std::size_t>(payload_size));
    if (!snapshot.payload.empty()) {
        in.read(reinterpret_cast<char*>(snapshot.payload.data()),
                static_cast<std::streamsize>(snapshot.payload.size()));
    }
    if (!in) return {SaveStatus::Corrupt, {}, path, "Save payload is truncated."};
    if (in.peek() != EOF) return {SaveStatus::Corrupt, {}, path, "Save contains unexpected trailing data."};
    if (Crc32(snapshot.payload) != crc) {
        return {SaveStatus::Corrupt, {}, path, "Save payload integrity check failed."};
    }
    return {SaveStatus::Ok, std::move(snapshot), path, "Save snapshot loaded."};
}

} // namespace

SaveStore::SaveStore(std::filesystem::path active_file) : active_file_(std::move(active_file)) {}

std::filesystem::path SaveStore::BackupPath() const {
    auto path = active_file_;
    path += ".previous";
    return path;
}

SaveResult SaveStore::Write(const SaveSnapshot& snapshot) const {
    if (active_file_.empty()) return {SaveStatus::InvalidArgument, "Active save path is empty."};
    if (snapshot.schema_version == 0) return {SaveStatus::InvalidArgument, "Schema version must be non-zero."};
    if (snapshot.payload.size() > MaxPayloadBytes) return {SaveStatus::TooLarge, "Payload exceeds 64 MiB limit."};

    std::error_code ec;
    const auto parent = active_file_.parent_path();
    if (!parent.empty()) {
        std::filesystem::create_directories(parent, ec);
        if (ec) return {SaveStatus::IoError, "Could not create save directory: " + ec.message()};
    }

    auto temp = active_file_;
    temp += ".tmp";
    auto write = WriteCandidate(temp, snapshot);
    if (!write) {
        std::filesystem::remove(temp, ec);
        return write;
    }

    const auto backup = BackupPath();
    const bool had_active = std::filesystem::exists(active_file_, ec) && !ec;
    if (had_active) {
        std::filesystem::remove(backup, ec);
        ec.clear();
        std::filesystem::rename(active_file_, backup, ec);
        if (ec) {
            std::filesystem::remove(temp, ec);
            return {SaveStatus::IoError, "Could not preserve the previous save before promotion."};
        }
    }

    std::filesystem::rename(temp, active_file_, ec);
    if (ec) {
        const auto promotion_error = ec.message();
        if (had_active) {
            std::error_code restore_error;
            std::filesystem::rename(backup, active_file_, restore_error);
        }
        std::filesystem::remove(temp, ec);
        return {SaveStatus::IoError, "Could not promote the new save: " + promotion_error};
    }
    return {SaveStatus::Ok, "Save snapshot committed; previous snapshot retained when available."};
}

LoadResult SaveStore::ReadBest() const {
    const auto active = ReadOne(active_file_);
    if (active.status == SaveStatus::Ok) return active;

    const auto backup = ReadOne(BackupPath());
    if (backup.status == SaveStatus::Ok) {
        return {SaveStatus::RecoveredPrevious, backup.snapshot, backup.source,
                "Active save was unavailable or invalid; loaded the previous verified snapshot. The active file was left untouched."};
    }
    if (active.status == SaveStatus::UnsupportedVersion) return active;
    if (backup.status == SaveStatus::UnsupportedVersion) return backup;
    if (active.status == SaveStatus::Corrupt || backup.status == SaveStatus::Corrupt) {
        return {SaveStatus::Corrupt, {}, active_file_, "Neither the active nor previous save could be validated."};
    }
    return {SaveStatus::IoError, {}, active_file_, "No readable active or previous save was found."};
}

} // namespace goodandevil
