# Recovered asset package now persisted in clean project — 2026-12-22

The earlier recovery audit described the assets as present under `new-game/assets/recovered_candidate`, but the binaries were only hydrated temporarily by a separate compatibility workflow. This commit corrects that gap: the exact existing Git blob objects are now referenced directly at the documented clean-project paths, without downloading, recompressing or changing their bytes.

The package includes both hero variants, both district variants, the source licence/README records, district environment resource and HDRI. A manifest preserves source snapshot, sizes and explicit review-only status.

A new clean-project regression test imports and instantiates all four GLBs, verifies the hero mesh/skeleton/animation structure, and checks that both district variants retain a substantial mesh inventory. It is a structural/import gate only; it does not approve visual quality, rig deformation, collision, mobile performance or production use.
