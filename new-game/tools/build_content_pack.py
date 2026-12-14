#!/usr/bin/env python3
"""Build deterministic, streaming GAE v1 content packs.

The output format is intentionally data-only. The Godot runtime independently
checks the authenticated outer size/hash before parsing this package.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import struct
import sys
import tempfile
from pathlib import Path

MAGIC = b"GAEPACK1"
FORMAT_VERSION = 1
CHUNK_SIZE = 64 * 1024
ALLOWED_EXTENSIONS = {
    "glb", "png", "jpg", "jpeg", "webp", "ogg", "wav", "mp3",
    "json", "csv", "ttf", "otf", "mp4", "webm",
}
SEGMENT_RE = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")
RESERVED_NAMES = {"CON", "PRN", "AUX", "NUL"}
RESERVED_PREFIXES = ("COM", "LPT")


class PackBuildError(Exception):
    pass


def validate_relative_path(relative: str) -> None:
    if not relative or relative.startswith("/") or "\\" in relative or ":" in relative:
        raise PackBuildError(f"unsafe relative path: {relative!r}")
    for segment in relative.split("/"):
        if not segment or segment in {".", ".."} or segment.endswith((".", " ")):
            raise PackBuildError(f"unsafe path segment: {segment!r}")
        if not SEGMENT_RE.fullmatch(segment):
            raise PackBuildError(f"non-portable path segment: {segment!r}")
        stem = segment.split(".", 1)[0].upper()
        if stem in RESERVED_NAMES or (
            len(stem) == 4 and stem.startswith(RESERVED_PREFIXES) and stem[-1] in "123456789"
        ):
            raise PackBuildError(f"reserved Windows device name: {segment!r}")
    extension = Path(relative).suffix.lower().lstrip(".")
    if extension not in ALLOWED_EXTENSIONS:
        raise PackBuildError(f"disallowed content extension: {relative!r}")


def discover_files(source: Path, output: Path) -> list[tuple[str, Path]]:
    source = source.resolve(strict=True)
    output = output.resolve()
    if not source.is_dir():
        raise PackBuildError("input path must be a directory")
    try:
        output.relative_to(source)
    except ValueError:
        pass
    else:
        raise PackBuildError("output file must be outside the input asset directory")

    found: list[tuple[str, Path]] = []
    seen: set[str] = set()
    for current, dirnames, filenames in os.walk(source, topdown=True, followlinks=False):
        current_path = Path(current)
        for name in list(dirnames):
            child = current_path / name
            if child.is_symlink():
                raise PackBuildError(f"symbolic-link directories are not allowed: {child}")
        dirnames.sort(key=str.casefold)
        for name in sorted(filenames, key=str.casefold):
            file_path = current_path / name
            if file_path.is_symlink() or not file_path.is_file():
                raise PackBuildError(f"only regular files are allowed: {file_path}")
            relative = file_path.relative_to(source).as_posix()
            validate_relative_path(relative)
            folded = relative.casefold()
            if folded in seen:
                raise PackBuildError(f"duplicate or case-colliding path: {relative}")
            seen.add(folded)
            found.append((relative, file_path))
    found.sort(key=lambda item: item[0])
    if not found:
        raise PackBuildError("input directory contains no content files")
    return found


def hash_file(path: Path) -> tuple[int, str, tuple[int, int, int]]:
    before = path.stat()
    digest = hashlib.sha256()
    size = 0
    with path.open("rb") as stream:
        while chunk := stream.read(CHUNK_SIZE):
            digest.update(chunk)
            size += len(chunk)
    after = path.stat()
    signature = (after.st_size, after.st_mtime_ns, getattr(after, "st_ino", 0))
    original = (before.st_size, before.st_mtime_ns, getattr(before, "st_ino", 0))
    if signature != original or size != after.st_size:
        raise PackBuildError(f"source file changed while hashing: {path}")
    if size <= 0:
        raise PackBuildError(f"empty content files are not allowed: {path}")
    return size, digest.hexdigest(), signature


def build_pack(source: Path, output: Path, force: bool = False) -> dict[str, object]:
    source = source.resolve(strict=True)
    output = output.resolve()
    if output.exists() and not force:
        raise PackBuildError(f"output already exists (pass --force to replace): {output}")
    output.parent.mkdir(parents=True, exist_ok=True)
    files = discover_files(source, output)

    entries: list[dict[str, object]] = []
    signatures: dict[str, tuple[int, int, int]] = {}
    entries_by_path: dict[str, dict[str, object]] = {}
    offset = 0
    for relative, path in files:
        size, digest, signature = hash_file(path)
        entries.append({
            "path": relative,
            "size_bytes": size,
            "offset": offset,
            "sha256": digest,
        })
        signatures[relative] = signature
        entries_by_path[relative] = entries[-1]
        offset += size

    header = json.dumps(
        {"entries": entries, "format_version": FORMAT_VERSION},
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=True,
    ).encode("utf-8")
    if not header or len(header) > 16 * 1024 * 1024:
        raise PackBuildError("content index exceeds the runtime's 16 MiB metadata limit")

    fd, temporary_name = tempfile.mkstemp(prefix=".gae-build-", suffix=".tmp", dir=output.parent)
    temporary = Path(temporary_name)
    try:
        with os.fdopen(fd, "wb") as destination:
            destination.write(MAGIC)
            destination.write(struct.pack("<Q", len(header)))
            destination.write(header)
            for relative, path in files:
                expected_signature = signatures[relative]
                current = path.stat()
                current_signature = (current.st_size, current.st_mtime_ns, getattr(current, "st_ino", 0))
                if current_signature != expected_signature:
                    raise PackBuildError(f"source file changed before packaging: {path}")
                copied_hash = hashlib.sha256()
                copied_size = 0
                with path.open("rb") as source_stream:
                    while chunk := source_stream.read(CHUNK_SIZE):
                        destination.write(chunk)
                        copied_hash.update(chunk)
                        copied_size += len(chunk)
                expected = entries_by_path[relative]
                if copied_size != expected["size_bytes"] or copied_hash.hexdigest() != expected["sha256"]:
                    raise PackBuildError(f"source file changed during packaging: {path}")
            destination.flush()
            os.fsync(destination.fileno())
        if output.exists() and not force:
            raise PackBuildError(f"output appeared during build (pass --force to replace): {output}")
        os.replace(temporary, output)
    except Exception:
        try:
            temporary.unlink(missing_ok=True)
        finally:
            raise

    outer_hash = hashlib.sha256()
    total_size = 0
    with output.open("rb") as stream:
        while chunk := stream.read(CHUNK_SIZE):
            outer_hash.update(chunk)
            total_size += len(chunk)
    return {
        "format": "GAEPACK1",
        "format_version": FORMAT_VERSION,
        "file": str(output),
        "size_bytes": total_size,
        "sha256": outer_hash.hexdigest(),
        "entry_count": len(entries),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input_directory", type=Path)
    parser.add_argument("output_file", type=Path)
    parser.add_argument("--force", action="store_true", help="replace an existing output file")
    args = parser.parse_args(argv)
    try:
        result = build_pack(args.input_directory, args.output_file, args.force)
    except (OSError, PackBuildError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2
    print(json.dumps(result, sort_keys=True, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
