#!/usr/bin/env python3
"""Guard the GOOD AND EVIL production reset against prototype/placeholder regressions."""
from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GAME = ROOT / "game"
errors: list[str] = []

def require(condition: bool, message: str) -> None:
    if not condition:
        errors.append(message)

manifest_path = GAME / "assets" / "asset_manifest.json"
try:
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
except Exception as exc:
    print(f"FAIL: cannot read asset manifest: {exc}")
    sys.exit(1)

policy = manifest.get("policy", {})
for key in (
    "legacy_prototypes_runtime_enabled",
    "placeholder_hero_allowed",
    "greybox_world_allowed_as_final",
    "unlicensed_assets_allowed",
    "procedural_blockout_generator_approved_for_final_art",
):
    require(policy.get(key) is False, f"policy {key!r} must remain false")

require(policy.get("asset_visual_review_required_before_approval") is True,
        "visual review must be mandatory")
require(policy.get("license_evidence_required_before_approval") is True,
        "licence evidence must be mandatory")

assets = manifest.get("assets", [])
require(bool(assets), "asset manifest must contain asset records")
for asset in assets:
    asset_id = asset.get("id", "<unknown>")
    license_path = asset.get("license_record", "").replace("res://", "")
    require(bool(license_path), f"{asset_id}: licence record path is required")
    require((GAME / license_path).is_file(),
            f"{asset_id}: licence record is missing: {license_path}")
    if asset.get("status") == "approved":
        require(bool(asset.get("acceptance_evidence")),
                f"{asset_id}: approved status requires explicit acceptance evidence")
        for runtime_key in ("runtime_path", "mobile_runtime_path"):
            runtime_path = asset.get(runtime_key, "").replace("res://", "")
            require(bool(runtime_path) and (GAME / runtime_path).is_file(),
                    f"{asset_id}: approved asset is missing {runtime_key}: {runtime_path}")

require((ROOT / "prototypes" / "threejs" / "FROZEN.md").is_file(),
        "Three.js prototype must remain explicitly frozen")
require((ROOT / "prototypes" / "godot" / "FROZEN.md").is_file(),
        "legacy Godot prototype must remain explicitly frozen")
require((ROOT / "docs" / "PRODUCTION-RESET-AND-ACCEPTANCE.md").is_file(),
        "production reset contract is missing")

for path in GAME.rglob("*"):
    if path.suffix.lower() not in {".gd", ".tscn", ".tres", ".godot", ".json"}:
        continue
    try:
        source = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    require("prototypes/threejs" not in source and "prototypes/godot" not in source,
            f"legacy prototype runtime reference found in {path.relative_to(ROOT)}")

active_workflows = ROOT / ".github" / "workflows"
if active_workflows.exists():
    for workflow in active_workflows.glob("*.y*ml"):
        content = workflow.read_text(encoding="utf-8")
        require("build_golden_hour_district.py" not in content,
                f"frozen blockout generator is still active in {workflow.relative_to(ROOT)}")

if errors:
    for error in errors:
        print(f"FAIL: {error}")
    sys.exit(1)

print("GOOD AND EVIL production contract: PASS")
print(f"Checked {len(assets)} asset records, frozen prototype markers, licence records, and active workflow references.")
