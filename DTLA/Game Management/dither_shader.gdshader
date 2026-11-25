shader_type canvas_item;

// How far out from a black/white border the dither dots bleed (in pixels)
uniform float edge_spread : hint_range(1.0, 6.0) = 2.5;
// How dense/strong the opposite-color dots are near edges
uniform float dither_intensity : hint_range(0.0, 1.0) = 0.55;
// Size of the dither dots (1.0 = native pixel, 2.0 = chunky retro dots)
uniform float pixel_scale : hint_range(1.0, 4.0) = 2.0;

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
	
	return matrix[index] / 16.0; // Returns 0.0 to ~0.94
}

float get_luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	vec4 tex_color = texture(TEXTURE, UV) * COLOR;
	
	// Calculate saturation so we don't accidentally ruin your purple accents
	float max_c = max(tex_color.r, max(tex_color.g, tex_color.b));
	float min_c = min(tex_color.r, min(tex_color.g, tex_color.b));
	float saturation = max_c - min_c;
	
	// Only apply the B&W edge dither to low-saturation (black/white/grey) pixels
	if (saturation < 0.25 && tex_color.a > 0.01) {
		float center_luma = get_luma(tex_color.rgb);
		vec2 px = TEXTURE_PIXEL_SIZE * edge_spread;
		
		// Sample 8 surrounding neighbors to see if we are near a black/white boundary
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
		
		// How strongly this pixel contrasts with its neighbors (0.0 = flat area, 1.0 = sharp edge)
		float edge_contrast = abs(center_luma - avg_neighbor);
		
		vec2 pixel_coord = floor(FRAGCOORD.xy / pixel_scale);
		float bayer = get_bayer_4x4(pixel_coord);
		
		// If edge contrast beats the Bayer pattern threshold, flip to the complementary B&W tone
		if (edge_contrast * dither_intensity * 2.0 > bayer) {
			float flipped = center_luma > 0.5 ? 0.0 : 1.0;
			tex_color.rgb = vec3(flipped);
		}
	}
	
	COLOR = tex_color;
}