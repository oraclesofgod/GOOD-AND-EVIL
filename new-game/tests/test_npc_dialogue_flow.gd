extends SceneTree

const NPCActorScene = preload("res://scenes/npc/npc_dialogue_actor.tscn")
const HUDScene = preload("res://scenes/ui/vertical_slice_hud.tscn")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var event_bus := root.get_node("DomainEvents")
	var director := root.get_node("DialogueDirector")
	if director.call("is_dialogue_active"):
		director.call("close_dialogue")
	paused = false
	var sequence_before := int(event_bus.call("current_sequence"))
	var world := Node3D.new()
	world.name = "DialogueTestWorld"
	root.add_child(world)
	var player := CharacterBody3D.new()
	player.name = "Player"
	player.add_to_group("player")
	world.add_child(player)
	var hud := HUDScene.instantiate()
	world.add_child(hud)
	await process_frame
	var actor := NPCActorScene.instantiate()
	actor.npc_id = "resident_001"
	actor.dialogue_id = "street_greeting"
	actor.dialogue_definition = _valid_dialogue()
	world.add_child(actor)
	await process_frame
	if not _expect(actor is CharacterBody3D and actor.get_node_or_null("CollisionShape3D") is CollisionShape3D, "The reusable NPC scene must expose a physical interaction body."):
		_finish(world, director)
		return
	if not _expect(actor.get_node_or_null("NavigationAgent3D") is NavigationAgent3D, "The reusable NPC scene must include its navigation integration point."):
		_finish(world, director)
		return
	if not _expect(actor.find_children("*", "MeshInstance3D", true, false).is_empty(), "The reusable actor base must not ship a fake visual placeholder."):
		_finish(world, director)
		return
	if not _expect(actor.interact(player), "A valid player interaction must start the NPC dialogue."):
		_finish(world, director)
		return
	if not _expect(bool(director.call("is_dialogue_active")), "Dialogue director must own the active conversation."):
		_finish(world, director)
		return
	if not _expect(paused, "The dialogue UI must pause world simulation while choices are active."):
		_finish(world, director)
		return
	var panel: PanelContainer = hud.get_node("DialoguePanel")
	if not _expect(panel.visible, "The dialogue panel must become visible when a conversation starts."):
		_finish(world, director)
		return
	var text_label: Label = panel.get_node("DialogueContent/DialogueText")
	if not _expect(text_label.text == "Good evening. Have you just arrived in the district?", "The first authored dialogue line must be presented."):
		_finish(world, director)
		return
	if not _expect(not bool(director.call("select_choice", "not_a_choice")), "Unknown dialogue choices must be rejected without advancing the session."):
		_finish(world, director)
		return
	var choices: VBoxContainer = panel.get_node("DialogueContent/DialogueChoices")
	if not _expect(choices.get_child_count() == 2, "Both valid first-line choices must be displayed."):
		_finish(world, director)
		return
	var ask_button := choices.get_child(0) as Button
	ask_button.emit_signal("pressed")
	if not _expect(str(director.call("get_current_line_id")) == "work", "Selecting a branch must advance to the referenced dialogue line."):
		_finish(world, director)
		return
	if not _expect(text_label.text == "I keep the market stalls organised and help new residents find their way.", "The selected branch text must replace the previous line."):
		_finish(world, director)
		return
	choices = panel.get_node("DialogueContent/DialogueChoices")
	if not _expect(choices.get_child_count() == 1, "The second line must expose its single authored response."):
		_finish(world, director)
		return
	var thanks_button := choices.get_child(0) as Button
	thanks_button.emit_signal("pressed")
	if not _expect(not bool(director.call("is_dialogue_active")), "A terminal response must complete and clear the conversation."):
		_finish(world, director)
		return
	if not _expect(not panel.visible and not paused, "Completing dialogue must hide the panel and resume the world."):
		_finish(world, director)
		return
	if not _expect(int(event_bus.call("current_sequence")) - sequence_before == 6, "Dialogue start, line, choice, branch, choice and completion events must publish exactly once."):
		_finish(world, director)
		return
	var invalid_actor := NPCActorScene.instantiate()
	invalid_actor.npc_id = "resident_invalid"
	invalid_actor.dialogue_id = "broken_dialogue"
	invalid_actor.dialogue_definition = {
		"start_line_id": "hello",
		"lines": [{
			"id": "hello",
			"text": "This branch is broken.",
			"choices": [{"id": "broken_choice", "text": "Go nowhere", "next_line_id": "missing_line"}]
		}]
	}
	world.add_child(invalid_actor)
	if not _expect(not invalid_actor.interact(player), "Dialogue definitions with missing branch targets must fail closed."):
		_finish(world, director)
		return
	var non_player := CharacterBody3D.new()
	world.add_child(non_player)
	if not _expect(not actor.interact(non_player), "NPC conversations must reject actors outside the player group."):
		_finish(world, director)
		return
	if not _expect(actor.interact(player), "A completed conversation may be started again."):
		_finish(world, director)
		return
	if not _expect(bool(director.call("close_dialogue")), "An active dialogue may be closed safely."):
		_finish(world, director)
		return
	if not _expect(not paused, "Closing dialogue must release the pause owned by the dialogue UI."):
		_finish(world, director)
		return
	print("PASS: NPC dialogue validation, player-only interaction, branching choices, domain events, UI presentation and pause/resume.")
	_finish(world, director, 0)

func _valid_dialogue() -> Dictionary:
	return {
		"start_line_id": "greeting",
		"lines": [
			{
				"id": "greeting",
				"text": "Good evening. Have you just arrived in the district?",
				"choices": [
					{"id": "ask_work", "text": "What do you do around here?", "next_line_id": "work"},
					{"id": "say_goodbye", "text": "Goodbye.", "next_line_id": ""}
				]
			},
			{
				"id": "work",
				"text": "I keep the market stalls organised and help new residents find their way.",
				"choices": [
					{"id": "thank_resident", "text": "Thanks for explaining.", "next_line_id": ""}
				]
			}
		]
	}

func _finish(world: Node, director: Node, exit_code: int = 1) -> void:
	if director.call("is_dialogue_active"):
		director.call("close_dialogue")
	paused = false
	world.queue_free()
	await process_frame
	quit(exit_code)

func _expect(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("NPC DIALOGUE TEST FAILURE: " + message)
	return false
