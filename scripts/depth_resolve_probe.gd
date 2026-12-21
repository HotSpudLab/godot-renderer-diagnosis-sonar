extends SceneTree
## Standalone compositor depth probe. Launch one configuration per process.

class DepthProbe extends CompositorEffect:
	const COMPUTE = """
#version 450
layout(local_size_x=8, local_size_y=8) in;
layout(set=0,binding=0) uniform sampler2D scene_depth;
layout(set=0,binding=1,r32f) uniform writeonly image2D depth_copy;
void main() {
	ivec2 p = ivec2(gl_GlobalInvocationID.xy);
	if (any(greaterThanEqual(p, imageSize(depth_copy)))) return;
	imageStore(depth_copy, p, vec4(texelFetch(scene_depth, p, 0).r));
}
"""
	var rd: RenderingDevice
	var shader := RID()
	var pipeline := RID()
	var sampler := RID()
	var copy := RID()
	var callbacks := 0
	var finished := false
	var result: Dictionary
	var depth_bytes := PackedByteArray()

	func _render_callback(stage: int, data: RenderData) -> void:
		callbacks += 1
		if callbacks != 16:
			return
		var buffers := data.get_render_scene_buffers() as RenderSceneBuffersRD
		var info := {"callback_count": callbacks, "stage": stage, "depth_valid": false, "dispatched": false}
		if buffers == null:
			call_deferred("_finish", info, PackedByteArray())
			return
		var size := buffers.get_internal_size()
		info.merge({"width": size.x, "height": size.y, "actual_msaa": buffers.get_msaa_3d()})
		if not buffers.has_texture("render_buffers", "depth"):
			call_deferred("_finish", info, PackedByteArray())
			return
		var depth := buffers.get_depth_layer(0)
		rd = RenderingServer.get_rendering_device()
		if not depth.is_valid() or rd == null:
			call_deferred("_finish", info, PackedByteArray())
			return
		var df := rd.texture_get_format(depth)
		info.merge({"depth_valid": depth.is_valid(), "rd_texture_is_valid": rd.texture_is_valid(depth), "depth_format": df.format, "depth_samples": df.samples, "depth_size": [df.width, df.height]}, true)
		if not info.depth_valid or df.samples != RenderingDevice.TEXTURE_SAMPLES_1 or df.width != size.x or df.height != size.y:
			call_deferred("_finish", info, PackedByteArray())
			return
		var source := RDShaderSource.new()
		source.source_compute = COMPUTE
		var spirv := rd.shader_compile_spirv_from_source(source)
		var error := spirv.get_stage_compile_error(RenderingDevice.SHADER_STAGE_COMPUTE)
		if not error.is_empty():
			info["error"] = error
			call_deferred("_finish", info, PackedByteArray())
			return
		shader = rd.shader_create_from_spirv(spirv)
		pipeline = rd.compute_pipeline_create(shader)
		sampler = rd.sampler_create(RDSamplerState.new())
		var format := RDTextureFormat.new()
		format.width = size.x
		format.height = size.y
		format.format = RenderingDevice.DATA_FORMAT_R32_SFLOAT
		format.usage_bits = RenderingDevice.TEXTURE_USAGE_STORAGE_BIT | RenderingDevice.TEXTURE_USAGE_CAN_COPY_FROM_BIT
		copy = rd.texture_create(format, RDTextureView.new())
		if not (shader.is_valid() and pipeline.is_valid() and sampler.is_valid() and copy.is_valid()):
			info["error"] = "Resource allocation failed"
			call_deferred("_finish", info, PackedByteArray())
			return
		var input := RDUniform.new()
		input.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
		input.binding = 0
		input.add_id(sampler)
		input.add_id(depth)
		var output := RDUniform.new()
		output.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
		output.binding = 1
		output.add_id(copy)
		var bindings := UniformSetCacheRD.get_cache(shader, 0, [input, output])
		if not bindings.is_valid():
			info["error"] = "Uniform binding failed"
			call_deferred("_finish", info, PackedByteArray())
			return
		var commands := rd.compute_list_begin()
		rd.compute_list_bind_compute_pipeline(commands, pipeline)
		rd.compute_list_bind_uniform_set(commands, bindings, 0)
		rd.compute_list_dispatch(commands, ceili(size.x / 8.0), ceili(size.y / 8.0), 1)
		rd.compute_list_end()
		info["dispatched"] = true
		var status := rd.texture_get_data_async(copy, 0, func(bytes: PackedByteArray) -> void:
			call_deferred("_finish", info, bytes)
		)
		if status != OK:
			info["error"] = "Texture readback request failed: %s" % status
			call_deferred("_finish", info, PackedByteArray())

	func _finish(info: Dictionary, bytes: PackedByteArray) -> void:
		result = info
		depth_bytes = bytes
		finished = true

	func release() -> void:
		if is_instance_valid(rd):
			for resource in [copy, sampler, pipeline, shader]:
				if resource.is_valid():
					rd.free_rid(resource)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var output_dir := args[0] if not args.is_empty() else "user://depth-probe"
	if DirAccess.make_dir_recursive_absolute(output_dir) != OK:
		push_error("Cannot create output directory")
		quit(1)
		return
	# The probe uses its own framebuffer size, independent of the main scene viewport scaling.
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(640, 360)
	root.msaa_3d = Viewport.MSAA_4X if "--msaa4" in args else (Viewport.MSAA_2X if "--msaa2" in args else Viewport.MSAA_DISABLED)
	var probe := DepthProbe.new()
	probe.effect_callback_type = CompositorEffect.EFFECT_CALLBACK_TYPE_POST_OPAQUE if "--post-opaque" in args else CompositorEffect.EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	probe.access_resolved_depth = "--resolve" in args
	probe.needs_normal_roughness = "--normals" in args
	probe.access_resolved_color = false
	var scene := Node3D.new()
	var camera := Camera3D.new()
	camera.near = 0.3
	camera.far = 40.0
	camera.position = Vector3(0, 2.4, 7.5)
	scene.add_child(camera)
	for i in range(3):
		var box := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.25, 1.55, 1.25)
		box.mesh = mesh
		box.position = Vector3(float(i - 1) * 1.65, 0.78, float(i - 1) * -1.2)
		var material := StandardMaterial3D.new()
		material.albedo_color = [Color(0.8, 0.35, 0.2), Color(0.2, 0.65, 0.4), Color(0.25, 0.45, 0.85)][i]
		box.material_override = material
		scene.add_child(box)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, -35, 0)
	scene.add_child(light)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color.BLACK
	world.compositor = Compositor.new()
	world.compositor.compositor_effects = [probe]
	scene.add_child(world)
	root.add_child(scene)
	camera.look_at(Vector3(0, 0.8, 0))
	camera.make_current()
	var conditions := {"godot": Engine.get_version_info(), "renderer": RenderingServer.get_current_rendering_method(), "driver": RenderingServer.get_current_rendering_driver_name(), "gpu": RenderingServer.get_video_adapter_name(), "api": RenderingServer.get_video_adapter_api_version(), "viewport": [root.size.x, root.size.y], "msaa": root.msaa_3d, "stage": probe.effect_callback_type, "resolve": probe.access_resolved_depth, "normals": probe.needs_normal_roughness}
	for frame in range(180):
		await process_frame
		if probe.finished and frame >= 30:
			break
	await RenderingServer.frame_post_draw
	conditions["scene_png"] = root.get_texture().get_image().save_png(output_dir.path_join("scene.png"))
	var result := probe.result.duplicate()
	if not probe.finished:
		result["error"] = "No completed readback within 180 frames"
	var bytes := probe.depth_bytes
	var width := int(result.get("width", 0))
	var height := int(result.get("height", 0))
	if bytes.size() == width * height * 4 and width > 0 and height > 0:
		var pixels := PackedByteArray()
		pixels.resize(width * height * 4)
		var nonzero := 0
		var invalid := 0
		var minimum := INF
		var maximum := -INF
		var levels := {}
		for i in range(width * height):
			var value := bytes.decode_float(i * 4)
			if not is_finite(value):
				invalid += 1
				value = 0.0
			else:
				minimum = minf(minimum, value)
				maximum = maxf(maximum, value)
				if value > 0.0:
					nonzero += 1
			var grey := roundi(clampf(value * 12.0, 0.0, 1.0) * 255.0)
			levels[grey] = true
			for channel in range(3):
				pixels[i * 4 + channel] = grey
			pixels[i * 4 + 3] = 255
		result.merge({"sample_count": width * height, "nonzero": nonzero, "nonfinite": invalid, "min": minimum, "max": maximum, "grey_levels": levels.size()})
		var depth_image := Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, pixels)
		result["depth_png"] = depth_image.save_png(output_dir.path_join("depth.png"))
	else:
		result["readback_bytes"] = bytes.size()
	var report := JSON.stringify({"conditions": conditions, "result": result})
	print("SONAR_DEPTH_PROBE ", report)
	var file := FileAccess.open(output_dir.path_join("result.json"), FileAccess.WRITE)
	if file:
		file.store_string(report)
		file = null
	world.compositor = null
	await process_frame
	RenderingServer.call_on_render_thread(probe.release)
	for frame in range(4):
		await process_frame
	quit(0 if result.has("sample_count") and result.get("depth_png", FAILED) == OK and conditions.scene_png == OK and result.get("nonfinite", 1) == 0 else 1)
