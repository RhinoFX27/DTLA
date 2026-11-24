shader_type canvas_item;

uniform float edge_spread : hint_range(1.0, 6.0) = 2.5;
uniform float dither_intensity : hint_range(0.0, 1.0) = 0.55;

// Opacity to mix with underlying pixels
uniform float dither_opacity : hint_range(0.0, 1.0) = 0.35;

// Min and max dot size in the wave
uniform float min_pixel_scale : hint_range(1.0, 4.0) = 1.0;
uniform float max_pixel_scale : hint_range(2.0, 8.0) = 4.0;

// Wave controls
uniform float wave_speed : hint_range(0.0, 5.0) = 1.5;
uniform float wave_frequency : hint_range(1.0, 15.0) = 5.0;
// Direction of the wave travel (default is diagonal across the screen)
uniform vec2 wave_direction = vec2(1.0, 0.6);

float get_bayer_4x4(vec2 pixel_pos) {
	int x = int(mod(pixel_pos.x, 4.0));
	int y = int(mod(pixel_pos.y, 4.0));
	int index = y * 4 + x;
	
	float[16] matrix = float[](
		 0.0,  8.0,  2.0, 10.0,
		12.0,  4.0, 14.0,  6.0,
		 3.0, 11.0,  1.0,  9.0,
		15.0,  7.0, 13.0,  5.0
	);
	
	return matrix[index] / 16.0;
}

float get_luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

float get_shimmer_scale(vec2 screen_uv) {
	// Primary traveling wave along wave_direction
	float pos = dot(screen_uv, normalize(wave_direction));
	float main_wave = sin(pos * wave_frequency * 3.14159 - TIME * wave_speed);
	
	// Secondary subtle cross-ripple so the wave shimmers organically instead of looking like straight stripes
	float shimmer_ripple = sin((screen_uv.x - screen_uv.y) * wave_frequency * 2.1 + TIME * (wave_speed * 1.3)) * 0.35;
	
	// Normalize combined wave to 0.0 -> 1.0
	float factor = clamp((main_wave + shimmer_ripple) * 0.5 + 0.5, 0.0, 1.0);
	
	// Snap to clean integer sizes so dither dots stay crisp squares as the wave passes
	float raw_scale = mix(min_pixel_scale, max_pixel_scale, factor);
	return max(1.0, floor(raw_scale + 0.5));
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV) * COLOR;
	
	float max_c = max(tex_color.r, max(tex_color.g, tex_color.b));
	float min_c = min(tex_color.r, min(tex_color.g, tex_color.b));
	float saturation = max_c - min_c;
	
	if (saturation < 0.25 && tex_color.a > 0.01) {
		float center_luma = get_luma(tex_color.rgb);
		vec2 px = TEXTURE_PIXEL_SIZE * edge_spread;
		
		float neighbor_sum = 0.0;
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2(-px.x, 0.0)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2( px.x, 0.0)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2(0.0, -px.y)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2(0.0,  px.y)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2(-px.x, -px.y)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2( px.x, -px.y)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2(-px.x,  px.y)).rgb * COLOR.rgb);
		neighbor_sum += get_luma(texture(TEXTURE, UV + vec2( px.x,  px.y)).rgb * COLOR.rgb);
		float avg_neighbor = neighbor_sum / 8.0;
		
		float edge_contrast = abs(center_luma - avg_neighbor);
		
		float local_scale = get_shimmer_scale(SCREEN_UV);
		vec2 pixel_coord = floor(FRAGCOORD.xy / local_scale);
		float bayer = get_bayer_4x4(pixel_coord);
		
		if (edge_contrast * dither_intensity * 2.0 > bayer) {
			vec3 flipped = vec3(center_luma > 0.5 ? 0.0 : 1.0);
			tex_color.rgb = mix(tex_color.rgb, flipped, dither_opacity);
		}
	}
	
	COLOR = tex_color;
}
