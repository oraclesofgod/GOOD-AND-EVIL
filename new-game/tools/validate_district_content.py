#!/usr/bin/env python3
"""Preflight a district content source directory before GAE packaging."""
from __future__ import annotations

import argparse
import json
import math
import re
import struct
import sys
from pathlib import Path

SAFE_ID = re.compile(r"^[A-Za-z0-9][A-Za-z0-9_-]{0,63}$")
ALLOWED_EXTENSIONS = {
    "glb", "png", "jpg", "jpeg", "webp", "ogg", "wav", "mp3",
    "json", "csv", "ttf", "otf", "mp4", "webm",
}
MAX_LAYOUT_BYTES = 4 * 1024 * 1024
MAX_GLTF_JSON_BYTES = 16 * 1024 * 1024


class DistrictValidationError(Exception):
    pass


def safe_asset_path(value: object) -> str:
    if not isinstance(value, str) or not value or value.startswith("/") or "\\" in value or ":" in value:
        raise DistrictValidationError("asset_path must be a safe relative path")
    parts = value.split("/")
    if any(part in {"", ".", ".."} or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9._-]*", part) for part in parts):
        raise DistrictValidationError(f"unsafe asset_path: {value!r}")
    if Path(value).suffix.lower().lstrip(".") not in ALLOWED_EXTENSIONS:
        raise DistrictValidationError(f"unsupported asset type: {value!r}")
    return value


def finite_vector(value: object, label: str, *, positive: bool = False) -> list[float]:
    if not isinstance(value, list) or len(value) != 3:
        raise DistrictValidationError(f"{label} must be a three-number array")
    result: list[float] = []
    for component in value:
        if isinstance(component, bool) or not isinstance(component, (int, float)) or not math.isfinite(component):
            raise DistrictValidationError(f"{label} must contain only finite numbers")
        number = float(component)
        if positive and number <= 0:
            raise DistrictValidationError(f"{label} components must be positive")
        result.append(number)
    return result


def validate_glb(path: Path) -> None:
    size = path.stat().st_size
    if size < 20:
        raise DistrictValidationError(f"GLB is too small to contain a valid header: {path}")
    with path.open("rb") as stream:
        header = stream.read(20)
        magic, version, declared_length, chunk_length, chunk_type = struct.unpack("<5I", header)
        if magic != 0x46546C67 or version != 2 or declared_length != size:
            raise DistrictValidationError(f"invalid GLB v2 header or declared length: {path}")
        if chunk_type != 0x4E4F534A or chunk_length > MAX_GLTF_JSON_BYTES or 20 + chunk_length > size:
            raise DistrictValidationError(f"invalid or oversized GLB JSON chunk: {path}")
        raw_json = stream.read(chunk_length)
    try:
        document = json.loads(raw_json.rstrip(b" \t\r\n\x00").decode("utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DistrictValidationError(f"invalid GLB JSON document: {path}: {error}") from error
    if not isinstance(document, dict) or not isinstance(document.get("asset"), dict) or document["asset"].get("version") != "2.0":
        raise DistrictValidationError(f"GLB is missing glTF 2.0 asset metadata: {path}")
    # Runtime loader accepts self-contained binary GLBs only. External URI
    # references are rejected here before a pack is ever published.
    def walk(value: object) -> None:
        if isinstance(value, dict):
            for key, child in value.items():
                if key == "uri" and isinstance(child, str):
                    raise DistrictValidationError(f"external GLB URI references are not permitted: {path}")
                walk(child)
        elif isinstance(value, list):
            for child in value:
                walk(child)
    walk(document)


def validate_district(source: Path, layout_relative: str) -> dict[str, object]:
    source = source.resolve(strict=True)
    if not source.is_dir():
        raise DistrictValidationError("district content source must be a directory")
    layout_relative = safe_asset_path(layout_relative)
    if Path(layout_relative).suffix.lower() != ".json":
        raise DistrictValidationError("layout document must be JSON")
    layout_path = source / layout_relative
    if layout_path.is_symlink() or not layout_path.is_file():
        raise DistrictValidationError(f"district layout file is missing or is a symlink: {layout_relative}")
    try:
        layout_path.resolve(strict=True).relative_to(source)
    except (ValueError, FileNotFoundError) as error:
        raise DistrictValidationError("district layout escapes source directory") from error
    if layout_path.stat().st_size > MAX_LAYOUT_BYTES:
        raise DistrictValidationError("district layout exceeds the 4 MiB limit")
    try:
        layout = json.loads(layout_path.read_text(encoding="utf-8"))
    except (UnicodeDecodeError, json.JSONDecodeError) as error:
        raise DistrictValidationError(f"district layout JSON is invalid: {error}") from error
    if not isinstance(layout, dict) or layout.get("schema_version") != 1:
        raise DistrictValidationError("layout schema_version must be 1")
    template_id = layout.get("template_id")
    if not isinstance(template_id, str) or not SAFE_ID.fullmatch(template_id):
        raise DistrictValidationError("layout requires a safe template_id")
    placements = layout.get("placements")
    if not isinstance(placements, list) or not placements:
        raise DistrictValidationError("layout placements must be a non-empty array")

    seen: set[str] = set()
    used_assets: set[str] = set()
    for index, placement in enumerate(placements):
        if not isinstance(placement, dict):
            raise DistrictValidationError(f"placement {index} must be an object")
        instance_id = placement.get("instance_id")
        if not isinstance(instance_id, str) or not SAFE_ID.fullmatch(instance_id) or instance_id in seen:
            raise DistrictValidationError(f"placement {index} requires a unique safe instance_id")
        seen.add(instance_id)
        asset = safe_asset_path(placement.get("asset_path"))
        if Path(asset).suffix.lower() != ".glb":
            raise DistrictValidationError(f"district model must be GLB: {asset}")
        asset_path = source / asset
        if asset_path.is_symlink() or not asset_path.is_file():
            raise DistrictValidationError(f"referenced district GLB is missing or a symlink: {asset}")
        # Ensure the resolved file remains inside the selected pack source.
        try:
            asset_path.resolve(strict=True).relative_to(source)
        except (ValueError, FileNotFoundError) as error:
            raise DistrictValidationError(f"district model escapes source directory: {asset}") from error
        finite_vector(placement.get("position"), f"{instance_id}.position")
        finite_vector(placement.get("rotation"), f"{instance_id}.rotation")
        finite_vector(placement.get("scale"), f"{instance_id}.scale", positive=True)
        validate_glb(asset_path)
        used_assets.add(asset)

    return {
        "valid": True,
        "schema_version": 1,
        "template_id": template_id,
        "placement_count": len(placements),
        "model_count": len(used_assets),
        "layout": layout_relative,
        "models": sorted(used_assets),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source_directory", type=Path)
    parser.add_argument("--layout", default="districts/market/layout.json")
    args = parser.parse_args(argv)
    try:
        report = validate_district(args.source_directory, args.layout)
    except (OSError, DistrictValidationError) as error:
        print(f"ERROR: {error}", file=sys.stderr)
        return 2
    print(json.dumps(report, sort_keys=True, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
