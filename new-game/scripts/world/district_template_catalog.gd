extends RefCounted
class_name DistrictTemplateCatalog
## Data-driven district blueprints for repeatable world authoring.
## Templates describe composition targets; final art and simulation assets remain separately validated.

const TEMPLATES := {
	&"central_city": {
		"label": "Central City",
		"building_mix": {"commercial": 0.42, "office": 0.30, "residential": 0.18, "civic": 0.10},
		"road_hierarchy": {"arterial": 2, "collector": 4, "local": 8},
		"landmarks": [&"civic_plaza", &"office_tower", &"transit_hub"],
		"population_density": 0.90,
		"traffic_density": 0.85,
		"ambient_profile": &"dense_urban"
	},
	&"residential_quarter": {
		"label": "Residential Quarter",
		"building_mix": {"residential": 0.72, "commercial": 0.12, "education": 0.08, "civic": 0.08},
		"road_hierarchy": {"arterial": 1, "collector": 3, "local": 12},
		"landmarks": [&"neighbourhood_park", &"community_centre", &"local_shop_row"],
		"population_density": 0.58,
		"traffic_density": 0.42,
		"ambient_profile": &"neighbourhood"
	},
	&"market_district": {
		"label": "Market District",
		"building_mix": {"market": 0.48, "commercial": 0.28, "residential": 0.14, "civic": 0.10},
		"road_hierarchy": {"arterial": 1, "collector": 3, "local": 7},
		"landmarks": [&"covered_market", &"loading_court", &"public_square"],
		"population_density": 0.95,
		"traffic_density": 0.68,
		"ambient_profile": &"market_activity"
	},
	&"industrial_yard": {
		"label": "Industrial Yard",
		"building_mix": {"industrial": 0.62, "warehouse": 0.24, "commercial": 0.08, "civic": 0.06},
		"road_hierarchy": {"arterial": 2, "collector": 3, "local": 5},
		"landmarks": [&"factory_compound", &"freight_depot", &"service_station"],
		"population_density": 0.24,
		"traffic_density": 0.72,
		"ambient_profile": &"industrial"
	},
	&"coastal_town": {
		"label": "Coastal Town",
		"building_mix": {"residential": 0.38, "commercial": 0.22, "hospitality": 0.18, "civic": 0.12, "industrial": 0.10},
		"road_hierarchy": {"arterial": 1, "collector": 3, "local": 9},
		"landmarks": [&"waterfront_walk", &"harbour", &"coastal_market"],
		"population_density": 0.46,
		"traffic_density": 0.38,
		"ambient_profile": &"coastal"
	},
	&"rural_village": {
		"label": "Rural Village",
		"building_mix": {"residential": 0.58, "agricultural": 0.24, "commercial": 0.10, "civic": 0.08},
		"road_hierarchy": {"arterial": 1, "collector": 2, "local": 6},
		"landmarks": [&"village_square", &"farmstead", &"community_hall"],
		"population_density": 0.20,
		"traffic_density": 0.16,
		"ambient_profile": &"rural"
	},
	&"greenbelt": {
		"label": "Greenbelt",
		"building_mix": {"park_facility": 0.50, "recreation": 0.25, "civic": 0.15, "commercial": 0.10},
		"road_hierarchy": {"arterial": 0, "collector": 2, "local": 4},
		"landmarks": [&"botanical_garden", &"walking_trail", &"recreation_centre"],
		"population_density": 0.12,
		"traffic_density": 0.08,
		"ambient_profile": &"natural"
	}
}

static func list_template_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in TEMPLATES:
		ids.append(key)
	ids.sort()
	return ids


static func get_template(template_id: StringName) -> Dictionary:
	if not TEMPLATES.has(template_id):
		return {}
	return (TEMPLATES[template_id] as Dictionary).duplicate(true)


static func create_district_seed(template_id: StringName, district_id: String) -> Dictionary:
	if district_id.strip_edges().is_empty():
		return {}
	var definition := get_template(template_id)
	if definition.is_empty():
		return {}
	definition["district_id"] = district_id
	definition["layout_seed"] = int(district_id.hash())
	return definition


static func validate_template(template_id: StringName) -> PackedStringArray:
	var errors := PackedStringArray()
	var definition := get_template(template_id)
	if definition.is_empty():
		errors.append("Unknown district template: %s" % template_id)
		return errors
	for required in ["label", "building_mix", "road_hierarchy", "landmarks", "population_density", "traffic_density", "ambient_profile"]:
		if not definition.has(required):
			errors.append("District template %s is missing %s." % [template_id, required])
	var total_mix := 0.0
	for building_type in definition.get("building_mix", {}):
		var weight := float(definition["building_mix"][building_type])
		if weight < 0.0:
			errors.append("District template %s has a negative building weight." % template_id)
		total_mix += weight
	if not is_equal_approx(total_mix, 1.0):
		errors.append("District template %s building mix must total 1.0 (got %.3f)." % [template_id, total_mix])
	for density_key in ["population_density", "traffic_density"]:
		var density := float(definition.get(density_key, -1.0))
		if density < 0.0 or density > 1.0:
			errors.append("District template %s has invalid %s." % [template_id, density_key])
	return errors
