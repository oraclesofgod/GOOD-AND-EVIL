# NPC dialogue foundation — 2026-12-22

## Delivered runtime contract

- NPCDialogueActor is a reusable interaction component for authored CharacterBody3D NPC scenes. It requires a stable NPC identity and a dialogue ID, and only accepts actors in the player group.
- NPCDialogueDefinition validates branch-based dialogue data before a session begins: stable line/choice IDs, bounded line and choice counts, non-empty text, valid branch targets and reachability from the start line.
- NPCDialogueDirector owns one conversation at a time, publishes versioned domain events for start, line presentation, choice selection and completion, rejects invalid choices and caps transitions to prevent unbounded loops.
- The HUD presents the speaker, line and authored choices in a dialogue panel. It pauses world simulation while the player is choosing and resumes when the conversation ends or is closed.
- The dialogue flow is data-driven and testable without inventing a placeholder NPC mesh or rig.

## Acceptance boundary

This is the first reusable NPC conversation logic/UI slice, not a completed NPC population system. Authored NPC models, approved rigs, collision/navigation scenes, ambient pedestrian behaviour, life schedules, voice, animation and final visual acceptance remain outstanding. The dialogue actor is intended to be attached to an authored NPC CharacterBody3D root once those assets pass review.
