extends RefCounted
class_name NPCAppearanceProfile
## Deterministic, data-driven appearance identity for an NPC.
## This produces a validated design profile; a rig/wardrobe renderer must apply it.

const AGE_BANDS := [&"child", &"teen", &"young_adult", &"adult", &"middle_aged", &"elder"]
const BODY_FRAMES := [&"male", &"female"]
const HAIR_STYLES := [&"close_cut", &"fade", &"short_curls", &"braids", &"locs", &"wavy", &"long", &"bald"]
const SKIN_TONES := [
	Color("#593b2d"), Color("#704936"), Color("#895b43"),
	Color("#a87355"), Color("#c58d6a"), Color("#dfb18c")
]
const BUILD_TYPES := [&"slim", &"average", &"broad", &"stocky"]
const ROLE_OUTFITS := {
	&"office_worker": [&"business_formal", &"business_casual", &"smart_casual"],
	&"trader": [&"market_practical", &"casual_shirt", &"work_apron"],
	&"driver": [&"driver_uniform", &"casual_practical", &"workwear"],
	&"security": [&"security_uniform", &"plainclothes_security"],
	&"student": [&"student_casual", &"school_uniform"],
	&"mechanic": [&"mechanic_coveralls", &"workwear"],
	&"street_thug": [&"urban_streetwear", &"layered_casual", &"sportswear"],
	&"resident": [&"everyday_casual", &"smart_casual", &"traditional_casual"],
	&"cleaner": [&"cleaner_uniform", &"workwear"]
}
const DEFAULT_OUTFITS := [&"everyday_casual", &"smart_casual"]
const DISTINCT_CHANNELS := [
	"body_frame", "skin_tone", "hair_style", "build_type", "outfit_id",
	"accessory_seed", "face_variation_seed", "hair_color_seed",
	"outfit_color_seed", "facial_detail_seed"
]

static func create(identity_id: String, role: StringName, age_band: StringName, variation_salt: int = 0) -> Dictionary:
	if identity_id.strip_edges().is_empty() or age_band not in AGE_BANDS:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = int(identity_id.hash()) + variation_salt * 104729
	var outfit_options: Array = ROLE_OUTFITS.get(role, DEFAULT_OUTFITS)
	var hair_options: Array = HAIR_STYLES
	if age_band == &"elder":
		hair_options = [&"short_curls", &"close_cut", &"bald", &"wavy", &"braids"]
	var profile := {
		"identity_id": identity_id,
		"role": role,
		"age_band": age_band,
		"body_frame": BODY_FRAMES[rng.randi_range(0, BODY_FRAMES.size() - 1)],
		"skin_tone": SKIN_TONES[rng.randi_range(0, SKIN_TONES.size() - 1)],
		"hair_style": hair_options[rng.randi_range(0, hair_options.size() - 1)],
		"build_type": BUILD_TYPES[rng.randi_range(0, BUILD_TYPES.size() - 1)],
		"height_scale": rng.randf_range(0.94, 1.07),
		"outfit_id": outfit_options[rng.randi_range(0, outfit_options.size() - 1)],
		"accessory_seed": rng.randi(),
		"face_variation_seed": rng.randi(),
		"hair_color_seed": rng.randi(),
		"outfit_color_seed": rng.randi(),
		"facial_detail_seed": rng.randi()
	}
	_apply_age_traits(profile, rng)
	return profile


## Chooses the strongest deterministic candidate against the nearby crowd.
## The caller supplies already-assigned profiles in the same visible crowd.
static func create_distinct(
	identity_id: String,
	role: StringName,
	age_band: StringName,
	nearby_profiles: Array,
	max_attempts: int = 24,
	variation_salt: int = 0
) -> Dictionary:
	if identity_id.strip_edges().is_empty() or age_band not in AGE_BANDS:
		return {}
	var attempts := clampi(max_attempts, 1, 64)
	var best: Dictionary = {}
	var best_distance := -1
	for salt in range(attempts):
		var candidate := create(identity_id, role, age_band, variation_salt + salt)
		var nearest_distance := DISTINCT_CHANNELS.size()
		for nearby in nearby_profiles:
			if not nearby is Dictionary:
				continue
			nearest_distance = mini(nearest_distance, profile_distance(candidate, nearby))
		if nearest_distance > best_distance:
			best = candidate
			best_distance = nearest_distance
		if best_distance == DISTINCT_CHANNELS.size():
			break
	return best


## Counts independent appearance channels that differ between two profiles.
static func profile_distance(first: Dictionary, second: Dictionary) -> int:
	var distance := 0
	for channel in DISTINCT_CHANNELS:
		if first.get(channel) != second.get(channel):
			distance += 1
	if absf(float(first.get("height_scale", 1.0)) - float(second.get("height_scale", 1.0))) >= 0.015:
		distance += 1
	return distance


static func _apply_age_traits(profile: Dictionary, rng: RandomNumberGenerator) -> void:
	match profile["age_band"]:
		&"child":
			profile["age_visual_preset"] = &"child"
			profile["posture_preset"] = &"child"
			profile["height_scale"] = rng.randf_range(0.72, 0.86)
		&"teen":
			profile["age_visual_preset"] = &"teen"
			profile["posture_preset"] = &"youthful"
			profile["height_scale"] = rng.randf_range(0.86, 0.97)
		&"young_adult":
			profile["age_visual_preset"] = &"youthful"
			profile["posture_preset"] = &"upright"
		&"adult":
			profile["age_visual_preset"] = &"adult"
			profile["posture_preset"] = &"natural"
		&"middle_aged":
			profile["age_visual_preset"] = &"mature"
			profile["posture_preset"] = &"relaxed"
		&"elder":
			profile["age_visual_preset"] = &"elderly"
			profile["posture_preset"] = &"elderly"
			profile["hair_color_preset"] = &"grey_or_white"
			profile["height_scale"] = minf(float(profile["height_scale"]), rng.randf_range(0.94, 1.01))
