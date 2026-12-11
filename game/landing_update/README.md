# Landing update mini-project

This isolated Godot project keeps the small menu update independent from the full game's global script registry and world assets.

- Main scene: `scenes/landing_page.tscn`
- Menu script: `scripts/landing_page.gd`
- Artwork: `assets/branding/good_and_evil_title_art.jpg`
- Android package: `com.elohims.goodandevil`
- Version: 0.1.8 / version code 10
- Reads the existing `user://good_and_evil_save.cfg` only to detect a saved checkpoint; it does not overwrite or migrate save data.
- Does not contain the world, district, NPCs, gameplay scripts, or gameplay GLBs.
- Used only for commits marked `[LANDING_ONLY]`; full-game builds continue to use `game/`.

Landing APK size limit: 150 MiB. Never distribute a landing build that exceeds it. Investigate the exported APK's largest entries rather than deleting or downscaling visual assets to conceal an export-filter problem.
