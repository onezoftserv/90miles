// los-bichos-vivos (art-pass "Animals move like animals"): an animal on the ground, its rows under `cut_y`
// (node-local px) left out, so a crouch bends its legs instead of squeezing its picture, and its
// pixels thinned in a chequer in whole steps as a dead one goes: 0 all of it, 1 three quarters, 2 half, 3 a quarter.
shader_type canvas_item;

uniform float cut_y = 1000.0;
uniform int thinned = 0;

varying float local_y;
varying vec4 tint;

void vertex() {
	local_y = VERTEX.y;
	tint = COLOR;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	if (local_y >= cut_y) {
		texel.a = 0.0;
	}
	if (thinned > 0) {
		ivec2 at = ivec2(floor(UV / TEXTURE_PIXEL_SIZE));
		int cell = (at.x & 1) + 2 * (at.y & 1);
		// The order the pixels of a 2x2 block go in: a corner, its opposite, then a third.
		int order = cell == 0 ? 1 : (cell == 3 ? 2 : (cell == 1 ? 3 : 4));
		if (order <= thinned) {
			texel.a = 0.0;
		}
	}
	COLOR = texel * tint;
}
