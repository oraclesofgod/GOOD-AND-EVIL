class_name PopulationProfile
extends Resource
## Bounded demographic and reproduction rules shared by human and animal populations.

const CURRENT_SCHEMA_VERSION := 1
const VALID_ENTITY_KINDS := [&"human", &"animal"]
const VALID_REPRODUCTION_MODES := [&"none", &"sexual", &"asexual"]

@export var schema_version: int = CURRENT_SCHEMA_VERSION
@export var profile_id: StringName
@export var entity_kind: StringName = &"human"
@export var species_id: StringName = &"human"
@export var reproduction_mode: StringName = &"sexual"
@export_range(1, 5000, 1) var max_population_per_region := 250
@export_range(1, 100, 1) var max_births_per_game_day := 4
@export_range(0.0, 100000.0, 1.0) var maturity_age_days := 6570.0
@export_range(0.0, 100000.0, 1.0) var senior_age_days := 23725.0
@export_range(0.0, 100000.0, 1.0) var minimum_reproductive_age_days := 6570.0
@export_range(0.0, 100000.0, 1.0) var maximum_reproductive_age_days := 23725.0
@export_range(0.0, 10000.0, 0.5) var gestation_days := 280.0
@export_range(0.0, 10000.0, 0.5) var reproduction_cooldown_days := 365.0

func validation_errors() -> PackedStringArray:
	var errors := PackedStringArray()
	if schema_version != CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported population profile schema.")
	if profile_id.is_empty():
		errors.append("Population profile ID is required.")
	if entity_kind not in VALID_ENTITY_KINDS:
		errors.append("Population entity kind must be human or animal.")
	if species_id.is_empty():
		errors.append("Population species ID is required.")
	if reproduction_mode not in VALID_REPRODUCTION_MODES:
		errors.append("Population reproduction mode is invalid.")
	if not is_finite(maturity_age_days) or not is_finite(senior_age_days) or not is_finite(minimum_reproductive_age_days) or not is_finite(maximum_reproductive_age_days):
		errors.append("Population age thresholds must be finite.")
	if maturity_age_days < 0.0 or senior_age_days <= maturity_age_days:
		errors.append("Population life-stage ages are invalid.")
	if minimum_reproductive_age_days < maturity_age_days or maximum_reproductive_age_days < minimum_reproductive_age_days:
		errors.append("Population reproductive age range is invalid.")
	if not is_finite(gestation_days) or gestation_days < 0.0:
		errors.append("Gestation duration must be finite and non-negative.")
	if not is_finite(reproduction_cooldown_days) or reproduction_cooldown_days < 0.0:
		errors.append("Reproduction cooldown must be finite and non-negative.")
	if max_population_per_region < 1 or max_population_per_region > 5000:
		errors.append("Regional population cap must be between 1 and 5000.")
	if max_births_per_game_day < 1 or max_births_per_game_day > 100:
		errors.append("Daily birth cap must be between 1 and 100.")
	return errors

func is_valid() -> bool:
	return validation_errors().is_empty()
