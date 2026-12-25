extends Node
## Renderer Sonar for Godot 4.8. Register this file as an Autoload.
const CAPTURE_KEY := KEY_F2
const VERSION := "snapshot-preview-1"
const ICON := '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128" viewBox="0 0 128 128"><g transform="translate(19.799 6.665) rotate(8) scale(1.125)"><rect width="92" height="90" rx="15" fill="#102F42" stroke="#92F1D1" stroke-width="5.867"/><rect x="6.67" y="18" width="78.66" height="65.33" rx="10" fill="#FFFBEA"/><circle cx="15" cy="10" r="3.65" fill="#92F1D1"/><circle cx="28" cy="10" r="3.65" fill="#92F1D1"/><g transform="translate(46 50.66) scale(0.94)"><circle cx="0" cy="0" r="30" fill="#B28AFF"/><path fill="#4718AD" d="M-24 18Q16 31 24 -18A30 30 0 0 1 -24 18Z"/><circle cx="-11" cy="-12" r="6.3" fill="#fff"/><circle cx="20" cy="-10" r="1.5" fill="#4718AD"/><circle cx="14" cy="-4" r="1.5" fill="#4718AD"/><circle cx="20" cy="-2" r="2.5" fill="#4718AD"/><circle cx="13" cy="4" r="2.5" fill="#4718AD"/><circle cx="6" cy="10" r="2.6" fill="#4718AD"/><circle cx="-2" cy="14" r="2.8" fill="#4718AD"/><circle cx="-10" cy="15" r="2.7" fill="#4718AD"/><circle cx="-18" cy="15" r="1.7" fill="#4718AD"/><circle cx="-6" cy="8" r="1.25" fill="#4718AD"/><circle cx="3" cy="4" r="1.3" fill="#4718AD"/><circle cx="8" cy="-2" r="1.2" fill="#4718AD"/></g></g></svg>'

# Only read reviewed engine properties. Never enumerate a project's script variables.
const ENVIRONMENT_FIELDS := [
	"background_mode", "background_color", "background_energy_multiplier",
	"background_intensity", "background_canvas_max_layer", "sky_custom_fov",
	"sky_rotation", "ambient_light_source", "ambient_light_color",
	"ambient_light_sky_contribution", "ambient_light_energy", "reflected_light_source",
	"tonemap_mode", "tonemap_exposure", "tonemap_white",
	"tonemap_agx_white", "tonemap_agx_contrast", "ssr_enabled",
	"ssr_max_steps", "ssr_fade_in", "ssr_fade_out",
	"ssr_depth_tolerance", "ssao_enabled", "ssao_radius",
	"ssao_intensity", "ssao_power", "ssao_detail",
	"ssao_horizon", "ssao_sharpness", "ssao_light_affect",
	"ssao_ao_channel_affect", "ssil_enabled", "ssil_radius",
	"ssil_intensity", "ssil_sharpness", "ssil_normal_rejection",
	"sdfgi_enabled", "sdfgi_use_occlusion", "sdfgi_read_sky_light",
	"sdfgi_bounce_feedback", "sdfgi_cascades", "sdfgi_min_cell_size",
	"sdfgi_y_scale", "sdfgi_energy", "sdfgi_normal_bias",
	"sdfgi_probe_bias", "glow_enabled", "glow_levels/1",
	"glow_levels/2", "glow_levels/3", "glow_levels/4",
	"glow_levels/5", "glow_levels/6", "glow_levels/7",
	"glow_normalized", "glow_intensity", "glow_strength",
	"glow_mix", "glow_bloom", "glow_blend_mode",
	"glow_hdr_threshold", "glow_hdr_scale", "glow_hdr_luminance_cap",
	"glow_map_strength", "fog_enabled", "fog_mode",
	"fog_light_color", "fog_light_energy", "fog_sun_scatter",
	"fog_density", "fog_aerial_perspective", "fog_sky_affect",
	"fog_height", "fog_height_density", "fog_depth_curve",
	"fog_depth_begin", "fog_depth_end", "volumetric_fog_enabled",
	"volumetric_fog_density", "volumetric_fog_albedo", "volumetric_fog_emission",
	"volumetric_fog_emission_energy", "volumetric_fog_gi_inject", "volumetric_fog_anisotropy",
	"volumetric_fog_length", "volumetric_fog_detail_spread", "volumetric_fog_ambient_inject",
	"volumetric_fog_sky_affect", "volumetric_fog_temporal_reprojection_enabled", "volumetric_fog_temporal_reprojection_amount",
	"adjustment_enabled", "adjustment_brightness", "adjustment_contrast",
	"adjustment_saturation",
]

const PRACTICAL_FIELDS := [
	"exposure_sensitivity", "exposure_multiplier", "auto_exposure_enabled",
	"auto_exposure_scale", "auto_exposure_speed", "dof_blur_far_enabled",
	"dof_blur_far_distance", "dof_blur_far_transition", "dof_blur_near_enabled",
	"dof_blur_near_distance", "dof_blur_near_transition", "dof_blur_amount",
	"auto_exposure_min_sensitivity", "auto_exposure_max_sensitivity",
]

const PHYSICAL_FIELDS := [
	"exposure_sensitivity", "exposure_multiplier", "auto_exposure_enabled",
	"auto_exposure_scale", "auto_exposure_speed", "frustum_focus_distance",
	"frustum_focal_length", "frustum_near", "frustum_far",
	"exposure_aperture", "exposure_shutter_speed", "auto_exposure_min_exposure_value",
	"auto_exposure_max_exposure_value",
]

const VIEWPORT_FIELDS := [
	"disable_3d", "use_xr", "transparent_bg",
	"snap_2d_transforms_to_pixel", "snap_2d_vertices_to_pixel", "msaa_2d",
	"msaa_3d", "screen_space_aa", "use_taa",
	"use_debanding", "use_occlusion_culling", "mesh_lod_threshold",
	"debug_draw", "use_hdr_2d", "scaling_3d_mode",
	"scaling_3d_scale", "texture_mipmap_bias", "anisotropic_filtering_level",
	"fsr_sharpness", "vrs_mode", "vrs_update_mode",
	"canvas_item_default_texture_filter", "canvas_item_default_texture_repeat", "gui_snap_controls_to_pixels",
	"sdf_oversize", "sdf_scale", "positional_shadow_atlas_size",
	"positional_shadow_atlas_16_bits", "positional_shadow_atlas_quad_0", "positional_shadow_atlas_quad_1",
	"positional_shadow_atlas_quad_2", "positional_shadow_atlas_quad_3", "canvas_cull_mask",
	"oversampling", "oversampling_override",
]

const PROJECT_FIELDS := [
	"rendering/renderer/rendering_method", "display/window/stretch/mode",
	"display/window/stretch/aspect", "rendering/anti_aliasing/quality/msaa_2d",
	"rendering/anti_aliasing/quality/msaa_3d", "rendering/anti_aliasing/quality/use_taa",
	"rendering/anti_aliasing/quality/screen_space_aa", "rendering/scaling_3d/mode",
	"rendering/scaling_3d/scale", "rendering/viewport/hdr_2d",
	"rendering/lights_and_shadows/use_physical_light_units",
	"rendering/lights_and_shadows/directional_shadow/size",
	"rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality",
	"rendering/lights_and_shadows/positional_shadow/soft_shadow_filter_quality",
]
const LIGHT_FIELDS := [
	"global_position", "global_rotation", "light_color", "light_energy", "light_negative",
	"light_indirect_energy", "light_volumetric_fog_energy", "light_bake_mode", "light_cull_mask",
	"shadow_enabled", "shadow_bias", "shadow_normal_bias", "shadow_caster_mask", "shadow_opacity",
]
const LIMITS := [
	"Root viewport only. Settings are sampled before drawing, PNG read after drawing.",
	"No proof of GPU synchronization, effect application or light contribution.",
	"Light3D nodes in the root World3D only. Other worlds counted separately.",
	"Internal nodes, server-only lights, Light2D, materials and shader parameters excluded.",
	"Paths identify nodes within this run only. Null references mean unassigned unless noted.",
]

var _output := ""
var _problem := ""
var _busy := false
var _layer: RID
var _item: RID
var _icon: ImageTexture
var _notice_id := 0


func _ready() -> void:
	set_process_input(false)
	if (not OS.has_feature("editor_runtime") or OS.has_feature("template")
			or Engine.is_editor_hint() or DisplayServer.get_name() == "headless"):
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	_create_notice()
	var key := OS.get_keycode_string(CAPTURE_KEY)
	if key.is_empty() or CAPTURE_KEY in [KEY_NONE, KEY_UNKNOWN]:
		_problem = "Invalid capture key"
	else:
		_problem = _prepare_output()
		set_process_input(true)
	if _problem.is_empty():
		_notify("Ready · " + key, "Output: " + _output)
	else:
		_notify("Not ready · " + _problem, _output, true)


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if event.keycode != CAPTURE_KEY or event.get_modifiers_mask() != 0:
		return
	if not _problem.is_empty():
		_notify("Not ready · " + _problem, _output, true)
	elif not _busy:
		_capture()


func _create_notice() -> void:
	var vp := get_viewport().get_viewport_rid()
	_layer = RenderingServer.canvas_create()
	RenderingServer.viewport_attach_canvas(vp, _layer)
	RenderingServer.viewport_set_canvas_stacking(vp, _layer, 120, 0)
	_item = RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(_item, _layer)
	var icon := Image.new()
	if icon.load_svg_from_string(ICON, 0.25) == OK:
		_icon = ImageTexture.create_from_image(icon)


func _notify(message: String, detail: String, failed := false) -> void:
	print("[SONAR] ", message, "  ", detail)
	var font := ThemeDB.fallback_font
	var width := maxf(290, 154 + font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x)
	var size := Vector2(get_viewport().get_visible_rect().size)
	var factor := clampf((size.x - 16) / width, 0.1, 1.0)
	var pos := (size - Vector2(width, 52) * factor - Vector2(24, 24)).max(Vector2(8, 8))
	var accent := Color("ffac8e") if failed else Color("87decb")
	RenderingServer.canvas_item_clear(_item)
	RenderingServer.canvas_item_set_transform(_item, Transform2D(0, Vector2.ONE * factor, 0, pos.round()))
	var box := StyleBoxFlat.new()
	box.bg_color = Color("10222c")
	box.set_corner_radius_all(8)
	box.set_border_width_all(1)
	box.border_color = Color("51717b")
	box.draw(_item, Rect2(0, 0, width, 52))
	if _icon:
		RenderingServer.canvas_item_add_texture_rect(_item, Rect2(10, 10, 32, 32), _icon.get_rid())
	font.draw_string(_item, Vector2(52, 32), "SONAR", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, accent)
	RenderingServer.canvas_item_add_rect(_item, Rect2(122, 15, 1, 22), Color("496571"))
	font.draw_string(_item, Vector2(136, 32), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("f2f7fa"))
	RenderingServer.canvas_item_set_visible(_item, true)
	_notice_id += 1
	var id := _notice_id
	await get_tree().create_timer(6.0 if failed else 2.5, true, false, true).timeout
	if id == _notice_id and _item.is_valid():
		RenderingServer.canvas_item_set_visible(_item, false)


func _exit_tree() -> void:
	if _item.is_valid():
		RenderingServer.free_rid(_item)
		RenderingServer.free_rid(_layer)
		_item = RID()
		_icon = null


func _prepare_output() -> String:
	var config: String = get_script().resource_path.get_base_dir().path_join("local/output.txt")
	var local := DirAccess.open(config.get_base_dir())
	if not local or not local.file_exists(".gdignore") or not local.file_exists(".gitignore"):
		return "Check local/ files"
	if DirAccess.dir_exists_absolute(config):
		return "Invalid output.txt"
	local.include_hidden = true
	if "output.txt" in local.get_files() or local.file_exists("output.txt"):
		var f := FileAccess.open(config, FileAccess.READ)
		if f == null or f.get_length() > 32768:
			return "Cannot read output.txt"
		_output = f.get_as_text().strip_edges()
		if f.get_error() not in [OK, ERR_FILE_EOF]:
			return "Cannot read output.txt"
		f.close()
	var use_default := _output.is_empty()
	if use_default:
		var pictures := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
		if pictures.is_empty():
			return "No Pictures folder"
		var project := str(ProjectSettings.get_setting("application/config/name", "")).validate_filename().strip_edges()
		if project in ["", ".", ".."]:
			project = "Game"
		_output = pictures.path_join("Renderer Sonar").path_join(project)
	_output = _output.replace("\\", "/")
	if not _output.is_absolute_path() or "://" in _output or "\n" in _output or "\r" in _output:
		return "Invalid output path"
	if OS.has_feature("windows") and _output.substr(1, 2) != ":/" and not _output.begins_with("//"):
		return "Invalid output path"
	_output = _output.simplify_path()
	var project_root := ProjectSettings.globalize_path("res://").simplify_path().trim_suffix("/")
	if (_output + "/").to_lower().begins_with(project_root.to_lower() + "/"):
		return "Output inside project"
	if use_default and DirAccess.make_dir_recursive_absolute(_output) != OK:
		return "Cannot create folder"
	if not DirAccess.dir_exists_absolute(_output):
		return "Folder missing"
	# A newly created directory isolates the probe from existing files.
	var test := _output.path_join(".sonar-check-%s-%s" % [OS.get_process_id(), Time.get_ticks_usec()])
	if DirAccess.make_dir_absolute(test) != OK:
		return "Cannot create folder"
	var path := test.path_join("test")
	var ok := _write(path, "test".to_utf8_buffer())
	if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
		return "Check cleanup failed"
	if DirAccess.remove_absolute(test) != OK:
		return "Check cleanup failed"
	return "" if ok else "Cannot write files"


func _write(path: String, data: PackedByteArray) -> bool:
	if data.is_empty() or FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var ok := file.store_buffer(data)
	file.flush()
	ok = ok and file.get_error() == OK
	file.close()
	return ok and FileAccess.get_file_as_bytes(path) == data


func _values(obj: Object, fields: Array) -> Dictionary:
	var values := {}
	var missing := []
	for key in fields:
		var v: Variant = obj.get(key)
		if (v is Vector3 or v is Vector2) and not v.is_finite():
			missing.append(key)
			continue
		if v is Color and not Vector4(v.r, v.g, v.b, v.a).is_finite():
			missing.append(key)
			continue
		match typeof(v):
			TYPE_BOOL, TYPE_INT:
				values[key] = v
			TYPE_FLOAT:
				if is_finite(v):
					values[key] = v
				else:
					missing.append(key)
			TYPE_COLOR:
				values[key] = [v.r, v.g, v.b, v.a]
			TYPE_VECTOR3:
				values[key] = [v.x, v.y, v.z]
			TYPE_VECTOR2:
				values[key] = [v.x, v.y]
			_:
				missing.append(key)
	if not missing.is_empty():
		values.unavailable = {"reason": "Missing, unexpected type or non-finite", "fields": missing}
	return values


func _environment(env: Environment) -> Variant:
	if not env:
		return null
	var data := _values(env, ENVIRONMENT_FIELDS)
	data.sky_assigned = env.sky != null
	return data


func _attributes(attr: CameraAttributes) -> Variant:
	if not attr:
		return null
	var data := {"type": attr.get_class()}
	if attr is CameraAttributesPractical:
		data.merge(_values(attr, PRACTICAL_FIELDS))
	elif attr is CameraAttributesPhysical:
		data.merge(_values(attr, PHYSICAL_FIELDS))
	else:
		data.unavailable = "Unreviewed attribute type"
	return data


func _lights(world: World3D, physical: bool) -> Dictionary:
	var result := {"same_world": [], "other_world_count": 0, "unknown_world_count": 0}
	for node in get_tree().root.find_children("*", "Light3D", true, false):
		var light := node as Light3D
		var owner_world := light.get_world_3d()
		if not owner_world or not world:
			result.unknown_world_count += 1
			continue
		if owner_world != world:
			result.other_world_count += 1
			continue
		var data := _values(light, LIGHT_FIELDS)
		data.path = str(light.get_path())
		data.viewport = str(light.get_viewport().get_path())
		data.type = light.get_class()
		data.visible_in_tree = light.is_visible_in_tree()
		if light is DirectionalLight3D:
			data.merge(_values(light, ["directional_shadow_mode", "directional_shadow_max_distance", "sky_mode"]))
		elif light is OmniLight3D:
			data.merge(_values(light, ["omni_range", "omni_attenuation", "omni_shadow_mode"]))
		elif light is SpotLight3D:
			data.merge(_values(light, ["spot_range", "spot_attenuation", "spot_angle", "spot_angle_attenuation"]))
		if physical:
			data.merge(_values(light, ["light_temperature", "light_intensity_lux" if light is DirectionalLight3D else "light_intensity_lumens"]))
		result.same_world.append(data)
	return result


func _context() -> Array:
	# IDs are compared only in memory, never across snapshots.
	var vp := get_viewport()
	var cam := vp.get_camera_3d()
	var world := vp.find_world_3d()
	var ids := [Engine.get_process_frames(), vp.get_visible_rect().size]
	for ref in [get_tree().current_scene, cam, world, world.environment, world.fallback_environment,
			world.camera_attributes, cam.environment if cam else null, cam.attributes if cam else null]:
		ids.append(ref.get_instance_id() if ref else 0)
	return ids


func _observe() -> Dictionary:
	var vp := get_viewport()
	var world := vp.find_world_3d()
	var cam := vp.get_camera_3d()
	var scene := get_tree().current_scene
	var camera: Variant = null
	if cam:
		camera = _values(cam, ["global_position", "global_rotation", "projection", "fov", "size",
			"frustum_offset", "near", "far", "keep_aspect", "h_offset", "v_offset", "cull_mask"])
		camera.path = str(cam.get_path())
		camera.environment = _environment(cam.environment)
		camera.attributes = _attributes(cam.attributes)
	var project := {}
	for key in PROJECT_FIELDS:
		project[key] = ProjectSettings.get_setting_with_override(key)
	var window_size := DisplayServer.window_get_size()
	var rect := vp.get_visible_rect()
	return {
		"sonar": VERSION, "godot": Engine.get_version_info().string, "os": OS.get_name(),
		"renderer": RenderingServer.get_current_rendering_method(),
		"driver": RenderingServer.get_current_rendering_driver_name(),
		"gpu": RenderingServer.get_video_adapter_name(), "api": RenderingServer.get_video_adapter_api_version(),
		"project": ProjectSettings.get_setting("application/config/name", ""),
		"scene": scene.scene_file_path if scene else null,
		"project_settings_with_overrides": project,
		"window_px": [window_size.x, window_size.y], "visible_rect_size": [rect.size.x, rect.size.y],
		"viewport": _values(vp, VIEWPORT_FIELDS),
		"world_environment": _environment(world.environment),
		"fallback_environment": _environment(world.fallback_environment),
		"world_attributes": _attributes(world.camera_attributes), "camera": camera,
		"lights": _lights(world, project["rendering/lights_and_shadows/use_physical_light_units"] == true),
		"units": "Godot 4.8 native enums and units. Rotation XYZ radians, FOV and spot angles degrees, RGBA floats.",
		"scope": LIMITS,
	}


func _capture() -> void:
	_busy = true
	var request := _context()
	# Ensure a draw even when the project uses low processor mode.
	RenderingServer.canvas_item_set_visible(_item, false)
	await RenderingServer.frame_pre_draw
	RenderingServer.canvas_item_set_visible(_item, false)
	var before := _context()
	var data := _observe()
	data.utc = Time.get_datetime_string_from_system(true) + "Z"
	data.utc_offset_minutes = Time.get_time_zone_from_system().bias
	await RenderingServer.frame_post_draw
	var after := _context()
	var image := get_viewport().get_texture().get_image()
	var note := "Settings before draw and image after draw. Exact correspondence unverified."
	var reasons := []
	var labels := ["process frame", "viewport size", "scene", "camera", "world",
		"world environment", "fallback environment", "world attributes", "camera environment", "camera attributes"]
	if not before[2]:
		reasons.append("no current scene")
	for i in labels.size():
		if i != 0 and request[i] != before[i]:
			reasons.append(labels[i] + " changed before sampling")
		if before[i] != after[i]:
			reasons.append(labels[i] + " changed across draw")
	if not reasons.is_empty():
		note = "Indeterminate: " + ", ".join(reasons)
	data.timing = {"request_frame": request[0], "pre_draw_frame": before[0], "post_draw_frame": after[0], "note": note}
	if image and not image.is_empty():
		data.png_px = [image.get_width(), image.get_height()]
	else:
		data.png_px = null
	_save(data, image)
	_busy = false


func _save(data: Dictionary, image: Image) -> void:
	var name := "%s_%s" % [data.utc.replace(":", "-"), data.renderer.validate_filename()]
	var folder := ""
	for i in 1000:
		var path := _output.path_join("%s_%03d" % [name, i])
		if DirAccess.dir_exists_absolute(path):
			continue
		var err := DirAccess.make_dir_absolute(path)
		if err == OK:
			folder = path
			break
		if err != ERR_ALREADY_EXISTS:
			break
	if folder.is_empty():
		_notify("Save failed", "Cannot create a new directory in " + _output, true)
		return
	var png_ok := false
	if image and not image.is_empty():
		png_ok = _write(folder.path_join("screenshot.png"), image.save_png_to_buffer())
	var json_ok := _write(folder.path_join("settings.json"), JSON.stringify(data, "  ", false, true).to_utf8_buffer())
	var md_ok := _write(folder.path_join("summary.md"), _summary(data, png_ok, json_ok).to_utf8_buffer())
	if png_ok and json_ok and md_ok:
		_notify("Snapshot saved", folder)
	else:
		var status := "Partial save" if png_ok or json_ok or md_ok else "Save failed"
		_notify(status, "%s  PNG=%s JSON=%s Markdown=%s" % [folder, png_ok, json_ok, md_ok], true)


func _summary(d: Dictionary, png_ok: bool, json_ok: bool) -> String:
	var lines := PackedStringArray(["# Renderer Sonar", "", d.utc, "",
		"[Screenshot](screenshot.png)" if png_ok else "**PNG unavailable**",
		"", "[All observations](settings.json)" if json_ok else "**JSON unavailable**",
		"", d.timing.note, "", "~~~text"])
	var c: Variant = d.camera
	lines.append("Scene   %s" % _one_line(d.scene if d.scene else "No scene file"))
	lines.append("Godot   %s / %s" % [d.godot, d.os])
	lines.append("Render  %s / %s" % [d.renderer, d.driver])
	lines.append("GPU     %s" % d.gpu)
	lines.append("PNG px  %s" % str(d.png_px))
	lines.append("Camera  %s" % (_one_line(c.path) if c else "No current 3D camera"))
	lines.append("~~~\n\n## Configured values\n")
	lines.append("**Renderer support and actual use are unverified.** Even an unsupported setting can show 4x or true.\n")
	var v: Dictionary = d.viewport
	lines.append("- MSAA 2D / 3D: %s / %s" % [_msaa(v.get("msaa_2d")), _msaa(v.get("msaa_3d"))])
	lines.append("- TAA: %s · 3D scale: %s · HDR 2D: %s" % [v.get("use_taa", "?"), v.get("scaling_3d_scale", "?"), v.get("use_hdr_2d", "?")])
	for pair in [["World", d.world_environment], ["Fallback", d.fallback_environment], ["Camera", c.environment if c else null]]:
		var env: Variant = pair[1]
		if env:
			lines.append("- %s: Glow %s · SSAO %s · Fog %s · Volumetric fog %s" % [pair[0], env.get("glow_enabled", "?"), env.get("ssao_enabled", "?"), env.get("fog_enabled", "?"), env.get("volumetric_fog_enabled", "?")])
		else:
			lines.append("- %s environment: no reference" % pair[0])
	lines.append("\n## Light3D in the root world\n")
	lines.append("These counts do not show which lights or shadows affected the image.\n")
	lines.append("| Type | Observed | Visible in tree | Shadows enabled |")
	lines.append("| --- | ---: | ---: | ---: |")
	for kind in ["DirectionalLight3D", "OmniLight3D", "SpotLight3D"]:
		var total := 0
		var shown := 0
		var shadows := 0
		var unknown := false
		for light in d.lights.same_world:
			if light.type == kind:
				total += 1
				shown += int(light.visible_in_tree)
				if not light.has("shadow_enabled"):
					unknown = true
				elif light.shadow_enabled:
					shadows += 1
		lines.append("| %s | %d | %d | %s |" % [kind, total, shown, "?" if unknown else str(shadows)])
	lines.append("\nOther worlds: %d · Unknown world: %d\n" % [d.lights.other_world_count, d.lights.unknown_world_count])
	for limit in LIMITS:
		lines.append("- " + limit)
	return "\n".join(lines) + "\n"


func _one_line(text: String) -> String:
	return text.replace("\n", " ").replace("\r", " ").replace("~~~", "...")


func _msaa(value: Variant) -> String:
	return {Viewport.MSAA_DISABLED: "Off", Viewport.MSAA_2X: "2x",
		Viewport.MSAA_4X: "4x", Viewport.MSAA_8X: "8x"}.get(value, "?")
