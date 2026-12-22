// A water creature drawn at the water line (art-pass "Swimmers at the water line"; design.md D16,
// D19): the rows above water_line_y at full alpha, the next rows fading, the rest cut (or, with
// `under_water`, showing through the water), with a 1 px
// ripple on the line. The cut uses the node-local y passed from vertex(), never UV.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"

// Node-local px of the water line.
uniform float water_line_y = 0.0;
uniform vec4 foam_color : source_color = vec4(1.0);
// los-bichos-de-nuevo: how much of the body shows through the water below the line (0 = cut, as people
// are), and the water's colour laid over that part.
uniform float under_water : hint_range(0.0, 1.0) = 0.0;
uniform vec4 water_color : source_color = vec4(0.149, 0.439, 0.659, 1.0);
uniform float water_tint : hint_range(0.0, 1.0) = 0.4;
// Its foam on the line is broken: gaps of 2 px every 8, drifting along it a pixel at a time.
const float FOAM_EVERY = 8.0;
const float FOAM_DASH = 6.0;
const float FOAM_PX_PER_S = 5.0;

varying float art_local_x;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	art_local_x = VERTEX.x;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	bool dash = under_water <= 0.0 || mod(floor(art_local_x) + floor(TIME * FOAM_PX_PER_S), FOAM_EVERY) < FOAM_DASH;
	bool ripple = texel.a > 0.0 && dash && art_on_ripple(art_local_y, water_line_y);
	texel.rgb = ripple ? foam_color.rgb : texel.rgb;
	bool sunk = under_water > 0.0 && !ripple && art_local_y >= water_line_y;
	texel.rgb = sunk ? mix(texel.rgb, water_color.rgb, water_tint) : texel.rgb;
	texel.a *= max(art_water_alpha(art_local_y, water_line_y), art_local_y >= water_line_y ? under_water : 0.0);
	COLOR = texel * art_modulate;
}
