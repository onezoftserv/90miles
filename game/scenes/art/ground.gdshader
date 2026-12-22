// What the ground is made of (la-isla-de-nuevo). The tile sheets draw the shapes of the land: its
// edges, and one plain colour inside them, the key of that ground. This shader lays the ground's own
// picture where its key stands: a 64 px piece of `fills` that repeats without a seam, placed by the
// point of the island and not by the tile, so no tile shows, and in broad patches the second look of
// the same ground (the row under it). Every other pixel of a tile is drawn as it is. Every pixel stays
// a palette colour. On the Sand, Dune, Plain and Brush layers and on the bush in front of a player.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"

// The key colours, one texel each, and under the same column the ground's two looks (tools/art/ground.py).
uniform sampler2D fill_keys : filter_nearest;
uniform sampler2D fills : filter_nearest;
uniform int fill_px = 64;
// The layers' canvas position: a tile layer draws its tiles in quadrants, each with its own origin.
uniform vec2 origin = vec2(0.0);
// How broad the patches of the second look are, in px, and how much of the ground they take.
uniform float patch_px = 88.0;
uniform float patch_cut = 0.14;
// The beach (the first fill) shows less of its damp look than the other grounds do of theirs.
uniform float beach_cut = 0.34;

varying vec2 ground_px;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	ground_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - origin;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	if (texel.a > 0.5) {
		int count = textureSize(fill_keys, 0).x;
		for (int fill = 0; fill < count; fill++) {
			if (art_same_rgb(texel.rgb, texelFetch(fill_keys, ivec2(fill, 0), 0).rgb)) {
				vec2 px = floor(ground_px);
				float broad = art_noise(px / patch_px, uint(fill) * 2u + 11u);
				float fine = art_noise(px / (patch_px * 0.3), uint(fill) * 2u + 12u);
				int second = broad + fine * 0.35 > (fill == 0 ? beach_cut : patch_cut) ? 1 : 0;
				ivec2 at = ivec2(mod(px, vec2(float(fill_px))));
				texel.rgb = texelFetch(fills, at + ivec2(fill, second) * fill_px, 0).rgb;
				break;
			}
		}
	}
	COLOR = texel * art_modulate;
}
