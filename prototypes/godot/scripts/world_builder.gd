extends Node3D
class_name WorldBuilder

const ROAD_LENGTH := 150.0
const ROAD_WIDTH := 15.0

func build() -> void:
    _make_environment()
    _make_ground()
    _make_road()
    _make_blocks()
    _make_street_lights()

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
            _tree(side * 11.8, z + 5.5)
    if facade_kit != null:
        facade_kit.free()

func _assemble_residence_facade(parts: Dictionary, side: float, center_x: float, center_z: float, width: float, height: float) -> void:
    var wall_names := ["wall_window_centered_large_01", "wall_window_centered_double_01"]
    var window_names := ["window_centered_large_01", "window_centered_double_01"]
    var y_scale := height / 6.0
    var face_x := center_x - side * (width * 0.5 + 0.035)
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
