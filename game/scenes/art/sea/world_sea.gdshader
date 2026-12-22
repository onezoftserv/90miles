// The island's sea (art-pass "Scrolling sea"; design.md D12, T4, K38, K39, K46; art-coast-pass D6;
// la-isla-de-nuevo): clear water that darkens with its depth. Five bands, each its own row of the ramps:
// the lagoon at the shore, the shallows, the drop where the bottom falls away, the deep, and the brackish
// water of the mangrove. Which side of the deep edge a point is on comes from the depth mask alone (one
// texel per cell, red the shallowness, green the brackishness, softened on the CPU by
// SeaMask.soft_channels, sampled at a point moved by a static noise warp so long straight runs bend, and
// cut at a slowly wobbling level): that edge is where a swimmer starts to drown, so nothing else moves it.
// The lagoon and the drop are looks only, by the distance to the land and to the shallows (`shore_mask`,
// SeaMask.shore_channels). The water texture is a sparse pattern of small crests in the deep ramp's four
// colours, laid twice with two drifts, the second at an offset that is not a multiple of its size: a crest
// of either shows, a trough only where both have one. Broad patches lie calm, with the first alone, and
// drift with the water, so the open sea is never one even pattern. Every pixel is one of the ramps' colours. The water
// drifts on `sea_time`, a clock SeaPaceDriver runs at the weather's pace (art-mood-pass D4); the cuts sway
// on the shader clock. Both move under solo pause.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"

// The deep water texture (ArtTuning.sea_water) and the depth ramps (ArtTuning.sea_ramps).
uniform sampler2D water : filter_nearest, repeat_enable;
uniform sampler2D ramps : filter_nearest;
// One texel per cell: r 1 on shallows and brackish water, g 1 on brackish water.
uniform sampler2D depth_mask : filter_linear;
// One texel per cell: r how far the land is, g how far into the deep the cell lies, both in cells over
// `shore_reach`. White, far from everything, when a sea has none.
uniform sampler2D shore_mask : filter_linear, hint_default_white;
uniform float shore_reach = 8.0;
// Rows of the ramps: deep is the key, the texture's own colours.
uniform int deep_row = 0;
uniform int shallows_row = 1;
uniform int brackish_row = 2;
uniform int drop_row = 3;
uniform int lagoon_row = 4;
// How far the lagoon reaches from the land and the drop from the shallows, in cells.
uniform float lagoon_cells = 1.7;
uniform float drop_cells = 2.3;
// The grid's columns and rows, and a cell's size in px.
uniform vec2 grid_cells = vec2(1.0);
uniform float cell_px = 16.0;
// Drift in px per second of each sample, and the second one's offset (not a multiple of the texture).
uniform vec2 drift = vec2(5.0, 0.0);
uniform vec2 second_drift = vec2(-2.0, 3.0);
uniform vec2 second_offset = vec2(29.0, 37.0);
// How far the water went by in whole wraps of the node's own scroll (CrossingSea), so the calm patches,
// which do not repeat as the texture does, pass on without a jump.
uniform vec2 laps = vec2(0.0);
// How much of the sea is calm: the higher, the more, from -1 to 1.
uniform float calm_cut = 0.0;
// The water's clock in seconds: SeaPace.sea_time, so a squall speeds the drift without a jump.
uniform float sea_time = 0.0;
// How far the cut moves from 0.5 (in mask units), and how fast it sways: about 2 px each way on a
// softened straight edge, so with the warp the line stays within half a cell of where it rests.
uniform float wobble = 0.05;
uniform float wobble_speed = 0.35;
// The static warp of the point where the mask is sampled: value noise on a lattice of
// warp_period_px, up to warp_px on each axis (SeaMask.WARP_PX, SeaMask.WARP_PERIOD_PX).
uniform float warp_px = 4.0;
uniform float warp_period_px = 48.0;

varying vec2 sea_px;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	sea_px = VERTEX;
}

// The shade (0 dark to 3 light) of the water texel at `px`.
int sea_shade(vec2 px) {
	ivec2 size = textureSize(water, 0);
	ivec2 at = ivec2(mod(floor(px), vec2(size)));
	vec3 rgb = texelFetch(water, at, 0).rgb;
	for (int shade = 0; shade < ART_SHADES; shade++) {
		if (art_same_rgb(rgb, texelFetch(ramps, ivec2(shade, deep_row), 0).rgb)) {
			return shade;
		}
	}
	return 0;
}

// The static warp at `px` (SeaMask.warp_offset): it never moves with time.
vec2 sea_warp(vec2 px) {
	vec2 at = px / warp_period_px;
	return vec2(art_noise(at, 0u), art_noise(at, 1u)) * warp_px;
}

void fragment() {
	vec2 px = floor(sea_px) + 0.5;
	int first = sea_shade(px - drift * sea_time);
	int second = sea_shade(px + second_offset - second_drift * sea_time);
	vec2 patch_at = px + laps - drift * 0.6 * sea_time;
	float ruffled = art_noise(patch_at / vec2(150.0, 64.0), 5u) + art_noise(patch_at / vec2(46.0, 22.0), 6u) * 0.4;
	int shade = first;
	if (ruffled > calm_cut) {
		shade = max(first, second) > 1 ? max(first, second) : min(first, second);
	}
	vec2 at = (px + sea_warp(px)) / (grid_cells * cell_px);
	vec2 mask = texture(depth_mask, at).rg;
	// Two low sines of the position: a smooth, slowly moving cut, never per-pixel noise.
	float sway = sin(px.x * 0.071 + px.y * 0.023 + TIME * wobble_speed)
			+ sin(px.y * 0.083 - px.x * 0.031 - TIME * wobble_speed * 0.7);
	float cut = 0.5 + wobble * 0.5 * sway;
	vec2 away = texture(shore_mask, at).rg * shore_reach;
	// The looks' own edges bend more than the deep edge does, so the bands never run parallel.
	float bend = art_noise(px / 30.0, 2u) * 0.45 + sway * 0.06;
	int row = away.g + bend < drop_cells ? drop_row : deep_row;
	if (mask.r > cut) {
		row = mask.g > cut ? brackish_row : (away.r + bend < lagoon_cells && mask.g < 0.1 ? lagoon_row : shallows_row);
	}
	COLOR = vec4(texelFetch(ramps, ivec2(shade, row), 0).rgb, 1.0) * art_modulate;
}
