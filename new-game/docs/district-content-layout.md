# District content layout contract

The district runtime consumer reads a JSON file from an activated, signed content pack. It does not load remote scripts, scenes, Godot resources, or arbitrary file paths.

The current vertical-slice scene is configured for:

- Pack ID: `district_market_v1`
- Layout asset: `districts/market/layout.json`

## Schema version 1

```json
{
  "schema_version": 1,
  "template_id": "market_district",
  "placements": [
    {
      "instance_id": "market_shop_01",
      "asset_path": "models/market/shopfront_a.glb",
      "position": [-12.0, 0.0, -8.0],
      "rotation": [0.0, 1.5707963, 0.0],
      "scale": [1.0, 1.0, 1.0]
    }
  ]
}
```

## Validation and activation

- `template_id` must resolve through the validated built-in or remote district template catalog.
- Each `instance_id` must be unique and use letters, numbers, underscores or hyphens.
- `asset_path` must be a relative GLB path without traversal segments.
- Position, rotation and scale are three finite numeric components; scale components must be positive.
- Every GLB must already be indexed by the activated content runtime registry.
- Assembly is transactional: if any required model fails, newly staged models are removed and the previous district remains visible.
- When a matching content pack activates, the content updater refreshes registered district consumers automatically.

The example is a contract illustration, not a claim that the referenced production art assets have been created or published. Real pack manifests must list the actual GLB and layout files, with their exact sizes and SHA-256 digests.

## Authoring preflight

Before packaging a district source directory, run the repository preflight from the repository root:

```bash
python new-game/tools/validate_district_content.py path/to/district-pack-source
python new-game/tools/build_content_pack.py path/to/district-pack-source path/to/district-market.gae
```

The preflight checks the layout schema, unique instance IDs, finite transforms, positive scale, referenced model existence, GLB v2 headers and JSON metadata, and rejects external GLB URI references and source-directory escapes. Its regression tests run as part of the existing Python content-pack test discovery. It validates authored input; it does not create art assets or publish/sign a pack.
