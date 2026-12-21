shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;

// Trap 3: depth reconstruction.
// NDC z range differs: Vulkan-based renderers use [0, 1],
// Compatibility (OpenGL) uses [-1, 1].
// Toggle "use_renderer_branch" off to reproduce the broken version
// that assumes the Vulkan range everywhere.

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform bool use_renderer_branch = true;
uniform vec4 water_color : source_color = vec4(0.15, 0.45, 0.65, 0.75);
uniform vec4 foam_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float foam_distance : hint_range(0.01, 3.0) = 0.6;

void fragment() {
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	if (use_renderer_branch && CURRENT_RENDERER == RENDERER_COMPATIBILITY) {
		ndc.z = depth * 2.0 - 1.0;
	}
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	view.xyz /= view.w;
	float scene_depth = -view.z;
	float surface_depth = -VERTEX.z;
	float gap = scene_depth - surface_depth;
	float foam = 1.0 - smoothstep(0.0, foam_distance, gap);
	ALBEDO = mix(water_color.rgb, foam_color.rgb, foam);
	ALPHA = mix(water_color.a, 1.0, foam);
	ROUGHNESS = 0.25;
}
