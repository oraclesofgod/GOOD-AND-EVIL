# Quest objective world interaction

`AGoodAndEvilQuestObjectiveActor` connects an in-world interaction to the quest subsystem's objective completion API.

## Level setup

1. Create a Blueprint child of `AGoodAndEvilQuestObjectiveActor`.
2. Place it on the story object, evidence, destination marker, or other interactable element.
3. Set **Quest Id** to the active quest's ID.
4. Set **Objective Id** to the objective's generated ID. The current quest subsystem generates IDs as `Objective_01`, `Objective_02`, and so on, following the original objective-description order.
5. Ensure the player interaction system calls the `Interact` interface event on the actor.

The actor only completes the configured objective when the quest is active and that objective is still incomplete. Repeated interaction is safe: the quest subsystem rejects an already-completed objective.

## Current boundary

This is source-level integration. It still requires Unreal Header Tool / Unreal Build Tool compilation and a level-based interaction test in UE 5.9. No playable level or packaged build is implied by this addition.
