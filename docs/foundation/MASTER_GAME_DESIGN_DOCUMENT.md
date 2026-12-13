# GOOD AND EVIL — Master Game Design Document

**Version:** 1.0  
**Status:** Foundation specification  
**Product:** GOOD AND EVIL  
**Genre:** Open-world life simulation / action-adventure / narrative experience  
**Initial platforms:** Android and Windows PC together; iOS is a later platform target.

---

## 1. Product vision

GOOD AND EVIL is an immersive, high-quality, living-world game in which players explore, build a life, form relationships and community, work, encounter stories, make consequential choices and discover multiple realities.

It is **not a simplistic religious teaching game**. Its Christian identity is foundational to its world, moral framework and overarching narrative, while the moment-to-moment experience must stand as a compelling, complete game.

The ambition is a believable, responsive world with memorable characters, meaningful agency, strong storytelling, expressive animation, convincing audio, polished controls and a coherent visual identity.

The game must be honest about its scope. Quality and consistency take priority over map size, feature count or marketing claims.

## 2. Creative principles

1. **A world, not a mission menu.** Locations and people should feel as though they continue to exist beyond the player's immediate presence.
2. **Consequences matter.** Choices, relationships, reputation, commitments and important events can shape later experiences.
3. **The player participates.** The player can explore, move, sit, interact, pick up suitable objects, respond to obstacles and engage with the environment where designed.
4. **People are not props.** NPCs have identities, routines, needs, goals, relationships and reactions within the limits of the simulation.
5. **Multiple realities are part of the fiction.** Physical places, fictional locations and metaphysical/story realities have distinct rules and narrative purposes.
6. **Accessibility and fairness.** Core story progression must not depend on purchases or expensive hardware.
7. **Authenticity over imitation.** Premium games may inform analysis of camera feel, controls, pacing, world density, audio, vehicle handling or multiplayer fairness. GOOD AND EVIL must have its own identity and must not copy protected characters, assets, maps, UI or signature expression.

## 3. Narrative identity and theological care

The Christian identity is central, not decorative. The broad redemptive arc includes Creation, the Fall, human history, Christ's death and resurrection as the central turning point, and humanity's continuing response.

Scripture remains authoritative. Fictional characters, invented dialogue, imagined events and artistic depictions must not be presented as actual biblical events or direct quotations from Scripture. The narrative team must distinguish:
- Biblical text and established biblical claims.
- Interpretive theological positions.
- Original fictional narrative.
- Symbolic or allegorical representations.

The story should be thoughtful, emotionally credible and respectful. It must avoid reducing complex spiritual themes to simplistic combat metaphors or presenting harmful stereotypes as theology.

## 4. World structure

### 4.1 Connected world

The world consists of multiple regions, districts, environments and realities. It is not restricted to one city. A contemporary coastal/tropical district may serve as an early playable location, but it is one part of a larger world.

### 4.2 Recognisable and fictional locations

**Confirmed direction:** include recognisable real-world-inspired locations alongside fictional places.

Real locations must be researched and represented responsibly. Use original or appropriately licensed assets. Avoid implying that fictional incidents occurred at real locations or that real people are involved in fictional wrongdoing.

### 4.3 Multiple realities

**Confirmed concept:** players can explore realities beyond ordinary physical geography, including a fictional interpretation of Hades and story spaces involving temptation.

**Recommended access model:** a combination of ordinary discovery, story-gated entry and rare narrative conditions. Each reality receives a design profile covering:
- Narrative purpose and entry conditions.
- Environment, atmosphere, lighting and visual language.
- Time behaviour and environmental rules.
- Character and NPC presence.
- Audio identity and spatial sound.
- Player abilities, restrictions and interaction rules.
- Consequences, exit conditions and persistence.

The depiction of Hades and other metaphysical concepts must be handled as authored fiction informed by careful theological review, not asserted as a definitive visual description of biblical realities.

## 5. Player experience

The player should feel present in the world. Core experience pillars:

- Responsive third-person movement and camera.
- Walking, running, jumping and context-sensitive traversal.
- Sitting, standing, object interaction and environmental reactions.
- Character identity, clothing and expressive animation.
- Conversations and relationship systems.
- Exploration, discovery, work and life-simulation activities.
- Story missions and unscripted world events.
- Meaningful choices with legible consequences.
- Safe, age-appropriate presentation and community systems.

Controls must be designed separately for touch and keyboard/controller while preserving the same game rules. PC must not be a neglected port; Android must not be a stripped-down afterthought.

## 6. Character and NPC design

### 6.1 Player character

The player character is a fully realised, rigged and animated human—not a capsule, mannequin or temporary placeholder at final acceptance. The character pipeline must support:
- Identity and appearance configuration.
- Body and face proportions within the game's art direction.
- Hair, clothing and materials.
- Locomotion, gestures, reactions and contextual animation.
- Facial expressions and dialogue presentation.
- Device-appropriate levels of detail.

### 6.2 Optional face-likeness creation

**Confirmed direction:** advanced face-likeness creation may be a paid optional feature.

It must never be required for story completion, account security or multiplayer access. Privacy protections are universal, not paid benefits. The feature requires age-appropriate consent, clear explanation, secure processing, data minimisation, deletion/replacement controls and no secondary use of facial images without separate valid permission. Do not treat face likeness as biometric authentication. Availability and processing method remain subject to a privacy, legal and technical review.

### 6.3 NPCs and living-world simulation

NPCs should have authored identities and simulated lives: schedules, destinations, occupations, relationships, needs, preferences and reactions. The game must distinguish:
- Nearby high-detail agents with animation, navigation and interaction.
- Regional agents simulated at reduced fidelity.
- Distant/inactive agents advanced through scheduled state updates.

The goal is a coherent world, not rendering every inhabitant at full detail at all times. NPC autonomy must be bounded by authored world rules, narrative safety and performance budgets.

## 7. Time, events and consequences

**Confirmed:** hybrid world time with controlled offline simulation.

The world clock and simulation state are independent of whether every NPC is actively rendered. When the player leaves, selected schedules and important world processes can advance using bounded simulation. On return, the game may explain significant outcomes through dialogue, a report or a reconstructed cinematic.

The game must not invent consequential events that were not recorded or deterministically derived from valid simulation rules. Important events require persistent records sufficient to explain the outcome.

Example: the player leaves at 4pm and returns when the world clock reads 3am. NPCs may have completed evening routines and gone home. A significant incident involving the player's character may lead to a hospital recovery sequence only if the event was validly simulated and the player's state, safety rules and narrative context support it.

## 8. Game modes and progression

### 8.1 Story mode

Story mode is the core single-player experience and must be playable offline after required content is installed. Local progress is saved on the device. Cloud backup and cross-device transfer occur when online.

### 8.2 Multiplayer

**Confirmed:** multiplayer access combines story progress, skills and character development.

Multiplayer architecture should be anticipated from the beginning, but access is progression-gated. The game must explain unlock requirements. Competitive balance must not equate spending or fictional wealth with automatic superiority. Matchmaking, progression and purchases require fairness review.

Multiplayer is online-only. No feature should be advertised as multiplayer until authoritative server behaviour, reconnects, cheating resistance, moderation and load tests are verified.

### 8.3 Progression

Progression may include story milestones, practical skills, relationships, reputation, resources, property and character development. Progression must remain understandable and fair. Save data and simulation state must be separated from presentation assets.

## 9. Economy and monetisation

**Confirmed:** in-app purchases are part of the product direction.

**Recommended policy for approval:**
- Core story completion is not paywalled.
- Purchases are clearly described and priced.
- Cosmetic and optional presentation content are suitable purchase categories.
- Substantial optional expansions may be sold separately.
- Convenience purchases must not undermine fairness or create coercive pressure.
- Competitive power must not be sold in ways that create pay-to-win outcomes.
- Paid content must not be represented as essential to understand the core story.

All purchases require platform-compliant receipt validation, refund handling, entitlement restoration and child/guardian safeguards. Pricing, age ratings and regional availability must be reviewed before release.

## 10. Downloadable content

The installed game is modular:
- Base package: runtime, essential systems and initial playable content.
- Region packs: additional locations and missions.
- Reality packs: additional authored realities.
- Expansion packs: substantial story chapters and systems.
- Optional quality packs: higher-resolution textures, audio or other assets for supported hardware.

The in-game content manager must show package size, storage requirement, compatibility, price if applicable, version and offline availability. Downloads must resume safely, verify integrity and preserve save compatibility. Already installed content must remain playable offline where the content does not require online services.

## 11. Cinematic and visual explanation

A dedicated Cinematic & Visual Explanation System will support:
- Authored story cinematics.
- In-engine dialogue and camera sequences.
- Event reconstructions based on recorded simulation history.
- Reality introductions and transitions.
- Optional replays or contextual explanations.

The preferred default is engine-rendered content because it can use the actual game world, characters and recorded events. Prerecorded video may be used where it provides a clear quality or performance advantage. AI-generated video is optional tooling, not a runtime dependency and not a substitute for consistent game state.

## 12. Audio and communication

Audio is a core storytelling system:
- Spatial ambience and environmental sound.
- Distinct sound identities for locations and realities.
- Character dialogue, performance and expressive delivery.
- Music with a coherent original identity.
- Contextual sound cues for interaction and consequence.
- Accessibility controls for dialogue, captions and audio levels.

Voice chat, if introduced, requires safety, reporting, blocking, moderation and age-appropriate defaults. It is not required for the initial story release.

## 13. Accessibility and user experience

- Remappable or configurable controls where feasible.
- Touch targets and UI scaling appropriate to device size.
- Subtitles and dialogue readability.
- Adjustable audio levels.
- Graphics presets and safe defaults.
- Clear save, sync, download and update status.
- No misleading progress or connectivity indicators.
- Graceful handling of interruptions, low storage and network loss.

## 14. Platform and release scope

**Confirmed first release target:** Android and PC together; iOS follows later.

The same game identity, narrative, progression rules and core content should be maintained across platforms. Visual fidelity, crowd density, draw distance, texture resolution, effects and simulation detail may scale by hardware tier.

Android compatibility must be determined through an explicit device matrix, not assumptions based on OS version alone. PC compatibility must include minimum/recommended hardware, graphics API, storage, memory and controller/keyboard support. The final published requirements are based on measured builds.

## 15. Out of scope until separately approved

- Merging GOOD AND EVIL with GENESIS.
- Integrating Elohim's Bible production services or identity systems.
- Requiring face-likeness creation.
- Requiring always-online access for story mode.
- Claiming all real-world locations are available at launch.
- Claiming unrestricted persistent MMO simulation at launch.
- AI-generated runtime video as a required dependency.
- Unreviewed user-generated content or open voice chat.

## 16. Product acceptance

A feature is accepted only when:
1. Its behaviour matches the approved design.
2. It is integrated with relevant systems.
3. It has no known release-blocking defects.
4. It meets platform performance and accessibility requirements.
5. It has been tested on target hardware or a documented equivalent.
6. Its data, privacy, licence and security implications are addressed.
7. Evidence is attached to the milestone.

**The game's ambition is large; release scope must remain achievable, coherent and genuinely good.**
