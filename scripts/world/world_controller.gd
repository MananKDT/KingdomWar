extends Node3D

const CAMERA_SCRIPT = preload("res://scripts/camera/strategy_camera.gd")
const WATER_SHADER = preload("res://shaders/water.gdshader")

var camera: StrategyCamera
var selection_marker: MeshInstance3D
var coordinate_label: Label
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	_build_environment()
	_build_camera()
	_build_ui()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.31, 0.48)
	sky_material.sky_horizon_color = Color(0.72, 0.82, 0.84)
	sky_material.ground_bottom_color = Color(0.12, 0.18, 0.16)
	sky_material.ground_horizon_color = Color(0.48, 0.56, 0.49)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 1.05
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.68, 0.77, 0.78)
	environment.fog_density = 0.0025
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	add_child(sun)

	_create_island()
	_create_water()
	_create_paths()
	_create_vegetation()
	_create_mountains()
	_create_selection_marker()
	_create_ambient_particles()

func _create_island() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(100, 100)
	mesh.subdivide_width = 100
	mesh.subdivide_depth = 100
	var terrain := MeshInstance3D.new()
	terrain.name = "SelectableTerrain"
	terrain.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.43, 0.20)
	mat.roughness = 1.0
	mat.vertex_color_use_as_albedo = false
	terrain.material_override = mat
	terrain.position.y = -0.25
	terrain.create_trimesh_collision()
	add_child(terrain)

	# Raised green central plateau and gentle rolling hills.
	for i in range(24):
		var hill := _make_primitive(Mesh.PRIMITIVE_SPHERE, Vector3(rng.randf_range(-39, 39), rng.randf_range(0.1, 1.0), rng.randf_range(-39, 39)), Vector3(rng.randf_range(5, 12), rng.randf_range(0.7, 2.2), rng.randf_range(5, 12)), Color(0.25 + rng.randf() * 0.08, 0.43 + rng.randf() * 0.08, 0.19, 1))
		add_child(hill)

func _create_water() -> void:
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(160, 160)
	water.mesh = plane
	water.position.y = -1.15
	var material := ShaderMaterial.new()
	material.shader = WATER_SHADER
	water.material_override = material
	add_child(water)

func _create_paths() -> void:
	_add_path(Vector3(-38, 0.015, 5), Vector3(76, 0.08, 5), Color(0.43, 0.34, 0.22))
	_add_path(Vector3(0, 0.025, -38), Vector3(5, 0.09, 76), Color(0.47, 0.39, 0.27))
	for i in range(90):
		var stone := _make_primitive(Mesh.PRIMITIVE_BOX, Vector3(rng.randf_range(-4, 4), 0.08, rng.randf_range(-4, 4)), Vector3(rng.randf_range(0.35, 0.8), 0.12, rng.randf_range(0.35, 0.8)), Color(0.48, 0.49, 0.43))
		stone.position.x += signf(stone.position.x) * 5.0
		add_child(stone)

func _add_path(pos: Vector3, size: Vector3, color: Color) -> void:
	var path := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	path.mesh = box
	path.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	path.material_override = mat
	add_child(path)

func _create_vegetation() -> void:
	for i in range(210):
		var x := rng.randf_range(-46, 46)
		var z := rng.randf_range(-46, 46)
		if absf(x) < 5.0 or absf(z) < 5.0:
			continue
		var tree := Node3D.new()
		tree.position = Vector3(x, 0, z)
		var trunk := _make_primitive(Mesh.PRIMITIVE_CYLINDER, Vector3(0, 1.0, 0), Vector3(0.32, 2.0, 0.32), Color(0.28, 0.17, 0.09))
		var crown := _make_primitive(Mesh.PRIMITIVE_SPHERE, Vector3(0, 2.8, 0), Vector3(rng.randf_range(1.2, 1.8), rng.randf_range(1.5, 2.1), rng.randf_range(1.2, 1.8)), Color(0.12 + rng.randf() * 0.08, 0.31 + rng.randf() * 0.12, 0.12))
		tree.add_child(trunk)
		tree.add_child(crown)
		add_child(tree)
	for i in range(180):
		var rock := _make_primitive(Mesh.PRIMITIVE_SPHERE, Vector3(rng.randf_range(-48, 48), 0.25, rng.randf_range(-48, 48)), Vector3(rng.randf_range(0.25, 0.9), rng.randf_range(0.2, 0.7), rng.randf_range(0.25, 0.9)), Color(0.35, 0.38, 0.34))
		add_child(rock)
	for i in range(260):
		var bush := _make_primitive(Mesh.PRIMITIVE_SPHERE, Vector3(rng.randf_range(-47, 47), 0.25, rng.randf_range(-47, 47)), Vector3(0.45, 0.35, 0.45), Color(0.16, 0.34, 0.12))
		add_child(bush)

func _create_mountains() -> void:
	for i in range(32):
		var angle := TAU * float(i) / 32.0
		var radius := rng.randf_range(56, 68)
		var mountain := _make_primitive(Mesh.PRIMITIVE_CONE, Vector3(cos(angle) * radius, rng.randf_range(5, 10), sin(angle) * radius), Vector3(rng.randf_range(8, 13), rng.randf_range(12, 23), rng.randf_range(8, 13)), Color(0.29, 0.34, 0.34))
		add_child(mountain)

func _create_selection_marker() -> void:
	selection_marker = MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.62
	ring.outer_radius = 0.82
	ring.rings = 4
	ring.ring_segments = 32
	selection_marker.mesh = ring
	selection_marker.rotation_degrees.x = 90
	selection_marker.position.y = 0.12
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.78, 0.18)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.58, 0.08)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	selection_marker.material_override = mat
	selection_marker.visible = false
	add_child(selection_marker)

func _create_ambient_particles() -> void:
	var particles := GPUParticles3D.new()
	particles.amount = 80
	particles.lifetime = 8.0
	particles.position = Vector3(0, 5, 0)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.2, 0.4, 0.1)
	process.spread = 90.0
	process.initial_velocity_min = 0.1
	process.initial_velocity_max = 0.35
	process.gravity = Vector3(0, 0.02, 0)
	process.scale_min = 0.025
	process.scale_max = 0.07
	particles.process_material = process
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.035
	particle_mesh.height = 0.07
	particles.draw_pass_1 = particle_mesh
	add_child(particles)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.set_script(CAMERA_SCRIPT)
	camera.name = "StrategyCamera"
	camera.position = Vector3(0, 30, 30)
	camera.current = true
	add_child(camera)
	camera.ground_tapped.connect(_on_ground_tapped)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.custom_minimum_size = Vector2(270, 74)
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "KINGDOMWAR  •  WORLD EXPLORATION"
	heading.add_theme_font_size_override("font_size", 15)
	column.add_child(heading)
	coordinate_label = Label.new()
	coordinate_label.text = "Tap the ground to select terrain"
	column.add_child(coordinate_label)
	var help := Label.new()
	help.text = "Drag: move   •   Pinch / wheel: zoom   •   Q / E: rotate"
	help.add_theme_font_size_override("font_size", 12)
	column.add_child(help)

func _on_ground_tapped(screen_position: Vector2) -> void:
	var origin := camera.project_ray_origin(screen_position)
	var direction := camera.project_ray_normal(screen_position)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 300.0)
	query.collide_with_areas = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var point: Vector3 = hit.position
	selection_marker.global_position = Vector3(point.x, point.y + 0.15, point.z)
	selection_marker.visible = true
	coordinate_label.text = "Selected: X %.1f   Z %.1f" % [point.x, point.z]

func _make_primitive(kind: int, pos: Vector3, scale_value: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh: PrimitiveMesh
	match kind:
		Mesh.PRIMITIVE_BOX:
			mesh = BoxMesh.new()
		Mesh.PRIMITIVE_CYLINDER:
			mesh = CylinderMesh.new()
		Mesh.PRIMITIVE_CONE:
			mesh = PrismMesh.new()
		_:
			mesh = SphereMesh.new()
	instance.mesh = mesh
	instance.position = pos
	instance.scale = scale_value
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	instance.material_override = mat
	return instance
