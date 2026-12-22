shader_type canvas_item;
// la-tierra-viva: the island's Brush layer, and the bush front PlayerLook draws over a body in it, in the
// wind. The ground's keys are filled as every layer's are (ground_fill.gdshaderinc). A thicket is one canopy:
// the wind goes over it as a wave, each spot of leaves shifted by whole pixels as the wind there bends it,
// and its outline stands. A bush on its own (row LONE_ROW of brush.png) leans about its foot, its rows
// shifted inside its cell, since a tile cannot lean out of it.

#include "res://scenes/art/art_common.gdshaderinc"
#include "res://scenes/art/ground_fill.gdshaderinc"
#include "res://scenes/art/wind/land_wind.gdshaderinc"

const float CELL = 16.0;
const float GIVE = 1.2;
// How much ground leans as one in a thicket: a clump of leaves.
const float CLUMP = 8.0;
// The canopy among the fills, and the sheet and row of the bushes on their own.
const int CANOPY = 2;
const float LONE_SHEET_PX = 64.0;
const float LONE_ROW = 4.0;

// The layer's place on the canvas (TerrainView, PlayerLook).
uniform vec2 origin = vec2(0.0);

varying vec2 ground_px;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	ground_px = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - origin;
}

void fragment() {
	vec2 texel = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 inside = mod(texel, CELL);
	vec2 px = floor(ground_px);
	vec2 foot = origin + (floor((px - inside) / CELL + 0.5) + vec2(0.5, 1.0)) * CELL;
	bool lone = 1.0 / TEXTURE_PIXEL_SIZE.x < LONE_SHEET_PX + 0.5 && floor(texel.y / CELL) == LONE_ROW;
	if (lone) {
		float bend = wind_bend(foot, GIVE);
		float shift = floor(abs(bend) * (1.0 - inside.y / CELL) + 0.5) * sign(bend);
		texel += vec2(clamp(inside.x - shift, 0.0, CELL - 1.0) - inside.x, 0.0);
	}
	vec4 leaf = texture(TEXTURE, (texel + 0.5) * TEXTURE_PIXEL_SIZE);
	int fill = leaf.a > 0.5 ? ground_key(leaf.rgb) : -1;
	if (fill == CANOPY) {
		vec2 clump = origin + (floor(px / CLUMP) + 0.5) * CLUMP;
		px.x -= wind_bend(clump, GIVE);
		foot = clump;
	}
	if (fill >= 0) {
		leaf.rgb = ground_fill(fill, px, ground_cut(fill));
	}
	if (lone || fill == CANOPY) {
		leaf.rgb = wind_leaves(leaf.rgb, foot, lone ? texel : px);
	}
	COLOR = leaf * art_modulate;
}
