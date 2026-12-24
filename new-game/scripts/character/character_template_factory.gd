extends RefCounted
class_name CharacterTemplateFactory
## Curated identity templates layered over the deterministic appearance profile.
## These are production data presets; they do not substitute for approved 3D assets.

const Profile = preload("res://scripts/character/npc_appearance_profile.gd")

const TEMPLATES := {
	&"market_trader": {"role": &"trader", "age_band": &"adult", "behaviour": &"busy", "social_context": &"market", "wardrobe_family": &"market_practical"},
	&"senior_trader": {"role": &"trader", "age_band": &"elder", "behaviour": &"experienced", "social_context": &"market", "wardrobe_family": &"work_apron"},
	&"office_professional": {"role": &"office_worker", "age_band": &"adult", "behaviour": &"purposeful", "social_context": &"commercial", "wardrobe_family": &"business_formal"},
	&"office_manager": {"role": &"office_worker", "age_band": &"middle_aged", "behaviour": &"purposeful", "social_context": &"commercial", "wardrobe_family": &"business_casual"},
	&"security_guard": {"role": &"security", "age_band": &"adult", "behaviour": &"alert", "social_context": &"public_safety", "wardrobe_family": &"security_uniform"},
	&"mechanic": {"role": &"mechanic", "age_band": &"adult", "behaviour": &"focused", "social_context": &"industrial", "wardrobe_family": &"mechanic_coveralls"},
	&"taxi_driver": {"role": &"driver", "age_band": &"middle_aged", "behaviour": &"observant", "social_context": &"transport", "wardrobe_family": &"driver_uniform"},
	&"university_student": {"role": &"student", "age_band": &"young_adult", "behaviour": &"social", "social_context": &"education", "wardrobe_family": &"student_casual"},
	&"neighbour": {"role": &"resident", "age_band": &"adult", "behaviour": &"relaxed", "social_context": &"residential", "wardrobe_family": &"everyday_casual"},
	&"elder_resident": {"role": &"resident", "age_band": &"elder", "behaviour": &"measured", "social_context": &"residential", "wardrobe_family": &"traditional_casual"},
	&"street_regular": {"role": &"street_thug", "age_band": &"young_adult", "behaviour": &"guarded", "social_context": &"street", "wardrobe_family": &"urban_streetwear"},
	&"cleaning_worker": {"role": &"cleaner", "age_band": &"adult", "behaviour": &"focused", "social_context": &"civic", "wardrobe_family": &"cleaner_uniform"}
}

static func list_template_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in TEMPLATES:
		ids.append(key)
	ids.sort()
	return ids


static func create(template_id: StringName, identity_id: String, nearby_profiles: Array = [], variation_salt: int = 0, body_frame: StringName = &"") -> Dictionary:
	if not TEMPLATES.has(template_id) or identity_id.strip_edges().is_empty():
		return {}
	var template: Dictionary = TEMPLATES[template_id]
	var profile: Dictionary = Profile.create_distinct(
		identity_id,
		template["role"],
		template["age_band"],
		nearby_profiles,
		24,
		variation_salt
	) if not nearby_profiles.is_empty() else Profile.create(
		identity_id,
		template["role"],
		template["age_band"],
		variation_salt
	)
	if profile.is_empty():
		return {}
	if not body_frame.is_empty():
		if body_frame not in Profile.BODY_FRAMES:
			return {}
		profile["body_frame"] = body_frame
	profile["template_id"] = template_id
	profile["behaviour_preset"] = template["behaviour"]
	profile["social_context"] = template["social_context"]
	profile["wardrobe_family"] = template["wardrobe_family"]
	return profile


static func validate_template(template_id: StringName) -> PackedStringArray:
	var errors := PackedStringArray()
	if not TEMPLATES.has(template_id):
		errors.append("Unknown character template: %s" % template_id)
		return errors
	var template: Dictionary = TEMPLATES[template_id]
	for required in ["role", "age_band", "behaviour", "social_context", "wardrobe_family"]:
		if not template.has(required):
			errors.append("Character template %s is missing %s." % [template_id, required])
	if template.get("age_band") not in Profile.AGE_BANDS:
		errors.append("Character template %s has an unsupported age band." % template_id)
	return errors
