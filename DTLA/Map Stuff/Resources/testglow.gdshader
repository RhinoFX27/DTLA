shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.45, 0.0, 1.0, 1.0);
uniform float min_radius = 0.25;
uniform float max_radius = 0.45;
uniform float pulse_speed = 1.5;
uniform float edge_softness = 0.15;

void fragment() {
	// Correct the circle for different screen aspect ratios
	vec2 aspect = vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	vec2 centered_uv = (UV - vec2(0.5)) * aspect;

	float distance_from_center = length(centered_uv);

	// Pulsing radius
	float pulse = (sin(TIME * pulse_speed) + 1.0) * 0.5;
	float current_radius = mix(min_radius, max_radius, pulse);

	// Purple center fading into black
	float glow = 1.0 - smoothstep(
		current_radius - edge_softness,
		current_radius,
		distance_from_center
	);

	COLOR = vec4(glow_color.rgb * glow, 1.0);
}