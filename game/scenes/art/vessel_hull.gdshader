// A hull that rides the sea (la-balsa-se-mece; art-pass "The vessel rides the sea"). It is
// waterline.gdshader with a roll: each column of the picture is moved down or up a whole number of pixels by
// its distance from the middle, while the water line stays where the sea is, so the low side dips and the high
// side shows its planks. The picture itself is never turned, scaled or repainted. VesselHull sets it.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"

// Rows of room over and under the frame for the columns that move out of it.
const float ROOM_PX = 4.0;

// Node-local px of the water line.
uniform float water_line_y = 0.0;
uniform vec4 foam_color : source_color = vec4(1.0);
// The frame's rect in the texture, in UV: left, top, right, bottom.
uniform vec4 frame_uv = vec4(0.0, 0.0, 1.0, 1.0);
// The share of the frame's width that is hull: its ends go down the whole roll, and no more past them.
uniform float hull_share = 1.0;
// Px the east end is down and the west end up.
uniform float roll = 0.0;

void vertex() {
	art_modulate = COLOR;
	float way = UV.y < (frame_uv.y + frame_uv.w) * 0.5 ? -1.0 : 1.0;
	VERTEX.y += way * ROOM_PX;
	UV.y += way * ROOM_PX * TEXTURE_PIXEL_SIZE.y;
	art_local_y = VERTEX.y;
}

void fragment() {
	float share = clamp(((UV.x - frame_uv.x) / (frame_uv.z - frame_uv.x) * 2.0 - 1.0) / hull_share, -1.0, 1.0);
	float down = roll * share;
	float row = UV.y - sign(down) * floor(abs(down) + 0.5) * TEXTURE_PIXEL_SIZE.y;
	vec4 texel = texture(TEXTURE, vec2(UV.x, row));
	texel.a *= row > frame_uv.y && row < frame_uv.w ? 1.0 : 0.0;
	bool ripple = texel.a > 0.0 && art_on_ripple(art_local_y, water_line_y);
	texel.rgb = ripple ? foam_color.rgb : texel.rgb;
	texel.a *= art_water_alpha(art_local_y, water_line_y);
	COLOR = texel * art_modulate;
}
