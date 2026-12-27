// What the ground is made of (la-isla-de-nuevo). The tile sheets draw the shapes of the land: its
// edges, and one plain colour inside them, the key of that ground. This shader lays the ground's own
// picture where its key stands: a 64 px piece of `fills` that repeats without a seam, placed by the
// point of the island and not by the tile, so no tile shows, and in broad patches the second look of
// the same ground (the row under it). Every other pixel of a tile is drawn as it is. Every pixel stays
// a palette colour. On the Sand, Dune, Plain and Brush layers and on the bush in front of a player.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"
#include "res://scenes/art/ground_fill.gdshaderinc"

// The layers' canvas position: a tile layer draws its tiles in quadrants, each with its own origin.
uniform vec2 origin = vec2(0.0);
varying vec2 ground_px;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	ground_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - origin;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	if (texel.a > 0.5) {
		int fill = ground_key(texel.rgb);
		if (fill >= 0) {
			texel.rgb = ground_fill(fill, floor(ground_px), ground_cut(fill));
		}
	}
	COLOR = texel * art_modulate;
}
