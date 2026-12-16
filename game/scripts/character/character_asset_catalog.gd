class_name CharacterAssetCatalog
extends RefCounted
## Runtime registry and compatibility gate for authored modular character assets.

var _definitions: Dictionary = {}


func register_asset(definition: CharacterAssetDefinition) -> PackedStringArray:
	var errors := PackedStringArray()
	if definition == null:
		errors.append("Character asset definition is missing.")
		return errors
	errors.append_array(definition.metadata_errors())
	if not errors.is_empty():
		return errors
	if _definitions.has(definition.asset_id):
		errors.append("Duplicate character asset ID: %s" % definition.asset_id)
		return errors
	_definitions[definition.asset_id] = definition
	return errors


func get_asset(asset_id: StringName) -> CharacterAssetDefinition:
	return _definitions.get(asset_id) as CharacterAssetDefinition


func validate_appearance(appearance: CharacterAppearance) -> PackedStringArray:
	var errors := PackedStringArray()
	if appearance == null:
		errors.append("Character appearance is missing.")
		return errors
	errors.append_array(appearance.validation_errors())
	if not errors.is_empty():
		return errors

	_validate_selection(errors, appearance.body_asset_id, CharacterAssetDefinition.AssetType.BODY, appearance.body_frame, appearance.foundation_id)
	_validate_selection(errors, appearance.head_preset, CharacterAssetDefinition.AssetType.HEAD, appearance.body_frame, appearance.foundation_id)
	_validate_selection(errors, appearance.hair_style, CharacterAssetDefinition.AssetType.HAIR, appearance.body_frame, appearance.foundation_id)
	_validate_selection(errors, appearance.outfit_id, CharacterAssetDefinition.AssetType.OUTFIT, appearance.body_frame, appearance.foundation_id)
	return errors


func validate_all_resources() -> PackedStringArray:
	var errors := PackedStringArray()
	for asset_id in _definitions:
		var definition := _definitions[asset_id] as CharacterAssetDefinition
		for issue in definition.resource_errors():
			errors.append("%s: %s" % [asset_id, issue])
	return errors


func _validate_selection(
	errors: PackedStringArray,
	asset_id: StringName,
	expected_type: CharacterAssetDefinition.AssetType,
	body_frame: int,
	foundation_id: StringName
) -> void:
	var definition := get_asset(asset_id)
	if definition == null:
		errors.append("No registered character asset for selection: %s" % asset_id)
		return
	if definition.asset_type != expected_type:
		errors.append("Character asset %s has the wrong asset type." % asset_id)
	if not definition.supports_foundation(foundation_id):
		errors.append("Character asset %s belongs to a different character foundation." % asset_id)
	if not definition.supports_body_frame(body_frame):
		errors.append("Character asset %s is incompatible with the selected body frame." % asset_id)
