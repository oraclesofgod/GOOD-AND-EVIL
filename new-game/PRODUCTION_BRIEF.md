# GOOD & EVIL — Clean Production Brief

## Product target

A grounded, believable third-person Christian narrative open-world experience for Windows and Android, with iOS considered later. The game renders locally on the player's device; it is not a cloud-streamed game.

## Visual direction

The new production work must be authored independently of the recovered prototype.

- Human protagonist: convincing proportions, face, clothing, materials, rig, and natural locomotion. The character must read clearly at normal gameplay distance.
- Camera: deliberate third-person framing, stable follow behavior, useful look control, and no motion that obscures the player or world.
- Environment: coherent street scale, continuous terrain, believable building massing and facades, authored street furniture, readable navigation, and a consistent art direction.
- Lighting: intentional time-of-day mood, readable character separation, plausible material response, and controlled mobile cost.
- Presentation: no floating city blocks, disconnected props, placeholder capsule hero, primitive-box city as final art, or mismatched asset styles.

## Platform and performance direction

- Windows and Android are first-class targets.
- GL Compatibility is the initial renderer baseline for broad device reach; renderer choice remains subject to measured visual/performance evidence.
- Scalable quality tiers; avoid making Nanite/Lumen requirements the basis of the mobile art pipeline.
- Offline single-player after content installation; local save first, optional sync later.
- Touch, keyboard/mouse, and gamepad are planned input classes.

## Vertical-slice gates

Do not expand into a large world until all gates pass:

1. **Character gate:** approved original character asset, clear face/body/clothing presentation, rig and locomotion animation review.
2. **Environment gate:** one compact district block with believable ground contact, street scale, building detail, props, lighting, and navigation.
3. **Gameplay gate:** walking, running, camera look, collision, and core interactions feel coherent.
4. **Device gate:** repeatable frame-time, memory, load-time, thermal, and control checks on representative target hardware.
5. **Content gate:** asset provenance and license receipts recorded before integration.

## Evidence standard

Every visual review must use an actual engine render, not a mockup presented as gameplay. Tag screenshots with project, Godot version, commit, actual-render status, and diagnostic/approved status. Record device and quality settings for performance captures.

## Resource discipline

No paid asset, subscription, hosting service, or external spend without explicit approval. Prefer original project work and clearly licensed free assets. A free asset is not automatically suitable; visual fit and license provenance must both be checked.
