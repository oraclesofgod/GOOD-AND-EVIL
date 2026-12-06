extends Node3D
class_name WorldBuilder

const ROAD_LENGTH := 150.0
const ROAD_WIDTH := 15.0

func build() -> void:
    _make_environment()
    _make_ground()
    _make_road()
    _make_pedestrian_crossing()
    _make_blocks()
    _make_residential_frontages()
    _make_street_lights()
    _make_parked_vehicles()
    _make_street_furniture()

func _make_environment() -> void:
    var environment := WorldEnvironment.new()
    var resource := Environment.new()
    resource.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    var sky_material := ProceduralSkyMaterial.new()
    sky_material.sky_top_color = Color(0.22, 0.42, 0.65)
    sky_material.sky_horizon_color = Color(0.78, 0.72, 0.61)
    sky_material.ground_bottom_color = Color(0.12, 0.16, 0.14)
    sky_material.ground_horizon_color = Color(0.48, 0.46, 0.39)
    sky.sky_material = sky_material
    resource.sky = sky
    resource.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
    resource.ambient_light_energy = 0.48
    resource.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.environment = resource
    add_child(environment)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-42.0, -28.0, 0.0)
    sun.light_energy = 1.05
    sun.shadow_enabled = true
    add_child(sun)

func _make_ground() -> void:
    _box("District ground", Vector3(0, -0.35, -38), Vector3(100, 0.7, 180), Color(0.23, 0.29, 0.22), true)

func _make_road() -> void:
    var asphalt := _box("Asphalt avenue", Vector3(0, 0.01, -38), Vector3(ROAD_WIDTH, 0.12, ROAD_LENGTH), Color(0.075, 0.085, 0.095))
    var asphalt_material := _polyhaven_texture_material("asphalt_02", Vector3(4.0, 6.0, 1.0))
    if asphalt_material != null:
        asphalt.material_override = asphalt_material
        asphalt.add_to_group("polyhaven_pbr_surface")
    var concrete_material := _polyhaven_texture_material("concrete_floor_01", Vector3(5.0, 5.0, 1.0))
    for side in [-1.0, 1.0]:
        _box("Stone kerb", Vector3(side * 7.8, 0.14, -38), Vector3(0.38, 0.28, ROAD_LENGTH), Color(0.62, 0.59, 0.51))
        var pavement := _box("Concrete pavement", Vector3(side * 10.0, 0.08, -38), Vector3(4.0, 0.16, ROAD_LENGTH), Color(0.48, 0.47, 0.42))
        if concrete_material != null:
            pavement.material_override = concrete_material
            pavement.add_to_group("polyhaven_pbr_surface")
    for z in range(-108, 35, 12):
        _box("Lane dash", Vector3(0, 0.085, z), Vector3(0.12, 0.025, 5.2), Color(0.88, 0.83, 0.67))

func _make_blocks() -> void:
    var palette := [Color(0.72, 0.66, 0.54), Color(0.61, 0.59, 0.51), Color(0.78, 0.73, 0.64)]
    var plaster_material := _polyhaven_texture_material("plastered_wall_03", Vector3(3.0, 3.0, 1.0))
    var facade_kit: Node3D = null
    var facade_parts: Dictionary = {}
    var facade_scene := load("res://assets/polyhaven/modular_urban_apartments_facade/modular_urban_apartments_facade_2k.gltf") as PackedScene
    if facade_scene != null:
        facade_kit = facade_scene.instantiate() as Node3D
        for part_name in ["wall_window_centered_large_01", "window_centered_large_01", "wall_window_centered_double_01", "window_centered_double_01"]:
            facade_parts[part_name] = facade_kit.find_child(part_name, true, false) as MeshInstance3D
    for side in [-1.0, 1.0]:
        for i in range(6):
            var z := -94.0 + float(i) * 23.0
            var width := 11.0 + float(i % 3)
            var height := 5.5 + float(i % 3) * 1.3
            var x: float = float(side) * (17.0 + width * 0.5)
            var residence := _box("Residence %02d" % i, Vector3(x, height * 0.5, z), Vector3(width, height, 15.0), palette[i % palette.size()], true)
            if plaster_material != null:
                residence.material_override = plaster_material
                residence.add_to_group("polyhaven_pbr_surface")
            if not facade_parts.is_empty():
                _assemble_residence_facade(facade_parts, side, x, z, width, height)
            _box("Roof coping", Vector3(x, height + 0.12, z), Vector3(width + 0.35, 0.24, 15.35), Color(0.22, 0.24, 0.23))
            for floor in range(2):
                for window in range(3):
                    var wx: float = x - width * 0.32 + float(window) * width * 0.32
                    var wy := 1.8 + float(floor) * 2.25
                    _box("Window recess", Vector3(wx, wy, z - 7.58), Vector3(1.45, 1.15, 0.08), Color(0.055, 0.09, 0.12))
                    _box("Window glass", Vector3(wx, wy, z - 7.66), Vector3(1.22, 0.91, 0.035), Color(0.19, 0.31, 0.38))
            _tree(side * 11.8, z - 5.0)
            if i % 2 == 0:
                _palm_tree(side * 11.8, z + 5.5)
            else:
                _tree(side * 11.8, z + 5.5)
    if facade_kit != null:
        facade_kit.free()

func _assemble_residence_facade(parts: Dictionary, side: float, center_x: float, center_z: float, width: float, height: float) -> void:
    var wall_names := ["wall_window_centered_large_01", "wall_window_centered_double_01"]
    var window_names := ["window_centered_large_01", "window_centered_double_01"]
    var y_scale := height / 6.0
    var face_x: float = center_x - side * (width * 0.5 + 0.035)
    var face_rotation := -90.0 if side < 0.0 else 90.0
    for floor in range(2):
        for column in range(2):
            var module_position := Vector3(face_x, float(floor) * 3.0 * y_scale, center_z + (float(column) * 6.0 - 3.0))
            var wall_source := parts.get(wall_names[column]) as MeshInstance3D
            var window_source := parts.get(window_names[column]) as MeshInstance3D
            if wall_source != null:
                _place_facade_piece(wall_source, "Apartment facade wall", module_position, face_rotation, y_scale)
            if window_source != null:
                _place_facade_piece(window_source, "Apartment facade window", module_position, face_rotation, y_scale)

func _place_facade_piece(source: MeshInstance3D, label: String, piece_position: Vector3, face_rotation: float, vertical_scale: float) -> void:
    var piece := source.duplicate() as MeshInstance3D
    piece.name = label
    piece.position = piece_position
    piece.rotation_degrees = Vector3(0.0, face_rotation, 0.0)
    piece.scale = Vector3(1.0, vertical_scale, 1.0)
    piece.add_to_group("polyhaven_facade_piece")
    add_child(piece)

func _tree(x: float, z: float) -> void:
    var trunk_material := StandardMaterial3D.new()
    trunk_material.albedo_color = Color(0.22, 0.14, 0.09)
    trunk_material.roughness = 0.96
    var trunk := MeshInstance3D.new()
    trunk.name = "Tree trunk"
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.13
    trunk_mesh.bottom_radius = 0.24
    trunk_mesh.height = 3.4
    trunk_mesh.radial_segments = 10
    trunk.mesh = trunk_mesh
    trunk.position = Vector3(x, 1.7, z)
    trunk.material_override = trunk_material
    add_child(trunk)

    var foliage_colors := [
        Color(0.075, 0.22, 0.12),
        Color(0.10, 0.29, 0.15),
        Color(0.13, 0.31, 0.17),
        Color(0.085, 0.25, 0.13),
        Color(0.16, 0.32, 0.17)
    ]
    var clusters := [
        [Vector3(x, 4.05, z), Vector3(1.05, 0.95, 1.0)],
        [Vector3(x - 0.78, 3.72, z + 0.12), Vector3(0.82, 0.82, 0.88)],
        [Vector3(x + 0.78, 3.78, z - 0.08), Vector3(0.88, 0.88, 0.86)],
        [Vector3(x + 0.12, 4.48, z + 0.68), Vector3(0.78, 0.78, 0.82)],
        [Vector3(x - 0.08, 4.42, z - 0.7), Vector3(0.82, 0.76, 0.84)]
    ]
    for index in range(clusters.size()):
        _tree_foliage_cluster(clusters[index][0], clusters[index][1], foliage_colors[index])

    _tree_branch(Vector3(x, 2.1, z), Vector3(x - 0.72, 3.45, z + 0.12), trunk_material)
    _tree_branch(Vector3(x, 2.2, z), Vector3(x + 0.76, 3.5, z - 0.08), trunk_material)
    _tree_branch(Vector3(x, 2.25, z), Vector3(x + 0.12, 3.75, z + 0.65), trunk_material)
    _tree_branch(Vector3(x, 2.25, z), Vector3(x - 0.08, 3.72, z - 0.66), trunk_material)

    var trunk_body := StaticBody3D.new()
    trunk_body.name = "Tree trunk collision"
    trunk_body.position = Vector3(x, 1.7, z)
    var trunk_collision := CollisionShape3D.new()
    var trunk_shape := CylinderShape3D.new()
    trunk_shape.radius = 0.25
    trunk_shape.height = 3.4
    trunk_collision.shape = trunk_shape
    trunk_body.add_child(trunk_collision)
    add_child(trunk_body)

    var crown_body := StaticBody3D.new()
    crown_body.name = "Tree canopy collision"
    crown_body.position = Vector3(x, 4.0, z)
    var crown_collision := CollisionShape3D.new()
    var crown_shape := SphereShape3D.new()
    crown_shape.radius = 1.5
    crown_collision.shape = crown_shape
    crown_body.add_child(crown_collision)
    add_child(crown_body)

# Tall street palms break up the rounded ornamental canopy and establish a warmer
# coastal-city skyline. Fronds are built from tapered, low-poly leaflets.
func _palm_tree(x: float, z: float) -> void:
    var bark := StandardMaterial3D.new()
    bark.albedo_color = Color(0.31, 0.22, 0.14)
    bark.roughness = 0.94
    var trunk := MeshInstance3D.new()
    trunk.name = "Palm trunk"
    var trunk_mesh := CylinderMesh.new()
    trunk_mesh.top_radius = 0.16
    trunk_mesh.bottom_radius = 0.34
    trunk_mesh.height = 6.9
    trunk_mesh.radial_segments = 12
    trunk.mesh = trunk_mesh
    trunk.position = Vector3(x, 3.45, z)
    trunk.material_override = bark
    trunk.add_to_group("palm_tree")
    add_child(trunk)

    # Subtle growth rings give the trunk a segmented palm surface.
    for ring in range(9):
        var band := MeshInstance3D.new()
        band.name = "Palm trunk growth ring"
        var band_mesh := CylinderMesh.new()
        band_mesh.top_radius = 0.235 - float(ring) * 0.008
        band_mesh.bottom_radius = 0.235 - float(ring) * 0.008
        band_mesh.height = 0.045
        band_mesh.radial_segments = 12
        band.mesh = band_mesh
        band.position = Vector3(x, 0.55 + float(ring) * 0.72, z)
        band.material_override = bark
        band.add_to_group("palm_tree_detail")
        add_child(band)

    var leaf_materials: Array[StandardMaterial3D] = []
    for shade in [Color(0.075, 0.25, 0.12), Color(0.10, 0.32, 0.15), Color(0.16, 0.37, 0.18)]:
        var leaf_material := StandardMaterial3D.new()
        leaf_material.albedo_color = shade
        leaf_material.roughness = 0.91
        leaf_materials.append(leaf_material)

    var crown := Vector3(x, 6.82, z)
    for frond in range(6):
        var angle := TAU * float(frond) / 6.0 + 0.22
        var radial := Vector3(cos(angle), 0.0, sin(angle))
        var lateral := Vector3(-sin(angle), 0.0, cos(angle))
        var previous := crown
        for segment in range(1, 4):
            var t := float(segment) / 3.0
            var point := crown + radial * (3.0 * t) + Vector3(0.0, -1.25 * t * t, 0.0)
            _palm_stem_segment(previous, point, leaf_materials[frond % leaf_materials.size()], 0.075 - t * 0.035)
            previous = point
        for leaflet in range(1, 6):
            var t := float(leaflet) / 6.0
            var spine_point := crown + radial * (3.0 * t) + Vector3(0.0, -1.25 * t * t, 0.0)
            var length := 1.15 * sin(PI * t) + 0.28
            for edge in [-1.0, 1.0]:
                var end_point: Vector3 = spine_point + radial * (length * 0.72) + lateral * (edge * length * 0.42) + Vector3(0.0, -length * 0.72, 0.0)
                _palm_leaflet(spine_point, end_point, leaf_materials[(frond + leaflet) % leaf_materials.size()])

    var trunk_body := StaticBody3D.new()
    trunk_body.name = "Palm trunk collision"
    trunk_body.position = Vector3(x, 3.45, z)
    var trunk_collision := CollisionShape3D.new()
    var trunk_shape := CylinderShape3D.new()
    trunk_shape.radius = 0.34
    trunk_shape.height = 6.9
    trunk_collision.shape = trunk_shape
    trunk_body.add_child(trunk_collision)
    add_child(trunk_body)


func _palm_stem_segment(start_point: Vector3, end_point: Vector3, material: StandardMaterial3D, radius: float) -> void:
    var direction := end_point - start_point
    var stem := MeshInstance3D.new()
    stem.name = "Palm frond spine"
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius * 0.55
    mesh.bottom_radius = radius
    mesh.height = direction.length()
    mesh.radial_segments = 6
    stem.mesh = mesh
    stem.position = (start_point + end_point) * 0.5
    stem.quaternion = Quaternion(Vector3.UP, direction.normalized())
    stem.material_override = material
    stem.add_to_group("palm_frond_spine")
    add_child(stem)


func _palm_leaflet(start_point: Vector3, end_point: Vector3, material: StandardMaterial3D) -> void:
    var direction := end_point - start_point
    var leaf := MeshInstance3D.new()
    leaf.name = "Palm frond leaflet"
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.012
    mesh.bottom_radius = 0.055
    mesh.height = direction.length()
    mesh.radial_segments = 5
    leaf.mesh = mesh
    leaf.position = (start_point + end_point) * 0.5
    leaf.quaternion = Quaternion(Vector3.UP, direction.normalized())
    leaf.material_override = material
    leaf.add_to_group("palm_frond_leaflet")
    add_child(leaf)


func _tree_foliage_cluster(cluster_position: Vector3, cluster_scale: Vector3, color: Color) -> void:
    var crown := MeshInstance3D.new()
    crown.name = "Tree foliage cluster"
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    mesh.radial_segments = 16
    mesh.rings = 8
    crown.mesh = mesh
    crown.position = cluster_position
    crown.scale = cluster_scale
    var foliage := StandardMaterial3D.new()
    foliage.albedo_color = color
    foliage.roughness = 0.98
    crown.material_override = foliage
    crown.add_to_group("tree_foliage_cluster")
    add_child(crown)

func _tree_branch(start_point: Vector3, end_point: Vector3, material: StandardMaterial3D) -> void:
    var direction := end_point - start_point
    var branch := MeshInstance3D.new()
    branch.name = "Tree branch"
    var mesh := CylinderMesh.new()
    mesh.top_radius = 0.055
    mesh.bottom_radius = 0.105
    mesh.height = direction.length()
    mesh.radial_segments = 7
    branch.mesh = mesh
    branch.position = (start_point + end_point) * 0.5
    branch.quaternion = Quaternion(Vector3.UP, direction.normalized())
    branch.material_override = material
    add_child(branch)

func _make_street_lights() -> void:
    var imported_lamp := _polyhaven_model_scene("street_lamp_01")
    for side in [-1.0, 1.0]:
        for z in range(-100, 25, 28):
            if imported_lamp != null:
                var fixture := imported_lamp.instantiate()
                fixture.name = "PolyHaven Street Lamp"
                fixture.add_to_group("polyhaven_street_lamp")
                fixture.position = Vector3(side * 8.8, 0.0, z)
                add_child(fixture)
            else:
                # Local-editor fallback; CI supplies and validates the real CC0 model.
                _box("Streetlight pole", Vector3(side * 8.8, 3.0, z), Vector3(0.12, 6.0, 0.12), Color(0.13, 0.15, 0.16))
                _box("Streetlight arm", Vector3(side * 8.25, 5.85, z), Vector3(1.15, 0.12, 0.12), Color(0.13, 0.15, 0.16))
                _box("Lamp", Vector3(side * 7.7, 5.75, z), Vector3(0.42, 0.13, 0.35), Color(0.94, 0.78, 0.47))

# Curbside vehicles add scale and everyday street context. Each car is a
# collision-backed assembly with separate cabin, glazing, lights and four wheels.
func _make_parked_vehicles() -> void:
    var paint_colors := [
        Color(0.12, 0.18, 0.22), Color(0.68, 0.19, 0.12),
        Color(0.73, 0.71, 0.63), Color(0.13, 0.29, 0.22),
        Color(0.16, 0.17, 0.19), Color(0.62, 0.48, 0.27)
    ]
    var slots := [
        Vector3(-5.65, 0.0, -83.0), Vector3(5.65, 0.0, -66.0),
        Vector3(-5.65, 0.0, -42.0), Vector3(5.65, 0.0, -25.0),
        Vector3(-5.65, 0.0, -1.0), Vector3(5.65, 0.0, 16.0)
    ]
    for index in range(slots.size()):
        _make_parked_vehicle(slots[index], paint_colors[index], index)


func _make_parked_vehicle(origin: Vector3, paint: Color, variant: int) -> void:
    var vehicle := Node3D.new()
    vehicle.name = "Parked vehicle %02d" % (variant + 1)
    vehicle.position = origin
    vehicle.add_to_group("district_vehicle")
    add_child(vehicle)

    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = paint
    body_material.metallic = 0.48
    body_material.roughness = 0.34
    var trim_material := StandardMaterial3D.new()
    trim_material.albedo_color = Color(0.045, 0.055, 0.06)
    trim_material.metallic = 0.28
    trim_material.roughness = 0.48
    var glass_material := StandardMaterial3D.new()
    glass_material.albedo_color = Color(0.055, 0.105, 0.13)
    glass_material.metallic = 0.42
    glass_material.roughness = 0.19
    var lamp_material := StandardMaterial3D.new()
    lamp_material.albedo_color = Color(0.94, 0.83, 0.59)
    var tail_material := StandardMaterial3D.new()
    tail_material.albedo_color = Color(0.62, 0.045, 0.025)

    _vehicle_box(vehicle, "Vehicle lower body", Vector3(0.0, 0.72, 0.0), Vector3(1.92, 0.62, 4.25), body_material)
    _vehicle_box(vehicle, "Vehicle bonnet", Vector3(0.0, 1.02, -1.42), Vector3(1.82, 0.24, 1.18), body_material)
    _vehicle_box(vehicle, "Vehicle cabin", Vector3(0.0, 1.34, 0.28), Vector3(1.62, 0.78, 2.12), body_material)
    _vehicle_box(vehicle, "Vehicle roof", Vector3(0.0, 1.77, 0.34), Vector3(1.48, 0.12, 1.62), body_material)
    _vehicle_box(vehicle, "Front windscreen", Vector3(0.0, 1.43, -0.79), Vector3(1.43, 0.48, 0.045), glass_material)
    _vehicle_box(vehicle, "Rear windscreen", Vector3(0.0, 1.43, 1.34), Vector3(1.43, 0.46, 0.045), glass_material)
    for side in [-1.0, 1.0]:
        _vehicle_box(vehicle, "Side window front", Vector3(side * 0.824, 1.43, -0.25), Vector3(0.035, 0.45, 0.86), glass_material)
        _vehicle_box(vehicle, "Side window rear", Vector3(side * 0.824, 1.43, 0.78), Vector3(0.035, 0.45, 0.72), glass_material)
        _vehicle_box(vehicle, "Side mirror", Vector3(side * 0.99, 1.31, -0.65), Vector3(0.16, 0.13, 0.24), trim_material)
        _vehicle_box(vehicle, "Front headlamp", Vector3(side * 0.66, 0.91, -2.14), Vector3(0.42, 0.20, 0.055), lamp_material)
        _vehicle_box(vehicle, "Rear tail lamp", Vector3(side * 0.68, 0.91, 2.14), Vector3(0.34, 0.24, 0.055), tail_material)
        for axle_z in [-1.28, 1.30]:
            var wheel := MeshInstance3D.new()
            wheel.name = "Vehicle tyre"
            var wheel_mesh := CylinderMesh.new()
            wheel_mesh.top_radius = 0.39
            wheel_mesh.bottom_radius = 0.39
            wheel_mesh.height = 0.19
            wheel_mesh.radial_segments = 16
            wheel.mesh = wheel_mesh
            wheel.position = Vector3(side * 0.98, 0.43, axle_z)
            wheel.rotation_degrees.z = 90.0
            wheel.material_override = trim_material
            wheel.add_to_group("district_vehicle_wheel")
            vehicle.add_child(wheel)
            var hub := MeshInstance3D.new()
            hub.name = "Wheel alloy hub"
            var hub_mesh := CylinderMesh.new()
            hub_mesh.top_radius = 0.19
            hub_mesh.bottom_radius = 0.19
            hub_mesh.height = 0.205
            hub_mesh.radial_segments = 12
            hub.mesh = hub_mesh
            hub.position = Vector3(side * 1.085, 0.43, axle_z)
            hub.rotation_degrees.z = 90.0
            hub.material_override = body_material
            vehicle.add_child(hub)

    var collision_body := StaticBody3D.new()
    collision_body.name = "Vehicle collision"
    collision_body.add_to_group("district_vehicle_collision")
    var collision := CollisionShape3D.new()
    var collision_shape := BoxShape3D.new()
    collision_shape.size = Vector3(2.0, 1.55, 4.35)
    collision.shape = collision_shape
    collision.position = Vector3(0.0, 0.78, 0.0)
    collision_body.add_child(collision)
    vehicle.add_child(collision_body)


func _vehicle_box(parent: Node3D, label: String, position: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
    var piece := MeshInstance3D.new()
    piece.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    piece.mesh = mesh
    piece.position = position
    piece.material_override = material
    parent.add_child(piece)
    return piece


# Small public-realm street fixtures make the sidewalks feel occupied without
# obstructing the pedestrian routes or the central crossing.
func _make_street_furniture() -> void:
    for index in range(4):
        var z := -88.0 + float(index) * 31.0
        for side in [-1.0, 1.0]:
            var bench := Node3D.new()
            bench.name = "Sidewalk bench"
            bench.position = Vector3(side * 9.65, 0.0, z)
            bench.add_to_group("district_street_furniture")
            add_child(bench)
            var timber := StandardMaterial3D.new()
            timber.albedo_color = Color(0.34, 0.22, 0.13)
            timber.roughness = 0.88
            var metal := StandardMaterial3D.new()
            metal.albedo_color = Color(0.12, 0.15, 0.16)
            metal.metallic = 0.55
            _vehicle_box(bench, "Bench seat", Vector3(0.0, 0.48, 0.0), Vector3(0.48, 0.10, 1.55), timber)
            _vehicle_box(bench, "Bench back", Vector3(0.0, 0.88, 0.66), Vector3(0.12, 0.72, 1.55), timber)
            for leg_z in [-0.58, 0.58]:
                _vehicle_box(bench, "Bench support", Vector3(0.0, 0.25, leg_z), Vector3(0.38, 0.5, 0.10), metal)
            var bin := _box("Sidewalk litter bin", Vector3(side * 9.65, 0.56, z + 3.2), Vector3(0.48, 1.12, 0.48), Color(0.12, 0.19, 0.18), true)
            bin.add_to_group("district_street_furniture")


func _polyhaven_manifest() -> Dictionary:
    var manifest_file := FileAccess.open("res://assets/polyhaven/manifest.json", FileAccess.READ)
    if manifest_file == null:
        return {}
    var parsed: Variant = JSON.parse_string(manifest_file.get_as_text())
    if parsed is Dictionary:
        return parsed
    return {}

func _polyhaven_model_scene(asset_id: String) -> PackedScene:
    var manifest := _polyhaven_manifest()
    var models: Dictionary = manifest.get("models", {})
    var model: Dictionary = models.get(asset_id, {})
    var relative_path := str(model.get("url", ""))
    if relative_path.is_empty():
        return null
    return load("res://assets/polyhaven/" + relative_path) as PackedScene

func _polyhaven_texture_material(asset_id: String, uv_scale: Vector3) -> StandardMaterial3D:
    var manifest := _polyhaven_manifest()
    var textures: Dictionary = manifest.get("textures", {})
    var texture_data: Dictionary = textures.get(asset_id, {})
    var folder := str(texture_data.get("folder", asset_id))
    var maps: Dictionary = texture_data.get("maps", {})
    var diffuse_file := str(maps.get("diff", ""))
    var normal_file := str(maps.get("nor_gl", ""))
    var roughness_file := str(maps.get("rough", ""))
    if diffuse_file.is_empty() or normal_file.is_empty() or roughness_file.is_empty():
        return null
    var base_path := "res://assets/polyhaven/" + folder + "/"
    var material := StandardMaterial3D.new()
    material.albedo_texture = load(base_path + diffuse_file) as Texture2D
    material.normal_enabled = true
    material.normal_texture = load(base_path + normal_file) as Texture2D
    material.normal_scale = 0.16 if asset_id == "asphalt_02" else 0.38
    if asset_id == "asphalt_02":
        material.albedo_color = Color(0.54, 0.54, 0.54)
    elif asset_id == "concrete_floor_01":
        material.albedo_color = Color(0.78, 0.78, 0.74)
    else:
        material.albedo_color = Color(0.82, 0.80, 0.76)
    material.roughness_texture = load(base_path + roughness_file) as Texture2D
    var ao_file := str(maps.get("ao", ""))
    if not ao_file.is_empty():
        material.ao_enabled = true
        material.ao_texture = load(base_path + ao_file) as Texture2D
    material.uv1_scale = uv_scale
    material.roughness = 1.0
    return material

func _box(label: String, position: Vector3, size: Vector3, color: Color, solid: bool = false) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = label
    var mesh := BoxMesh.new()
    mesh.size = size
    node.mesh = mesh
    node.position = position
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    node.material_override = material
    add_child(node)
    if solid:
        var body := StaticBody3D.new()
        body.name = label + " collision"
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        body.position = position
        body.add_child(collision)
        add_child(body)
    return node


# Street-facing residential detail pass. Geometry is deliberately modular so the
# district can later swap these authored pieces for higher-detail licensed assets.
func _make_residential_frontages() -> void:
    var plaster := Color(0.76, 0.70, 0.59)
    var trim := Color(0.89, 0.84, 0.73)
    var dark_metal := Color(0.075, 0.09, 0.095)
    var glass := Color(0.075, 0.16, 0.20)
    var concrete := Color(0.42, 0.43, 0.41)
    for side in [-1.0, 1.0]:
        for i in range(6):
            var z := -94.0 + float(i) * 23.0
            var width := 11.0 + float(i % 3)
            var height := 5.5 + float(i % 3) * 1.3
            var face_x: float = side * 17.0
            var facade_x: float = face_x - side * 0.11
            var upper_y := minf(height - 1.25, 4.25)
            # Deep-set street-facing windows with frames, sills and lintels.
            for floor in range(2):
                var wy := 1.85 if floor == 0 else upper_y
                for offset in [-3.15, 3.15]:
                    var wz: float = z + offset
                    _frontage_box("Facade window surround", Vector3(facade_x, wy, wz), Vector3(0.18, 1.72, 1.52), trim)
                    _frontage_box("Facade dark reveal", Vector3(facade_x - side * 0.105, wy, wz), Vector3(0.055, 1.48, 1.28), dark_metal)
                    _frontage_box("Facade reflective glazing", Vector3(facade_x - side * 0.14, wy, wz), Vector3(0.035, 1.29, 1.08), glass)
                    _frontage_box("Window centre mullion", Vector3(facade_x - side * 0.17, wy, wz), Vector3(0.045, 1.29, 0.055), trim)
                    _frontage_box("Window sill", Vector3(facade_x - side * 0.19, wy - 0.86, wz), Vector3(0.30, 0.12, 1.65), trim)
                    _frontage_box("Window lintel", Vector3(facade_x - side * 0.16, wy + 0.86, wz), Vector3(0.24, 0.13, 1.65), trim)
            # Recessed entrance, heavy door leaf, handle and sheltered porch.
            _frontage_box("Entrance recess", Vector3(facade_x - side * 0.06, 1.22, z), Vector3(0.20, 2.52, 2.0), dark_metal)
            _frontage_box("Main entrance door", Vector3(facade_x - side * 0.19, 1.18, z), Vector3(0.10, 2.22, 1.62), Color(0.24, 0.16, 0.105))
            _frontage_box("Door inset panel", Vector3(facade_x - side * 0.25, 1.30, z), Vector3(0.035, 1.45, 1.24), Color(0.34, 0.23, 0.15))
            _frontage_box("Door handle", Vector3(facade_x - side * 0.29, 1.12, z - 0.58), Vector3(0.045, 0.18, 0.045), Color(0.72, 0.59, 0.34))
            _frontage_box("Entrance canopy", Vector3(facade_x - side * 0.72, 2.62, z), Vector3(1.35, 0.16, 2.65), Color(0.19, 0.20, 0.19))
            _frontage_box("Entrance step upper", Vector3(side * 16.15, 0.16, z), Vector3(1.0, 0.22, 2.35), concrete)
            _frontage_box("Entrance step lower", Vector3(side * 15.65, 0.08, z), Vector3(1.0, 0.14, 2.65), concrete)
            # A proper projecting upper balcony with a top rail and vertical balusters.
            var balcony_z := z + 3.15
            _frontage_box("Balcony slab", Vector3(facade_x - side * 0.72, upper_y - 0.86, balcony_z), Vector3(1.25, 0.16, 3.45), concrete)
            _frontage_box("Balcony top rail", Vector3(facade_x - side * 1.28, upper_y - 0.12, balcony_z), Vector3(0.09, 0.09, 3.45), dark_metal)
            _frontage_box("Balcony lower rail", Vector3(facade_x - side * 1.28, upper_y - 0.78, balcony_z), Vector3(0.07, 0.07, 3.45), dark_metal)
            for baluster in range(9):
                var bz := balcony_z - 1.55 + float(baluster) * 0.39
                _frontage_box("Balcony baluster", Vector3(facade_x - side * 1.28, upper_y - 0.45, bz), Vector3(0.065, 0.68, 0.065), dark_metal)
            # Front boundary wall, gate piers, metal gate and a short driveway.
            var boundary_x: float = side * 14.0
            for segment in [-1.0, 1.0]:
                _frontage_box("Property boundary wall", Vector3(boundary_x, 0.68, z + segment * 5.1), Vector3(0.42, 1.36, 4.75), plaster, true)
                _frontage_box("Boundary wall coping", Vector3(boundary_x, 1.39, z + segment * 5.1), Vector3(0.58, 0.12, 4.9), trim)
            for gate_side in [-1.0, 1.0]:
                _frontage_box("Gate masonry pier", Vector3(boundary_x, 1.28, z + gate_side * 2.85), Vector3(0.72, 2.56, 0.72), trim, true)
                _frontage_box("Gate pier cap", Vector3(boundary_x, 2.62, z + gate_side * 2.85), Vector3(0.92, 0.16, 0.92), Color(0.25, 0.26, 0.24))
            _frontage_box("Metal sliding gate", Vector3(boundary_x - side * 0.12, 1.18, z), Vector3(0.12, 2.12, 5.1), dark_metal)
            for bar in range(13):
                var bar_z := z - 2.42 + float(bar) * 0.40
                _frontage_box("Gate vertical bar", Vector3(boundary_x - side * 0.20, 1.18, bar_z), Vector3(0.10, 2.0, 0.055), Color(0.36, 0.39, 0.37))
            _frontage_box("Gate upper rail", Vector3(boundary_x - side * 0.22, 2.18, z), Vector3(0.12, 0.10, 5.1), dark_metal)
            _frontage_box("Gate lower rail", Vector3(boundary_x - side * 0.22, 0.20, z), Vector3(0.12, 0.10, 5.1), dark_metal)
            _frontage_box("Concrete driveway", Vector3(side * 12.1, 0.045, z), Vector3(3.1, 0.09, 5.0), Color(0.38, 0.39, 0.37))
            # Low planting beds and warm entry lights give each property a lived-in edge.
            for garden_side in [-1.0, 1.0]:
                var garden_z: float = z + garden_side * 6.7
                _frontage_box("Raised garden bed", Vector3(side * 15.4, 0.28, garden_z), Vector3(0.9, 0.42, 2.2), Color(0.31, 0.27, 0.20))
                for plant in range(3):
                    var shrub := MeshInstance3D.new()
                    shrub.name = "Residential shrub"
                    var shrub_mesh := SphereMesh.new()
                    shrub_mesh.radius = 0.42
                    shrub_mesh.height = 0.72
                    shrub_mesh.radial_segments = 12
                    shrub_mesh.rings = 6
                    shrub.mesh = shrub_mesh
                    shrub.position = Vector3(side * (15.35 + float(plant % 2) * 0.18), 0.72, garden_z - 0.62 + float(plant) * 0.62)
                    var shrub_material := StandardMaterial3D.new()
                    shrub_material.albedo_color = Color(0.10, 0.24 + float(plant) * 0.025, 0.12)
                    shrub_material.roughness = 0.98
                    shrub.material_override = shrub_material
                    shrub.add_to_group("residential_landscaping")
                    add_child(shrub)
            _frontage_box("Warm porch wall light", Vector3(facade_x - side * 0.22, 2.18, z - 1.55), Vector3(0.12, 0.32, 0.16), Color(0.95, 0.69, 0.32))
            _frontage_box("House number plaque", Vector3(facade_x - side * 0.24, 2.12, z + 1.55), Vector3(0.06, 0.24, 0.34), Color(0.12, 0.15, 0.15))


func _frontage_box(label: String, position: Vector3, size: Vector3, color: Color, solid: bool = false) -> MeshInstance3D:
    var piece := _box(label, position, size, color, solid)
    piece.add_to_group("city_architecture_detail")
    return piece


func _make_pedestrian_crossing() -> void:
    # A complete marked crossing at the district entrance ties the sidewalks together.
    var crossing_z := 27.0
    var marking := Color(0.88, 0.87, 0.80)
    var signal_dark := Color(0.075, 0.085, 0.09)
    var signal_red := Color(0.72, 0.12, 0.08)
    var signal_amber := Color(0.95, 0.52, 0.08)
    var signal_green := Color(0.12, 0.56, 0.25)
    for stripe in range(9):
        var stripe_z := crossing_z - 3.55 + float(stripe) * 0.89
        var bar := _box("Pedestrian crossing white bar", Vector3(0.0, 0.105, stripe_z), Vector3(ROAD_WIDTH - 1.2, 0.035, 0.48), marking)
        bar.add_to_group("pedestrian_crossing_marking")
    for side in [-1.0, 1.0]:
        # Tapered-looking curb ramps are built from low-profile layered concrete pieces.
        _box("Crossing curb ramp", Vector3(side * 8.05, 0.105, crossing_z), Vector3(1.25, 0.12, 2.8), Color(0.54, 0.53, 0.49))
        _box("Tactile warning paving", Vector3(side * 8.65, 0.19, crossing_z), Vector3(0.72, 0.055, 1.55), Color(0.78, 0.62, 0.34))
        for post in [-1.0, 1.0]:
            var bollard_x: float = side * 8.15
            var bollard_z: float = crossing_z + post * 2.15
            var bollard := _box("Pedestrian safety bollard", Vector3(bollard_x, 0.56, bollard_z), Vector3(0.22, 1.12, 0.22), Color(0.17, 0.19, 0.19), true)
            bollard.add_to_group("pedestrian_crossing_bollard")
            _box("Bollard reflective band", Vector3(bollard_x, 0.78, bollard_z), Vector3(0.235, 0.16, 0.235), marking)
        # Pedestrian signal poles and compact signal heads.
        var pole_x: float = side * 7.55
        var pole_z := crossing_z - 4.7
        _box("Pedestrian signal pole", Vector3(pole_x, 2.35, pole_z), Vector3(0.13, 4.7, 0.13), signal_dark, true)
        var signal_head := _box("Pedestrian signal head", Vector3(pole_x, 4.25, pole_z + side * 0.16), Vector3(0.48, 0.78, 0.30), signal_dark)
        signal_head.add_to_group("pedestrian_crossing_signal")
        _box("Pedestrian signal red lens", Vector3(pole_x, 4.42, pole_z + side * 0.34), Vector3(0.25, 0.17, 0.045), signal_red)
        _box("Pedestrian signal amber lens", Vector3(pole_x, 4.23, pole_z + side * 0.34), Vector3(0.25, 0.17, 0.045), signal_amber)
        _box("Pedestrian signal green lens", Vector3(pole_x, 4.04, pole_z + side * 0.34), Vector3(0.25, 0.17, 0.045), signal_green)
        _box("Crossing instruction plate", Vector3(pole_x, 1.65, pole_z + side * 0.12), Vector3(0.55, 0.48, 0.12), Color(0.12, 0.20, 0.17))
        # Drain grates at the low edge of each ramp.
        for drain in [-1.0, 1.0]:
            var grate_z: float = crossing_z + drain * 1.85
            _box("Roadside storm drain", Vector3(side * 7.55, 0.115, grate_z), Vector3(0.62, 0.045, 0.82), signal_dark)
            for slot in range(5):
                _box("Storm drain grate slot", Vector3(side * 7.55, 0.143, grate_z - 0.30 + float(slot) * 0.15), Vector3(0.66, 0.018, 0.035), Color(0.43, 0.46, 0.45))
    # Stop lines and edge guidance make the crossing legible to drivers.
    for side in [-1.0, 1.0]:
        _box("Vehicle stop line", Vector3(0.0, 0.105, crossing_z - side * 4.35), Vector3(ROAD_WIDTH - 0.7, 0.035, 0.16), marking)
    # Raised tactile route markers sit clear of the crossing stripes.
    for side in [-1.0, 1.0]:
        for tile in range(4):
            _box("Tactile paving stud", Vector3(side * 8.65, 0.225, crossing_z - 0.55 + float(tile) * 0.36), Vector3(0.09, 0.045, 0.09), Color(0.92, 0.78, 0.48))
