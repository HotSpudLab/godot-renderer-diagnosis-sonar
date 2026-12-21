shader_type spatial;

// Trap 6: vertex colour and pow().
// With MSAA, edge samples can extrapolate vertex colour slightly below
// zero. With a non-integer exponent, pow() of a negative value is
// undefined (it can yield NaN). HDR and glow may spread an artefact;
// low-precision buffers may mask it.
// The safe version clamps with max(..., 0.0).
//
// WARNING: the "dangerous" toggle subtracts a small offset to simulate
// the below-zero extrapolation, to test the undefined-input path. The visible result is device-dependent.
// It is OFF by default. It may produce flashing; do not enable it if
// flashing light affects you.

uniform bool dangerous = false;

void fragment() {
	vec3 c = COLOR.rgb;
	vec3 v = dangerous
		? pow(c - vec3(0.02), vec3(1.35))
		: pow(max(c, vec3(0.0)), vec3(1.35));
	ALBEDO = v;
	EMISSION = v * 0.5;
	ROUGHNESS = 1.0;
}
