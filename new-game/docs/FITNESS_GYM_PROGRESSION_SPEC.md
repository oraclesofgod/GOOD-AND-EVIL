# Fitness, Gym and Physique Progression — Design Contract

Status: design specification only. No gym scene, workout interaction, fitness progression logic or physique morph integration is implemented yet.

## Player promise

The gym is a usable part of the city and the character's life. Players can choose training activities, build fitness-related gameplay attributes over time and optionally see gradual changes in their character's appearance. This is a character-development system, not a body-rating system.

## Separate progression tracks

**Gameplay attributes** represent what the character can do:
- Strength: relevant to supported physical interactions and tasks.
- Stamina: affects sustained activity and recovery within the game's rules.
- Conditioning: represents general training adaptation and activity tolerance.
- Skill/proficiency: improves through practice of a specific activity where appropriate.

**Appearance profile** represents how the player has chosen their character to look:
- Foundation-specific body proportions.
- Supported physique/muscle-definition morph weights.
- Player-selected appearance adjustments.

These are separate saved data. High strength does not require a particular visible body shape; a player can keep their chosen appearance while progressing gameplay attributes.

## Workout loop

1. Enter a gym or another supported training location.
2. Choose an available activity and its intended focus.
3. Complete a short, readable interaction or minigame appropriate to the activity.
4. Receive bounded progression based on participation and the character's current progression state.
5. See a clear summary of attribute changes; appearance changes, if enabled, are gradual and optional.
6. Rest/recovery and activity variety prevent one repeated action from becoming the only optimal route.

The first implementation should use a small number of meaningful activities and a reliable progression loop rather than a large collection of decorative machines.

## Visual physique response

- Use authored blend shapes/morph targets for the male and female foundations separately.
- The art team defines the valid range and appearance response for each foundation; the game does not invent arbitrary anatomy through runtime scaling.
- Changes are gradual, capped and reversible. Players can pause automatic visual adaptation or choose manual appearance control.
- Training never forces a body type, changes the selected foundation, or removes previously selected appearance options.
- The system should represent varied, plausible character development without declaring one body shape superior.

## Clothing and animation compatibility

Every supported physique morph must be tested with the clothing catalogue and animation set. Clothing declares the morph range it supports. If a combination is not safe, the game must constrain that combination or provide a compatible garment variant; it must not ship known severe clipping as a placeholder.

## Persistence and testing

- Save workout history, gameplay attributes and appearance morph values as separate versioned fields.
- Test progression boundaries, save/load, reversibility, repeated workouts, inactivity and profile migration.
- Validate representative minimum, midpoint and maximum morph states on both character foundations.
- Test clothing and locomotion at those states before enabling the morph in the player-facing creator.
- Do not claim this system is implemented until the gym interaction, progression logic, persistence and visual response all pass in Godot.

## Scope boundary

This specification does not authorize paid fitness boosts, loot boxes or paywalled core progression. Core training and character progression are gameplay systems, not monetisation gates.
