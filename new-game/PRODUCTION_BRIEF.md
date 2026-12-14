# GOOD & EVIL — Clean Production Brief

## Product target
A grounded, believable third-person Christian narrative open-world experience for Windows and Android, with iOS considered later. The game renders locally on the player's device; it is not a cloud-streamed game.

## Visual direction
The new production work must be authored independently of the recovered prototype.

- Human protagonist: convincing proportions, face, clothing, materials, rig, and natural locomotion. The character must read clearly at normal gameplay distance.
- Character creation: players can create their own protagonist from a shared, high-quality character foundation. The system is designed for selectable body frame/stature, facial structure, skin tone, hair style/colour, and other supported features. It must not be a single generic hero with superficial colour swaps.
- Camera: deliberate third-person framing, stable follow behavior, useful look control, and no motion that obscures the player or world.
- Environment: coherent street scale, continuous terrain, believable building massing and facades, authored street furniture, readable navigation, and a consistent art direction.
- Lighting: intentional time-of-day mood, readable character separation, plausible material response, and controlled platform-specific cost.
- Presentation: no floating city blocks, disconnected props, placeholder capsule hero, primitive-box city as final art, or mismatched asset styles.

## Platform and renderer direction
- Windows and Android are first-class targets.
- Use Forward+ as the desktop high-quality profile and Godot Mobile as the Android profile, configured per platform in the same project. Compatibility is not the default target and may only be added later as an explicitly tested fallback for devices that cannot run the Mobile renderer.
- The renderer configuration is a production direction, not proof of device performance. Validate actual Android devices and desktop GPUs before locking minimum specifications.
- Scalable quality tiers; do not make Nanite/Lumen requirements the basis of the mobile art pipeline.
- Offline single-player after content installation; local save first, optional sync later.
- Touch, keyboard/mouse, and gamepad are planned input classes.

## Vertical-slice gates
Do not expand into a large world until all gates pass:

1. **Character gate:** approved original customisable character foundation, clear face/body/clothing presentation, rig and locomotion animation review.
2. **Environment gate:** one compact district block with believable ground contact, street scale, building detail, props, lighting, and navigation.
3. **Gameplay gate:** walking, running, camera look, collision, and core interactions feel coherent.
4. **Device gate:** repeatable frame-time, memory, load-time, thermal, and control checks on representative target hardware.
5. **Content gate:** asset provenance and license receipts recorded before integration.

## Evidence standard
Every visual review must use an actual engine render, not a mockup presented as gameplay. Tag screenshots with project, Godot version, commit, actual-render status, and diagnostic/approved status. Record device and quality settings for performance captures.

## Quality-first resource policy
The project will not impose an arbitrary small download-size ceiling that forces visibly weak production assets. We are willing to accept larger installs and optional high-resolution content packs when they materially improve the game. Preserve high-quality source masters and build platform-appropriate runtime variants. Manage memory, load time, frame time, battery and thermal behavior through measured streaming, texture formats, LODs and packaging—not by lowering the authored art standard. File size is an acceptable trade-off, not a quality metric.

No paid asset, subscription, hosting service, or external spend without explicit approval. Prefer original project work and clearly licensed assets; visual fit and licence provenance must both be checked. See [Asset Quality and Content Delivery Policy](docs/ASSET_QUALITY_AND_DELIVERY_POLICY.md).
