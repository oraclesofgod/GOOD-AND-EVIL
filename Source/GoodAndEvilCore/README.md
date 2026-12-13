# Portable Save Core

This is the first independently buildable C++ foundation for GOOD AND EVIL. It is deliberately engine-agnostic so its file-format and recovery behaviour can be tested before an Unreal Engine project/build worker is available.

## Build and test

Requires CMake 3.16+ and a C++17 compiler.

    cmake -S Source/GoodAndEvilCore -B build/good-and-evil-core
    cmake --build build/good-and-evil-core --config Release
    ctest --test-dir build/good-and-evil-core --output-on-failure

## Current behaviour

- Writes a versioned binary envelope around an opaque game-state payload.
- Stores schema version, local revision, parent cloud revision, payload length and CRC-32.
- Rejects payloads larger than 64 MiB.
- Writes a temporary file before promoting it to the active path.
- Retains one previous snapshot and can recover it when the active snapshot is unreadable or fails validation.
- Leaves a damaged active file untouched during recovery.

## Explicit limitations

- CRC-32 detects accidental corruption; it is not cryptographic authentication, tamper protection or proof of entitlement.
- The implementation does not encrypt saves.
- It does not yet perform OS-level durable flush/fsync, and filesystem rename guarantees vary by platform. The two-rename promotion sequence has a recoverable backup but is not a fully atomic transaction across sudden power loss.
- It stores opaque payload bytes; gameplay serialization, schema migrations and domain-level validation are not implemented here.
- It is not yet wrapped in Unreal UObjects, FArchive, platform save APIs or a game module.
- Cloud sync, conflict resolution and content delivery are not implemented by this library.

Do not ship this core as a finished player save system until platform-specific crash-consistency, storage lifecycle, migration and device tests pass.
