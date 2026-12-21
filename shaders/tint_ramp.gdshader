shader_type spatial;

// Trap 4: tint and colour conversion.
// Tint and the ramp use source_color in this sample. Compare their
// appearance across renderers, and isolate tonemapping, fog and lighting
// before attributing a difference to colour conversion.

uniform sampler2D ramp : source_color, repeat_disable;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);

void fragment() {
	float shade = NORMAL.z * 0.5 + 0.5;
	vec3 ramp_color = texture(ramp, vec2(shade, 0.5)).rgb;
	ALBEDO = ramp_color * tint.rgb;
	ROUGHNESS = 1.0;
}
