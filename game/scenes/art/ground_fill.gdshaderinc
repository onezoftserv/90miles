// The ground's own pictures, laid by the place on the island and not by the tile (la-isla-de-nuevo): the
// fills of ground.gdshader, for every shader that draws a tile of the land (la-tierra-viva: the brush in the
// wind, the land the tide runs over). It needs art_common.gdshaderinc.

// The key colours, one texel each, and under the same column the ground's two looks (tools/art/ground.py).
uniform sampler2D fill_keys : filter_nearest;
uniform sampler2D fills : filter_nearest;
uniform int fill_px = 64;
// How broad the patches of the second look are, in px, and how much of the ground they take.
uniform float patch_px = 88.0;
uniform float patch_cut = 0.14;
// The beach (the first fill) shows less of its damp look than the other grounds do of theirs.
uniform float beach_cut = 0.34;

const int GROUND_BEACH = 0;

// Which fill `rgb` is the key of, -1 for none.
int ground_key(vec3 rgb) {
	int count = textureSize(fill_keys, 0).x;
	for (int fill = 0; fill < count; fill++) {
		if (art_same_rgb(rgb, texelFetch(fill_keys, ivec2(fill, 0), 0).rgb)) {
			return fill;
		}
	}
	return -1;
}

// Ground `fill` at `px` of the island (whole pixels), its second look where the broad noise is over `cut`.
vec3 ground_fill(int fill, vec2 px, float cut) {
	float broad = art_noise(px / patch_px, uint(fill) * 2u + 11u);
	float fine = art_noise(px / (patch_px * 0.3), uint(fill) * 2u + 12u);
	int second = broad + fine * 0.35 > cut ? 1 : 0;
	ivec2 at = ivec2(mod(px, vec2(float(fill_px))));
	return texelFetch(fills, at + ivec2(fill, second) * fill_px, 0).rgb;
}

float ground_cut(int fill) {
	return fill == GROUND_BEACH ? beach_cut : patch_cut;
}
