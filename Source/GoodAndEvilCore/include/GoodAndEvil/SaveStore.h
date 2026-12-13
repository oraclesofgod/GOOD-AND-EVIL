#pragma once

#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <string>
#include <vector>

namespace goodandevil {

struct SaveSnapshot {
    std::uint32_t schema_version = 1;
    std::uint64_t revision = 0;
    std::uint64_t parent_cloud_revision = 0;
    std::vector<std::uint8_t> payload;
};

enum class SaveStatus {
    Ok,
    RecoveredPrevious,
    InvalidArgument,
    TooLarge,
    IoError,
    Corrupt,
    UnsupportedVersion
};

struct SaveResult {
    SaveStatus status = SaveStatus::IoError;
    std::string message;
    explicit operator bool() const noexcept {
        return status == SaveStatus::Ok || status == SaveStatus::RecoveredPrevious;
    }
};

struct LoadResult {
    SaveStatus status = SaveStatus::IoError;
    SaveSnapshot snapshot;
    std::filesystem::path source;
    std::string message;
    explicit operator bool() const noexcept {
        return status == SaveStatus::Ok || status == SaveStatus::RecoveredPrevious;
    }
};

// Stores opaque game payloads. Integrity checks detect accidental corruption;
// they are NOT authentication and must never establish ownership or entitlement.
class SaveStore final {
public:
    static constexpr std::uint32_t FormatVersion = 1;
    static constexpr std::size_t MaxPayloadBytes = 64u * 1024u * 1024u;

    explicit SaveStore(std::filesystem::path active_file);

    SaveResult Write(const SaveSnapshot& snapshot) const;
    LoadResult ReadBest() const;

    const std::filesystem::path& ActivePath() const noexcept { return active_file_; }
    std::filesystem::path BackupPath() const;

private:
    std::filesystem::path active_file_;
};

} // namespace goodandevil
