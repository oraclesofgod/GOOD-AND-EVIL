# Quest Trigger Actor

`AGoodAndEvilQuestTriggerActor` connects a world interaction to the quest subsystem.

## Authoring

Create a Blueprint child of `AGoodAndEvilQuestTriggerActor` and set:
- Quest ID (stable unique name)
- Quest title and description
- Objective descriptions
- Whether the trigger should ignore an already completed quest

Place it in a level and provide a collision/visual component in the Blueprint. The existing character interaction trace can call its world-interactable interface.

## Runtime behavior

When a valid player interacts within the base interactable's configured range, the actor asks the GameInstance quest subsystem to start the configured quest. The interaction event is fired only if quest start succeeds.

## Verification gate

This source has not yet been compiled by UE 5.9 or tested in a level. It does not yet display a quest UI or automatically complete objectives from arbitrary world events; those must be connected by the level's Blueprint/gameplay logic.
