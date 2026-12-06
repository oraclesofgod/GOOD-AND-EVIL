# Hero asset provenance — unresolved

The two GLB files currently present in this directory are:

- `good_and_evil_hero.glb`
- `good_and_evil_hero_mobile.glb`

Their exact source, author, creation process, embedded asset metadata, model lineage, animation provenance and redistribution rights have **not** been established from the records available in this repository.

## Important distinction

A legacy asset-fetch script under `prototypes/threejs/scripts/fetch-polyhaven-assets.mjs` downloads a separate “Casual Man” model from:

- Provider: vinish.dev
- Source page: https://vinish.dev/free-3d-models/people
- Licence stated by the source: Creative Commons Attribution 4.0 (CC BY 4.0)
- Required credit for that model: “Casual Man” by vinish.dev (https://vinish.dev/free-3d-models/), CC BY 4.0

That script's existence does **not** prove that the current hero GLBs are the Casual Man model or derivatives of it. The GLBs must not be assigned that credit or licence until their contents and derivation are verified.

Earlier notes also made claims about other model and motion-capture sources. The supporting source package and complete notices are not present here, so those claims remain unverified.

## Release block

Do not approve or distribute either hero GLB until:
1. The exact source model and author are identified.
2. The exact rig and animation sources are identified.
3. Applicable licences and redistribution rights are recorded.
4. Any changes, generated garments, textures and exports are documented.
5. The model passes the visual, rig, animation, material and Android acceptance gates.

A file being committed to GitHub is not evidence of ownership or permission to redistribute it.
