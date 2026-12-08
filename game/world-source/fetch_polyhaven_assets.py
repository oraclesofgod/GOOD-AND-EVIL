#!/usr/bin/env python3
"""Fetch a small, pinned Poly Haven CC0 source set for the first district."""
from __future__ import annotations

import hashlib
import json
import sys
import urllib.request
import zipfile
from pathlib import Path
from urllib.parse import urlparse

BASE = "https://api.polyhaven.com"
USER_AGENT = "GOOD-AND-EVIL-AssetIntake/1.0"
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else ".build/world-source")
RESOLUTIONS = ("2k", "1k", "4k")

ASSETS = {
    "modular_urban_apartments_facade": ("model", "gltf", "gltf"),
    "street_lamp_01": ("model", "gltf", "gltf"),
    "island_tree_02": ("model", "gltf", "gltf"),
    "sunset_jhbcentral": ("hdri", "hdri", "hdr"),
    "asphalt_01": ("texture", "gltf", "gltf"),
    "concrete_pavers_02": ("texture", "gltf", "gltf"),
    "grass_ground": ("texture", "gltf", "gltf"),
}

def request_json(url: str):
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(req, timeout=90) as response:
        return json.load(response)

def download(url: str, target: Path, expected_md5: str | None = None):
    target.parent.mkdir(parents=True, exist_ok=True)
    if target.exists() and target.stat().st_size:
        digest = hashlib.md5(target.read_bytes()).hexdigest()
        if not expected_md5 or digest == expected_md5:
            print(f"reuse {target} ({target.stat().st_size:,} bytes)")
            return
    req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    part = target.with_suffix(target.suffix + ".part")
    digest = hashlib.md5()
    with urllib.request.urlopen(req, timeout=240) as response, part.open("wb") as out:
        while True:
            chunk = response.read(1024 * 1024)
            if not chunk:
                break
            out.write(chunk)
            digest.update(chunk)
    if expected_md5 and digest.hexdigest().lower() != expected_md5.lower():
        part.unlink(missing_ok=True)
        raise RuntimeError(f"MD5 mismatch for {url}")
    part.replace(target)
    print(f"downloaded {target} ({target.stat().st_size:,} bytes)")

def select_variant(tree, branch: str, file_key: str):
    branch_data = tree.get(branch, {})
    for resolution in RESOLUTIONS:
        node = branch_data.get(resolution, {})
        record = node.get(file_key)
        if isinstance(record, dict) and record.get("url"):
            return resolution, record
    raise RuntimeError(f"No {branch} {file_key} variant found; available={list(branch_data)}")

def save_record(record, directory: Path):
    url = record["url"]
    name = Path(urlparse(url).path).name or "asset.download"
    target = directory / name
    download(url, target, record.get("md5"))
    for relative, child in (record.get("include") or {}).items():
        safe = Path(relative)
        if safe.is_absolute() or ".." in safe.parts:
            raise RuntimeError(f"Unsafe include path from source: {relative}")
        download(child["url"], directory / safe, child.get("md5"))
    if target.suffix.lower() == ".zip":
        extract = directory / (target.stem + "_extracted")
        extract.mkdir(parents=True, exist_ok=True)
        with zipfile.ZipFile(target) as archive:
            for item in archive.infolist():
                p = Path(item.filename)
                if p.is_absolute() or ".." in p.parts:
                    raise RuntimeError(f"Unsafe archive path: {item.filename}")
            archive.extractall(extract)
        print(f"extracted {target} -> {extract}")

def main():
    OUT.mkdir(parents=True, exist_ok=True)
    receipts = []
    for slug, (asset_type, branch, file_key) in ASSETS.items():
        print(f"\n== {slug} ==")
        files = request_json(f"{BASE}/files/{slug}")
        resolution, record = select_variant(files, branch, file_key)
        folder = OUT / slug
        folder.mkdir(parents=True, exist_ok=True)
        save_record(record, folder)
        info = request_json(f"{BASE}/info/{slug}")
        receipt = {
            "id": slug,
            "type": asset_type,
            "resolution": resolution,
            "license": "CC0 1.0 (Poly Haven published asset licence)",
            "author": info.get("authors", {}),
            "name": info.get("name"),
            "source": f"https://polyhaven.com/a/{slug}",
            "file": record.get("url"),
            "size": record.get("size"),
            "md5": record.get("md5"),
            "folder": str(folder),
        }
        (folder / "source_receipt.json").write_text(json.dumps(receipt, indent=2), encoding="utf-8")
        receipts.append(receipt)
    (OUT / "intake_receipts.json").write_text(json.dumps(receipts, indent=2), encoding="utf-8")
    print(f"\nCompleted {len(receipts)} source asset intakes into {OUT}")

if __name__ == "__main__":
    main()
