shader_type canvas_item;
// monte-adentro: a tree or a shrub turns see-through round what stands behind it. Every sheet of
// growth_tiles.tres is one row of pieces with no padding, so the foot of the piece a pixel belongs to is
// the bottom of its texture.
// la-tierra-viva: a piece leans in the wind about its foot, its top by whole pixels, so its rows shift in
// steps and no pixel is stretched; its leaves turn as a puff goes over them.

#include "res://scenes/art/see_through.gdshaderinc"
#include "res://scenes/art/wind/land_wind.gdshaderinc"

// The pieces: a tree is 64 px wide and 72 high, a shrub 48 and 56, a low plant 16 and 16.
const float TREE_HIGH = 72.0;
const float TREE_WIDE = 64.0;
const float SHRUB_HIGH = 56.0;
const float SHRUB_WIDE = 48.0;
// How far the trade wind bends each at its top, in pixels.
const float TREE_GIVE = 2.6;
const float SHRUB_GIVE = 1.8;
const float LOW_GIVE = 1.2;
// The dead mangrove, bare wood, and the low pieces that are wood, roots or stone.
const int DEAD_TREE = 3;
const float DEAD_GIVE = 0.9;
const bool LOW_STILL[12] = {true, true, false, true, true, false, false, false, false, true, true, false};

// Where the pixel stands with no wind: what is behind the piece is told by that.
varying vec2 world;
varying vec2 foot_at;
varying vec4 wind_tint;

void vertex() {
	wind_tint = COLOR;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	// A tile is one rectangle of four corners, east ones 2 and 3 (5 is 2 again in the compatibility
	// renderer's two triangles): from the corner, the piece's own foot and number.
	int corner = VERTEX_ID % 6;
	float east = corner == 2 || corner == 3 || corner == 5 ? 1.0 : 0.0;
	float high = 1.0 / TEXTURE_PIXEL_SIZE.y;
	float wide = high >= TREE_HIGH ? TREE_WIDE : (high >= SHRUB_HIGH ? SHRUB_WIDE : high);
	int piece = int(floor(UV.x / (wide * TEXTURE_PIXEL_SIZE.x) - east + 0.5));
	foot_at = world + vec2((0.5 - east) * wide, (1.0 - UV.y) * high);
	float give = high >= TREE_HIGH ? (piece == DEAD_TREE ? DEAD_GIVE : TREE_GIVE) : SHRUB_GIVE;
	if (high < SHRUB_HIGH) {
		give = piece >= 0 && piece < 12 && !LOW_STILL[piece] ? LOW_GIVE : 0.0;
	}
	VERTEX.x += (1.0 - UV.y) * wind_bend(foot_at, give);
}

void fragment() {
	vec3 leaf = texture(TEXTURE, UV).rgb;
	vec3 turned = wind_leaves(leaf, foot_at, floor(UV / TEXTURE_PIXEL_SIZE));
	vec4 drawn = COLOR;
	if (turned != leaf) {
		drawn.rgb = turned * wind_tint.rgb;
	}
	COLOR = art_opened(drawn, world, world.y + (1.0 - UV.y) / TEXTURE_PIXEL_SIZE.y);
}
