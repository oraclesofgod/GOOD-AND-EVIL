#!/usr/bin/env python3
"""Inspect the pinned MakeHuman system-assets archive before any character generation.

This is a non-destructive preflight: it never extracts or modifies third-party assets.
"""
from __future__ import annotations

import hashlib
import json
import sys
import tomllib
import zipfile
from pathlib import Path

ARCHIVE = Path(sys.argv[1])
MPFB_ROOT = Path(sys.argv[2])
OUT = Path(sys.argv[3])
EXPECTED_VERSION = "2.0.18"
CATEGORY_EXTENSIONS = {
    "clothes": {".mhclo"},
    "hair": {".mhclo"},
    "eyes": {".mhclo"},
    "eyebrows": {".mhclo"},
    "eyelashes": {".mhclo"},
    "skins": {".mhmat"},
    "poses": {".bvh"},
}

def fail(message: str) -> None:
    raise SystemExit(f"PRECHECK FAILED: {message}")

if not ARCHIVE.is_file() or ARCHIVE.stat().st_size < 10_000_000:
    fail(f"Asset archive missing or unexpectedly small: {ARCHIVE}")

manifest_path = MPFB_ROOT / "src/mpfb/blender_manifest.toml"
asset_service_path = MPFB_ROOT / "src/mpfb/services/assetservice.py"
human_service_path = MPFB_ROOT / "src/mpfb/services/humanservice.py"
rig_path = MPFB_ROOT / "src/mpfb/data/rigs/standard/rig.game_engine.json"
for required in (manifest_path, asset_service_path, human_service_path, rig_path):
    if not required.is_file():
        fail(f"Pinned MPFB source is missing required file: {required}")

manifest = tomllib.loads(manifest_path.read_text(encoding="utf-8"))
if manifest.get("version") != EXPECTED_VERSION or manifest.get("id") != "mpfb":
    fail(f"MPFB manifest mismatch: {manifest.get('id')} {manifest.get('version')}")

asset_service = asset_service_path.read_text(encoding="utf-8")
human_service = human_service_path.read_text(encoding="utf-8")
required_api = {
    "AssetService.update_all_asset_lists": "def update_all_asset_lists(" in asset_service,
    "AssetService.get_asset_list": "def get_asset_list(" in asset_service,
    "HumanService.create_human": "def create_human(" in human_service,
    "HumanService.add_builtin_rig": "def add_builtin_rig(" in human_service,
    "HumanService.add_mhclo_asset": "def add_mhclo_asset(" in human_service,
    "HumanService.set_character_skin": "def set_character_skin(" in human_service,
}
for name, present in required_api.items():
    if not present:
        fail(f"Pinned API entry point missing: {name}")
if "def install_asset_pack_zip(" in asset_service:
    fail("Unexpected install_asset_pack_zip API appeared; review the pinned API contract.")

digest = hashlib.sha256(ARCHIVE.read_bytes()).hexdigest()
categories: dict[str, list[str]] = {key: [] for key in CATEGORY_EXTENSIONS}
license_files: list[str] = []
with zipfile.ZipFile(ARCHIVE) as archive:
    bad_member = archive.testzip()
    if bad_member:
        fail(f"Corrupt ZIP member: {bad_member}")
    for info in archive.infolist():
        if info.is_dir():
            continue
        path = Path(info.filename)
        parts = {part.lower() for part in path.parts}
        suffix = path.suffix.lower()
        if "license" in path.name.lower() or "licence" in path.name.lower() or "readme" in path.name.lower():
            license_files.append(info.filename)
        for category, extensions in CATEGORY_EXTENSIONS.items():
            if category in parts and suffix in extensions:
                categories[category].append(info.filename)

counts = {key: len(values) for key, values in categories.items()}
# A usable starter set must expose clothing, hair and a skin material. Do not
# silently substitute assets from another category or another source.
for required in ("clothes", "hair", "skins"):
    if not categories[required]:
        fail(f"Archive contains no discoverable {required} assets; inspected {counts}")

report = {
    "status": "PRECHECK_PASSED",
    "mpfb": {
        "version": manifest["version"],
        "minimum_blender": manifest.get("blender_version_min"),
        "source": "https://github.com/makehumancommunity/mpfb2/tree/v2.0.18",
        "game_engine_rig_present": True,
        "api_checks": required_api,
        "install_asset_pack_zip_present": False,
    },
    "asset_pack": {
        "source": "https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip",
        "sha256": digest,
        "bytes": ARCHIVE.stat().st_size,
        "category_counts": counts,
        "license_readme_entries": sorted(license_files),
        "examples": {key: values[:12] for key, values in categories.items()},
    },
    "note": "Archive/API preflight only. No model was generated, exported, imported or approved.",
}
OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
print(json.dumps(report, indent=2))
