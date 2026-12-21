extends Node3D
## Renderer Diagnosis Sonar - observation scene.
## Stations 1-7 are built in code from primitives only (no external assets).
## This scene does not diagnose or fix anything automatically.
## Switch the renderer in the editor (top-right) and reopen the project
## to compare the same scene across Forward+ / Mobile / Compatibility.

const DEPTH_SHADER := preload("res://shaders/depth_foam.gdshader")
const TINT_SHADER := preload("res://shaders/tint_ramp.gdshader")
const POW_SHADER := preload("res://shaders/vertex_pow.gdshader")

var depth_material: ShaderMaterial
var pow_material: ShaderMaterial
var station_markers: Array[Dictionary] = []


func _ready() -> void:
	_build_environment()
	_build_camera_and_light()
	_build_ground()
	_station_1_features()
	_station_2_shader_foundation()
	_station_3_depth()
	_station_4_tint()
	_station_5_fog()
	_station_6_vertex_color()
	_station_7_shadows()
	_build_ui()


# --- helpers -------------------------------------------------------------

func _ramp_texture() -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.43, 0.75, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.09, 0.13, 0.25),
		Color(0.15, 0.43, 0.47),
		Color(0.59, 0.71, 0.59),
		Color(0.96, 0.88, 0.71),
	])
	var tex := GradientTexture1D.new()
	tex.gradient = gradient
	tex.width = 256
	return tex


func _safe_set(obj: Object, prop: String, value: Variant) -> void:
	for p in obj.get_property_list():
		if p.name == prop:
			obj.set(prop, value)
			return


func _material(color: Color, emission: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m


func _box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color, emission)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sphere(parent: Node3D, pos: Vector3, radius: float, color: Color, emission: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.material = _material(color, emission)
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


func _label(parent: Node3D, pos: Vector3, text: String) -> void:
	station_markers.append({"world": parent.to_global(pos), "caption": text})


func _station(pos: Vector3, title: String, label_height: float = 3.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_label(root, Vector3(0, label_height, 0), title)
	return root


# --- scene ---------------------------------------------------------------

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	_safe_set(env, "background_mode", Environment.BG_COLOR)
	_safe_set(env, "background_color", Color(0.10, 0.16, 0.19))
	_safe_set(env, "ambient_light_source", Environment.AMBIENT_SOURCE_COLOR)
	_safe_set(env, "ambient_light_color", Color(0.80, 0.84, 0.88))
	_safe_set(env, "ambient_light_energy", 0.28)
	_safe_set(env, "tonemap_mode", Environment.TONE_MAPPER_FILMIC)
	# Trap 1: glow exists in all renderers, implementations differ.
	_safe_set(env, "glow_enabled", true)
	_safe_set(env, "glow_intensity", 0.8)
	_safe_set(env, "glow_strength", 1.2)
	_safe_set(env, "glow_bloom", 0.1)
	# Trap 1: SSAO is in Forward+ and Compatibility (simplified), not Mobile.
	_safe_set(env, "ssao_enabled", true)
	_safe_set(env, "ssao_radius", 1.5)
	_safe_set(env, "ssao_intensity", 2.0)
	# Trap 5: fog and ambient light can look different per renderer.
	_safe_set(env, "fog_enabled", true)
	_safe_set(env, "fog_sky_affect", 0.0)
	_safe_set(env, "fog_light_color", Color(0.32, 0.44, 0.49))
	_safe_set(env, "fog_density", 0.006)
	we.environment = env
	add_child(we)


func _build_camera_and_light() -> void:
	var cam := Camera3D.new()
	cam.position = Vector3(5.8, 18.5, 25.5)
	cam.fov = 37.5
	add_child(cam)
	cam.look_at(Vector3(0, 0.2, -0.5), Vector3.UP)
	cam.current = true

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.94
	add_child(sun)


func _build_ground() -> void:
	# A single research platform connects the observation objects.
	_box(self, Vector3(0, -0.56, -2.3), Vector3(22.0, 0.9, 19.2), Color(0.29, 0.36, 0.38))
	_box(self, Vector3(0, -0.10, -2.3), Vector3(21.5, 0.18, 18.7), Color(0.37, 0.45, 0.44))
	# Inset walkways mark the circulation routes without hiding test surfaces.
	# Short dashed guides lead between areas of the platform.
	for i in 8:
		_box(self, Vector3(-3.8, 0.006, 4.8 - float(i) * 0.82), Vector3(0.12, 0.02, 0.44), Color(0.91, 0.73, 0.43))
	for i in 7:
		_box(self, Vector3(3.8, 0.006, 3.4 - float(i) * 0.82), Vector3(0.12, 0.02, 0.44), Color(0.91, 0.73, 0.43))
	# A few dark structural rims emphasize the edge of the platform.
	for x in [-10.9, 10.9]:
		_box(self, Vector3(x, 0.09, -2.3), Vector3(0.18, 0.22, 19.1), Color(0.18, 0.26, 0.28))
	_box(self, Vector3(0, 0.09, 7.2), Vector3(22.0, 0.22, 0.18), Color(0.18, 0.26, 0.28))


func _station_1_features() -> void:
	var s := _station(Vector3(-7.4, 0, -4.1), "1  Glow / SSAO / Decal", 3.5)
	# Emissive sphere: glow implementation and range differ per renderer.
	_box(s, Vector3(-1.2, 0.24, 0), Vector3(2.1, 0.48, 2.1), Color(0.23, 0.32, 0.35))
	_box(s, Vector3(-1.2, 0.72, 0), Vector3(1.0, 0.48, 1.0), Color(0.70, 0.49, 0.24))
	_sphere(s, Vector3(-1.2, 1.6, 0), 0.9, Color(1.0, 0.55, 0.2), 3.0)
	# Corner boxes: SSAO presence (absent on Mobile, simplified on Compatibility).
	_box(s, Vector3(1.2, 1.0, -0.8), Vector3(2.0, 2.0, 0.3), Color(0.8, 0.8, 0.82))
	_box(s, Vector3(0.4, 1.0, 0.2), Vector3(0.3, 2.0, 2.0), Color(0.75, 0.75, 0.78))
	_box(s, Vector3(1.2, 0.5, 0.2), Vector3(1.2, 1.0, 1.2), Color(0.6, 0.65, 0.7))
	# Decal: supported in Compatibility since 4.8, with count limits.
	var decal := Decal.new()
	decal.position = Vector3(-1.2, 0.15, 1.6)
	decal.size = Vector3(1.6, 1.2, 1.6)
	var decal_tex := GradientTexture2D.new()
	decal_tex.gradient = _ramp_texture().gradient
	decal_tex.width = 64
	decal_tex.height = 64
	_safe_set(decal, "texture_albedo", decal_tex)
	s.add_child(decal)


func _station_2_shader_foundation() -> void:
	var s := _station(Vector3(6.8, 0, -5.4), "2  Renderer / Driver", 3.3)
	# No dedicated demo: check the renderer name shown at the top of the
	# screen, and confirm no unintended fallback to Compatibility happened.
	_box(s, Vector3(0, 1.0, 0), Vector3(2.0, 2.0, 2.0), Color(0.35, 0.55, 0.8))
	_box(s, Vector3(0, 0.12, 0.1), Vector3(2.6, 0.24, 2.6), Color(0.24, 0.34, 0.38))
	_box(s, Vector3(0, 2.14, -0.15), Vector3(2.35, 0.28, 2.4), Color(0.25, 0.34, 0.36))
	_box(s, Vector3(0.3, 1.4, 1.01), Vector3(1.15, 0.30, 0.07), Color(0.13, 0.23, 0.25))


func _station_3_depth() -> void:
	var s := _station(Vector3(0, 0, 3.5), "3  Depth foam", 2.3)
	# Submerged boxes under a translucent water quad using depth foam.
	for x in [-2.28, 2.28]:
		_box(s, Vector3(x, 0.27, 0), Vector3(0.16, 0.54, 3.9), Color(0.72, 0.74, 0.70))
	for z in [-1.88, 1.88]:
		_box(s, Vector3(0, 0.27, z), Vector3(4.7, 0.54, 0.16), Color(0.72, 0.74, 0.70))
	_box(s, Vector3(-1.0, 0.4, 0), Vector3(1.4, 1.6, 1.4), Color(0.7, 0.6, 0.45))
	_box(s, Vector3(1.0, 0.2, 0.4), Vector3(1.2, 1.2, 1.2), Color(0.55, 0.5, 0.42))
	depth_material = ShaderMaterial.new()
	depth_material.shader = DEPTH_SHADER
	depth_material.set_shader_parameter("use_renderer_branch", true)
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(4.4, 3.6)
	plane.material = depth_material
	water.mesh = plane
	water.position = Vector3(0, 0.85, 0)
	s.add_child(water)


func _station_4_tint() -> void:
	var s := _station(Vector3(-7.0, 0, 3.2), "4  Ramp / Tint", 2.9)
	_box(s, Vector3(0, 0.20, 0), Vector3(5.8, 0.4, 2.0), Color(0.30, 0.38, 0.39))
	var tints := [Color(1, 1, 1), Color(1.0, 0.6, 0.5), Color(0.5, 0.75, 1.0)]
	for i in tints.size():
		var mat := ShaderMaterial.new()
		mat.shader = TINT_SHADER
		mat.set_shader_parameter("ramp", _ramp_texture())
		mat.set_shader_parameter("tint", tints[i])
		var mi := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.85
		mesh.height = 1.7
		mesh.material = mat
		mi.mesh = mesh
		mi.position = Vector3(-1.8 + float(i) * 1.8, 1.3, 0)
		s.add_child(mi)


func _station_5_fog() -> void:
	var s := _station(Vector3(-1.4, 0, -7.0), "5  Fog / Ambient", 4.4)
	for i in 5:
		var z := 2.0 - float(i) * 1.6
		_box(s, Vector3(float(i) * 0.52 - 1.0, 1.5, z), Vector3(0.8, 3.0, 0.8), Color(0.35, 0.4, 0.55))


func _station_6_vertex_color() -> void:
	var s := _station(Vector3(7.0, 0, 2.8), "6  Vertex colour", 3.4)
	pow_material = ShaderMaterial.new()
	pow_material.shader = POW_SHADER
	pow_material.set_shader_parameter("dangerous", false)
	var mi := MeshInstance3D.new()
	mi.mesh = _vertex_color_grid()
	mi.material_override = pow_material
	mi.position = Vector3(0, 1.65, 0)
	_box(s, Vector3(0, 0.22, 0), Vector3(3.85, 0.44, 1.8), Color(0.23, 0.31, 0.32))
	mi.rotation_degrees = Vector3(-25, 0, 0)
	s.add_child(mi)


func _vertex_color_grid() -> ArrayMesh:
	var n := 10
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for y in n + 1:
		for x in n + 1:
			var fx := float(x) / float(n)
			var fy := float(y) / float(n)
			verts.append(Vector3((fx - 0.5) * 3.4, (fy - 0.5) * 2.6, 0))
			normals.append(Vector3(0, 0, 1))
			colors.append(Color(fx * 0.25, fy * 0.25, 0.12))
	for y in n:
		for x in n:
			var a := y * (n + 1) + x
			var b := a + 1
			var c := a + n + 1
			var d := c + 1
			indices.append_array([a, c, b, b, c, d])
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _station_7_shadows() -> void:
	var s := _station(Vector3(0.8, 0, -1.6), "7  Shadows", 3.6)
	# Small objects: contact-area shadow strength and mid-distance sharpness.
	# Contact shadows are Forward+ only (4.8). PCSS availability differs.
	for i in 12:
		var x := -1.8 + float(i % 4) * 1.2
		var z := -0.6 + float(int(i / 4)) * 0.9
		var h := 0.35 + float(i % 3) * 0.3
		_box(s, Vector3(x, h * 0.5, z), Vector3(0.55, h, 0.55), Color(0.72, 0.68, 0.6))
	_box(s, Vector3(0, 1.4, -1.7), Vector3(3.6, 2.8, 0.4), Color(0.82, 0.8, 0.76))


# --- UI ------------------------------------------------------------------

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var header := ColorRect.new()
	header.color = Color(0.08, 0.15, 0.18, 0.97)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_bottom = 80
	layer.add_child(header)

	var footer := ColorRect.new()
	footer.color = Color(0.08, 0.15, 0.18, 0.97)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -80
	layer.add_child(footer)

	var marker_style := StyleBoxFlat.new()
	marker_style.bg_color = Color(0.08, 0.15, 0.18, 0.90)
	marker_style.content_margin_left = 8
	marker_style.content_margin_right = 8
	marker_style.content_margin_top = 3
	marker_style.content_margin_bottom = 4
	marker_style.corner_radius_top_left = 4
	marker_style.corner_radius_top_right = 4
	marker_style.corner_radius_bottom_left = 4
	marker_style.corner_radius_bottom_right = 4

	var cam := get_viewport().get_camera_3d()
	for station in station_markers:
		var marker := Label.new()
		marker.text = station.caption
		marker.add_theme_font_size_override("font_size", 16)
		marker.add_theme_stylebox_override("normal", marker_style)
		marker.add_theme_color_override("font_color", Color(0.94, 0.97, 0.95))
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(marker)
		var target: Vector2 = cam.unproject_position(station.world)
		marker.position = target - marker.get_minimum_size() * 0.5

	var info := Label.new()
	info.position = Vector2(24, 12)
	info.add_theme_font_size_override("font_size", 20)
	info.add_theme_color_override("font_color", Color(0.94, 0.97, 0.95))
	info.text = "Renderer Diagnosis Sonar    |    %s / %s    |    Godot %s\nSwitch renderer in the editor and reopen to compare." % [
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_current_rendering_driver_name(),
		Engine.get_version_info().string,
	]
	layer.add_child(info)

	var depth_button := Button.new()
	depth_button.text = "Trap 3: renderer branch ON"
	depth_button.position = Vector2(24, 662)
	depth_button.toggle_mode = true
	depth_button.button_pressed = true
	depth_button.toggled.connect(func(on: bool) -> void:
		depth_material.set_shader_parameter("use_renderer_branch", on)
		depth_button.text = "Trap 3: renderer branch %s" % ("ON" if on else "OFF (broken on Compatibility)")
	)
	layer.add_child(depth_button)

	var pow_button := Button.new()
	pow_button.text = "Trap 6: dangerous pow OFF"
	pow_button.position = Vector2(470, 662)
	pow_button.toggle_mode = true
	pow_button.button_pressed = false
	pow_button.toggled.connect(func(on: bool) -> void:
		pow_material.set_shader_parameter("dangerous", on)
		pow_button.text = "Trap 6: dangerous pow %s" % ("ON - WARNING: may flash" if on else "OFF")
	)
	layer.add_child(pow_button)
