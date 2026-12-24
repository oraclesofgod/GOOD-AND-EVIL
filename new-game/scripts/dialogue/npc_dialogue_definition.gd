extends RefCounted
class_name NPCDialogueDefinition

const MAX_LINES := 64
const MAX_CHOICES_PER_LINE := 8
const MAX_TEXT_LENGTH := 600

static func validate(definition: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	var start_line_id := str(definition.get("start_line_id", "")).strip_edges()
	var raw_lines: Variant = definition.get("lines", null)
	if start_line_id.is_empty():
		errors.append("Dialogue start_line_id is required.")
	if typeof(raw_lines) != TYPE_ARRAY or raw_lines.is_empty():
		errors.append("Dialogue must contain a non-empty lines array.")
		return errors
	if raw_lines.size() > MAX_LINES:
		errors.append("Dialogue exceeds the maximum of %d lines." % MAX_LINES)
		return errors
	var line_map: Dictionary = {}
	var choice_ids: Dictionary = {}
	for raw_line in raw_lines:
		if not raw_line is Dictionary:
			errors.append("Every dialogue line must be a Dictionary.")
			continue
		var line: Dictionary = raw_line
		var line_id := str(line.get("id", "")).strip_edges()
		var line_text := str(line.get("text", "")).strip_edges()
		if line_id.is_empty():
			errors.append("Dialogue line ID is required.")
			continue
		if line_map.has(line_id):
			errors.append("Duplicate dialogue line ID: %s." % line_id)
			continue
		if line_text.is_empty() or line_text.length() > MAX_TEXT_LENGTH:
			errors.append("Dialogue line %s must have non-empty text no longer than %d characters." % [line_id, MAX_TEXT_LENGTH])
		var raw_choices: Variant = line.get("choices", null)
		if typeof(raw_choices) != TYPE_ARRAY or raw_choices.is_empty():
			errors.append("Dialogue line %s must contain at least one choice." % line_id)
			line_map[line_id] = line
			continue
		if raw_choices.size() > MAX_CHOICES_PER_LINE:
			errors.append("Dialogue line %s exceeds the maximum of %d choices." % [line_id, MAX_CHOICES_PER_LINE])
		var valid_choices: Array[Dictionary] = []
		for raw_choice in raw_choices:
			if not raw_choice is Dictionary:
				errors.append("Every choice in line %s must be a Dictionary." % line_id)
				continue
			var choice: Dictionary = raw_choice
			var choice_id := str(choice.get("id", "")).strip_edges()
			var choice_text := str(choice.get("text", "")).strip_edges()
			if choice_id.is_empty():
				errors.append("A choice in line %s is missing its ID." % line_id)
				continue
			if choice_ids.has(choice_id):
				errors.append("Duplicate dialogue choice ID: %s." % choice_id)
			else:
				choice_ids[choice_id] = true
			if choice_text.is_empty() or choice_text.length() > MAX_TEXT_LENGTH:
				errors.append("Choice %s must have non-empty text no longer than %d characters." % [choice_id, MAX_TEXT_LENGTH])
			valid_choices.append({
				"id": choice_id,
				"text": choice_text,
				"next_line_id": str(choice.get("next_line_id", "")).strip_edges()
			})
		var normalized_line := line.duplicate(true)
		normalized_line["id"] = line_id
		normalized_line["text"] = line_text
		normalized_line["choices"] = valid_choices
		line_map[line_id] = normalized_line
	if not line_map.has(start_line_id):
		errors.append("Dialogue start_line_id does not reference an existing line.")
	for line_id in line_map:
		var line: Dictionary = line_map[line_id]
		for choice in line.get("choices", []):
			var next_line_id := str(choice.get("next_line_id", ""))
			if not next_line_id.is_empty() and not line_map.has(next_line_id):
				errors.append("Choice %s references missing dialogue line %s." % [choice.get("id", ""), next_line_id])
	if line_map.has(start_line_id):
		var reachable: Dictionary = {}
		var pending: Array[String] = [start_line_id]
		while not pending.is_empty():
			var current_id: String = pending.pop_front()
			if reachable.has(current_id) or not line_map.has(current_id):
				continue
			reachable[current_id] = true
			var current_line: Dictionary = line_map[current_id]
			for choice in current_line.get("choices", []):
				var next_line_id := str(choice.get("next_line_id", ""))
				if not next_line_id.is_empty() and not reachable.has(next_line_id):
					pending.append(next_line_id)
		if reachable.size() != line_map.size():
			errors.append("Dialogue contains unreachable lines.")
	return errors

static func build_line_map(definition: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for line_value in definition.get("lines", []):
		if line_value is Dictionary:
			var line: Dictionary = line_value.duplicate(true)
			result[str(line.get("id", ""))] = line
	return result
