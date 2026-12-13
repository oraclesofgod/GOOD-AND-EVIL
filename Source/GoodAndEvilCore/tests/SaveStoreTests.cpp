#include "GoodAndEvil/SaveStore.h"

#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <string>

using namespace goodandevil;

#define CHECK(condition) do { if (!(condition)) { std::cerr << "CHECK failed at line " << __LINE__ << ": " #condition "\\n"; return EXIT_FAILURE; } } while (false)

int main() {
    const auto root = std::filesystem::temp_directory_path() / "goodandevil-save-store-tests";
    std::error_code ec;
    std::filesystem::remove_all(root, ec);
    std::filesystem::create_directories(root);

    const auto active = root / "slot-01.save";
    SaveStore store(active);

    SaveSnapshot first;
    first.schema_version = 1;
    first.revision = 1;
    first.payload = {'c','h','a','p','t','e','r','-','1'};
    auto write1 = store.Write(first);
    CHECK(write1.status == SaveStatus::Ok);

    auto read1 = store.ReadBest();
    assert(read1.status == SaveStatus::Ok);
    assert(read1.snapshot.revision == 1);
    assert(read1.snapshot.payload == first.payload);

    SaveSnapshot second = first;
    second.revision = 2;
    second.parent_cloud_revision = 7;
    second.payload = {'c','h','a','p','t','e','r','-','2'};
    auto write2 = store.Write(second);
    assert(write2.status == SaveStatus::Ok);
    assert(std::filesystem::exists(store.BackupPath()));

    // Corrupt the active file. Recovery must load revision 1 and leave the
    // damaged active file in place for later diagnostics/recovery handling.
    {
        std::fstream file(active, std::ios::binary | std::ios::in | std::ios::out);
        assert(file.good());
        file.seekp(-1, std::ios::end);
        file.put('X');
    }

    auto recovered = store.ReadBest();
    assert(recovered.status == SaveStatus::RecoveredPrevious);
    assert(recovered.snapshot.revision == 1);
    assert(recovered.snapshot.payload == first.payload);
    assert(std::filesystem::exists(active));

    SaveSnapshot too_large;
    too_large.payload.resize(SaveStore::MaxPayloadBytes + 1u);
    auto rejected = store.Write(too_large);
    assert(rejected.status == SaveStatus::TooLarge);

    std::filesystem::remove_all(root, ec);
    std::cout << "SaveStore tests passed\n";
    return 0;
}
