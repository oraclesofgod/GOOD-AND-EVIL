#!/usr/bin/env python3
"""Generate one non-publishing male or female MPFB 2.0.18 evaluation candidate.

Each foundation is generated with its own body macro, skin and fitted outfit.
Candidates are technical evaluations, not production-approved heroes.
All selected assets are resolved from the pinned official CC0 system pack.
"""
from __future__ import annotations

import importlib
import json
import os
import sys
import traceback
import zipfile
from pathlib import Path

def fail(message: str) -> None:
    raise RuntimeError(message)

def mesh_attachment_diagnostics(basemesh, object_service) -> dict:
    """Capture every evaluated mesh in the Blender scene, including rig siblings.

    MPFB may parent fitted accessories beside the basemesh rather than beneath
    it. Walking only basemesh descendants silently omitted those parts and
    prevented source-space diagnosis of detached hair/eyes.
    """
    import bpy
    from mathutils import Vector

    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    rig = object_service.find_object_of_type_amongst_nearest_relatives(basemesh, "Skeleton")
    head_world = None
    head_bone_name = None
    if rig is not None:
        for bone_name in ("head", "Head", "DEF-head"):
            pose_bone = rig.pose.bones.get(bone_name)
            if pose_bone is not None:
                head_bone_name = bone_name
                head_world = rig.matrix_world @ pose_bone.matrix.translation
                break

    meshes = []
    for obj in bpy.context.scene.objects:
        if obj.type != "MESH":
            continue
        evaluated = obj.evaluated_get(depsgraph)
        evaluated_mesh = evaluated.to_mesh()
        try:
            points = [evaluated.matrix_world @ vertex.co for vertex in evaluated_mesh.vertices]
            if points:
                minimum = [min(point[axis] for point in points) for axis in range(3)]
                maximum = [max(point[axis] for point in points) for axis in range(3)]
                bounds_center = Vector([(minimum[i] + maximum[i]) * 0.5 for i in range(3)])
            else:
                minimum = maximum = bounds_center = None
            material_names = [slot.material.name if slot.material else None for slot in obj.material_slots]
            record = {
                "name": obj.name,
                "object_type": object_service.get_object_type(obj),
                "vertex_count": len(evaluated_mesh.vertices),
                "world_bounds_min": minimum,
                "world_bounds_max": maximum,
                "world_bounds_center": list(bounds_center) if bounds_center is not None else None,
                "world_location": list(obj.matrix_world.translation),
                "world_scale": list(obj.matrix_world.to_scale()),
                "parent_name": obj.parent.name if obj.parent else None,
                "parent_type": obj.parent_type,
                "parent_bone": obj.parent_bone,
                "materials": material_names,
            }
            if head_world is not None and bounds_center is not None:
                record["head_to_bounds_center_distance"] = float((bounds_center - head_world).length)
                record["head_to_object_origin_distance"] = float((obj.matrix_world.translation - head_world).length)
            meshes.append(record)
        finally:
            evaluated.to_mesh_clear()

    return {
        "head_bone_name": head_bone_name,
        "head_bone_world_position": list(head_world) if head_world is not None else None,
        "mesh_scan_scope": "all_scene_mesh_objects",
        "evaluated_meshes": meshes,
    }
def dynamic_import(suffix: str, symbol: str):
    for module_name in list(sys.modules):
        if module_name.endswith(suffix):
            module = importlib.import_module(module_name)
            if hasattr(module, symbol):
                return getattr(module, symbol)
    fail(f"MPFB module/symbol not registered: {suffix}.{symbol}")

def main() -> None:
    if "--" not in sys.argv:
        fail("Expected arguments after --: MPFB source root, output directory and foundation")
    separator = sys.argv.index("--")
    mpfb_root = Path(sys.argv[separator + 1]).resolve()
    output_root = Path(sys.argv[separator + 2]).resolve()
    foundation = sys.argv[separator + 3].lower()
    attachment_profile = sys.argv[separator + 4].lower() if len(sys.argv) > separator + 4 else "clothing-only"
    if foundation not in {"male", "female"}:
        fail(f"Unsupported character foundation: {foundation}")
    output_root.mkdir(parents=True, exist_ok=True)

    import bpy

    # MPFB is installed and enabled as a Blender 4.2 extension by the CI workflow.
    # Resolve its extension-qualified package name rather than assuming a fixed prefix.
    root_module = None
    for module_name in list(sys.modules):
        if module_name.endswith(".mpfb") or module_name == "mpfb":
            root_module = importlib.import_module(module_name)
            break
    if root_module is None:
        bpy.ops.preferences.addon_enable(module="bl_ext.user_default.mpfb")
        for module_name in list(sys.modules):
            if module_name.endswith(".mpfb") or module_name == "mpfb":
                root_module = importlib.import_module(module_name)
                break
    if root_module is None:
        fail("MPFB extension did not load into Blender")
    if tuple(root_module.VERSION) != (2, 0, 18):
        fail(f"Unexpected MPFB version: {root_module.VERSION}")

    HumanService = dynamic_import("mpfb.services.humanservice", "HumanService")
    AssetService = dynamic_import("mpfb.services.assetservice", "AssetService")
    ExportService = dynamic_import("mpfb.services.exportservice", "ExportService")
    ObjectService = dynamic_import("mpfb.services.objectservice", "ObjectService")
    TargetService = dynamic_import("mpfb.services.targetservice", "TargetService")

    AssetService.update_all_asset_lists()

    # Each foundation gets its own body macro, skin and fitted starter outfit.
    # Shared accessories are reused only where the source asset supports them.
    if foundation == "male":
        chosen = {
            "skin": ("skins", "young_african_male.mhmat"),
            "eyes": ("eyes", "low-poly.mhclo", "Eyes"),
            "eyebrows": ("eyebrows", "eyebrow001.mhclo", "Eyebrows"),
            "eyelashes": ("eyelashes", "eyelashes01.mhclo", "Eyelashes"),
            "hair": ("hair", "short01.mhclo", "Hair"),
            "clothing": ("clothes", "male_casualsuit04.mhclo", "Clothes"),
        }
    else:
        chosen = {
            "skin": ("skins", "young_african_female.mhmat"),
            "eyes": ("eyes", "low-poly.mhclo", "Eyes"),
            "eyebrows": ("eyebrows", "eyebrow001.mhclo", "Eyebrows"),
            "eyelashes": ("eyelashes", "eyelashes01.mhclo", "Eyelashes"),
            "hair": ("hair", "braid01.mhclo", "Hair"),
            "clothing": ("clothes", "female_casualsuit01.mhclo", "Clothes"),
        }
    expected_prefix = "male_" if foundation == "male" else "female_"
    if not chosen["clothing"][1].startswith(expected_prefix):
        fail(f"{foundation} foundation must use its independently selected compatible clothing asset")
    expected_skin = "young_african_male.mhmat" if foundation == "male" else "young_african_female.mhmat"
    if chosen["skin"][1] != expected_skin:
        fail(f"{foundation} foundation skin selection does not match its declared source")
    data_root = mpfb_root / "data"
    if not data_root.is_dir():
        fail(f"Installed MPFB data root is missing: {data_root}")

    # CI may override the selected hair asset to evaluate several real source
    # hairstyles independently. Keep the override inside the pinned asset pack.
    hair_override = os.environ.get("GAE_HAIR_ASSET_PATH", "").strip()
    if hair_override:
        hair_path = Path(hair_override).resolve()
        hair_root = (data_root / "hair").resolve()
        if not hair_path.is_file() or hair_path.suffix.lower() != ".mhclo":
            fail(f"Hair override must be an existing .mhclo asset: {hair_path}")
        if hair_root not in hair_path.parents:
            fail(f"Hair override must remain inside the pinned MPFB hair asset folder: {hair_path}")
        chosen["hair"] = ("hair", hair_path.name, "Hair")

    resolved = {}
    for key, value in chosen.items():
        path = AssetService.find_asset_absolute_path(value[1], asset_subdir=value[0])
        if not path or not Path(path).is_file():
            fail(f"Required selected CC0 asset not found: {key} -> {value}")
        resolved[key] = str(Path(path).resolve())

    # Start from a clean scene.
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

    # MPFB applies macro details during create_human(). Configure its macro
    # dictionary first; setting object properties after creation does not
    # reliably rebuild the corresponding shape-key deformations.
    macro = TargetService.get_default_macro_info_dict()
    # MPFB uses 0.0 = fully female and 1.0 = fully male.
    # Keep the mapping explicit to prevent silently reversed body foundations.
    macro["gender"] = 1.0 if foundation == "male" else 0.0
    race = macro.get("race")
    if not isinstance(race, dict):
        fail("Pinned MPFB default macro dictionary has no race sub-dictionary")
    for race_name in ("african", "caucasian", "asian"):
        if race_name in race:
            race[race_name] = 1.0 if race_name == "african" else 0.0
    if not any(name in race for name in ("african", "caucasian", "asian")):
        fail("Pinned MPFB macro dictionary has no supported race controls")
    basemesh = HumanService.create_human(macro_detail_dict=macro)

    HumanService.set_character_skin(
        resolved["skin"], basemesh, skin_type="GAMEENGINE"
    )
    HumanService.add_builtin_rig(basemesh, "game_engine")

    # Keep accessory attachment isolated by profile. This lets CI compare the
    # clean clothing baseline with one accessory category at a time, so a
    # detached hair/face part is traced to its source asset instead of hidden
    # with a runtime transform offset.
    attachment_profiles = {
        "clothing-only": ("clothing",),
        "hair-only": ("hair",),
        "eyes-only": ("eyes",),
        "eyebrows-only": ("eyebrows",),
        "eyelashes-only": ("eyelashes",),
        "all-accessories": ("eyes", "eyebrows", "eyelashes", "hair", "clothing"),
    }
    if attachment_profile not in attachment_profiles:
        fail(f"Unsupported attachment profile: {attachment_profile}")
    attachment_keys = attachment_profiles[attachment_profile]
    for key in attachment_keys:
        _subdir, _filename, asset_type = chosen[key]
        HumanService.add_mhclo_asset(
            resolved[key],
            basemesh,
            asset_type=asset_type,
            material_type="GAMEENGINE",
        )

    # Record evaluated source-space positions before export. Comparing these bounds
    # with the imported Godot result distinguishes a source-fit defect from an
    # export/import transform defect without applying guessed offsets.
    attachment_diagnostics = mesh_attachment_diagnostics(basemesh, ObjectService)

    # Create a clean export copy; preserve the working source scene until export completes.
    export_root = ExportService.create_character_copy(
        basemesh, name_suffix="_good_and_evil_eval"
    )
    export_basemesh = ObjectService.find_object_of_type_amongst_nearest_relatives(
        export_root, "Basemesh"
    )
    if export_basemesh is None:
        fail("MPFB export copy did not contain a Basemesh object")

    ExportService.bake_modifiers_remove_helpers(
        export_basemesh,
        bake_masks=True,
        bake_subdiv=True,
        remove_helpers=True,
        also_proxy=True,
    )

    bpy.ops.object.select_all(action="DESELECT")
    export_root.select_set(True)
    for child in ObjectService.get_list_of_children(export_root):
        child.select_set(True)
    bpy.context.view_layer.objects.active = export_root

    profile_suffix = "" if attachment_profile == "clothing-only" else f"_{attachment_profile.replace(chr(45), chr(95))}"
    glb_path = output_root / f"good_and_evil_{foundation}{profile_suffix}_evaluation.glb"
    result = bpy.ops.export_scene.gltf(
        filepath=str(glb_path),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_skins=True,
        export_morph=True,
        export_animations=False,
    )
    if "FINISHED" not in result or not glb_path.is_file() or glb_path.stat().st_size < 100_000:
        fail(f"glTF export did not produce a valid-sized GLB: {result}")

    # Structural sanity-check of the GLB container and glTF JSON.
    with glb_path.open("rb") as stream:
        header = stream.read(12)
        if len(header) != 12 or header[:4] != b"glTF":
            fail("Export is not a valid GLB header")
        version = int.from_bytes(header[4:8], "little")
        total_length = int.from_bytes(header[8:12], "little")
        if version != 2 or total_length != glb_path.stat().st_size:
            fail("GLB version or declared file length is invalid")
        chunk_header = stream.read(8)
        if len(chunk_header) != 8:
            fail("GLB JSON chunk header is missing")
        chunk_length = int.from_bytes(chunk_header[:4], "little")
        chunk_type = int.from_bytes(chunk_header[4:8], "little")
        if chunk_type != 0x4E4F534A:
            fail("First GLB chunk is not JSON")
        gltf = json.loads(stream.read(chunk_length).decode("utf-8").rstrip(" \t\r\n\0"))

    meshes = gltf.get("meshes", [])
    skins = gltf.get("skins", [])
    nodes = gltf.get("nodes", [])
    if not meshes or not skins:
        fail(f"GLB must contain mesh and skin data; meshes={len(meshes)}, skins={len(skins)}")

    position_accessor_counts = [
        gltf.get("accessors", [])[primitive.get("attributes", {}).get("POSITION", -1)].get("count", 0)
        for mesh in meshes
        for primitive in mesh.get("primitives", [])
        if isinstance(primitive.get("attributes", {}).get("POSITION"), int)
        and 0 <= primitive["attributes"]["POSITION"] < len(gltf.get("accessors", []))
    ]
    morph_target_count = sum(
        len(primitive.get("targets", []))
        for mesh in meshes
        for primitive in mesh.get("primitives", [])
    )
    morph_target_names = [
        name
        for mesh in meshes
        for name in mesh.get("extras", {}).get("targetNames", [])
    ]
    report = {
        "status": "GENERATED_CANDIDATE",
        "approval": "NOT_APPROVED",
        "foundation": foundation,
        "foundation_asset_contract": {
            "body_frame": foundation,
            "independent_clothing_asset": chosen["clothing"][1],
            "independent_skin_asset": chosen["skin"][1],
            "shared_rig_profile_is_unapproved": True,
        },
        "macro_parameters": {
            "gender": float(macro["gender"]),
            "race": dict(race),
        },
        "attachment_profile": attachment_profile,
        "attached_asset_keys": list(attachment_keys),
        "pre_export_attachment_diagnostics": attachment_diagnostics,
        "mpfb_version": "2.0.18",
        "blender_version": bpy.app.version_string,
        "asset_pack": {
            "source": "https://files.makehumancommunity.org/asset_packs/makehuman_system_assets/makehuman_system_assets_cc0.zip",
            "license": "CC0 1.0 as declared by the MakeHuman system asset pack project page",
        },
        "selected_assets": {
            key: {
                "asset_path": value,
                "asset_pack_relative_path": str(Path(value).relative_to(data_root))
                if str(value).startswith(str(data_root)) else Path(value).name,
            }
            for key, value in resolved.items()
        },
        "export": {
            "file": glb_path.name,
            "bytes": glb_path.stat().st_size,
            "gltf_version": gltf.get("asset", {}).get("version"),
            "mesh_count": len(meshes),
            "skin_count": len(skins),
            "node_count": len(nodes),
            "animation_count": len(gltf.get("animations", [])),
            "position_vertex_count": sum(position_accessor_counts),
            "morph_target_count": morph_target_count,
            "morph_target_names": morph_target_names,
            "has_morph_targets": morph_target_count > 0,
        },
        "limitations": [
            "This is a technical evaluation candidate, not approved hero art.",
            "No locomotion animation clips were included in this evaluation generation.",
            "Foundation-specific mesh quality and rig compatibility require separate visual and deformation review.",
            "Visual inspection, deformation tests and Godot import validation remain required.",
            "Facial customisation and modular part compatibility are not yet approved.",
        ],
    }
    (output_root / "provenance.json").write_text(
        json.dumps(report, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(report, indent=2))

try:
    main()
except Exception:
    traceback.print_exc()
    raise
