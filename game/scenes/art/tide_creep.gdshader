shader_type canvas_item;
// la-tierra-viva: the land's tile layers while the tide turns (TideCreep puts it on them and takes it off).
// The land's keys are filled as they always are (ground_fill.gdshaderinc).
// The ground the sea takes, or gives back, has a height a cell: 0 the sea beside it, 1 the land behind it.
// What is under `cut` is left out, so the sea that is drawn below shows, and a white line of foam runs along
// the edge. Cells the turn does not touch are drawn as they are. Whole pixels only.

#include "res://scenes/art/art_common.gdshaderinc"
#include "res://scenes/art/ground_fill.gdshaderinc"

uniform sampler2D heights : filter_linear, repeat_disable;
// The layer's place on the canvas: a tile layer draws its tiles in quadrants, each with its own origin.
uniform vec2 origin = vec2(0.0);
uniform float cell_px = 16.0;
// The height under water now, and how much a pixel climbs.
uniform float cut = 0.0;
uniform float per_px = 0.03125;
// How wet what came out is: 4 just now, 0 dry.
uniform int wet = 0;

const vec3 FOAM = vec3(1.0);
// Wet sand is the beach's own damp look: under any noise there is.
const float ALL_DAMP = -4.0;
// How wet it can be (TideCreep.WETS).
const float WETS = 4.0;

varying vec2 at;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - origin;
}

// The height at `px`, the edge never a straight line. TideCreep.height_at says the same to whoever lies there.
float height_at(vec2 px, vec2 extent) {
	vec2 bent = px + floor(1.5 * vec2(sin(px.y * 0.21) + sin(px.y * 0.083 + 1.7), sin(px.x * 0.19) + sin(px.x * 0.071 + 0.6)) + 0.5);
	return texture(heights, bent / extent).r;
}

// The lowest ground `reach` pixels round `px`.
float lowest(vec2 px, vec2 extent, float reach) {
	float across = min(height_at(px + vec2(reach, 0.0), extent), height_at(px - vec2(reach, 0.0), extent));
	return min(across, min(height_at(px + vec2(0.0, reach), extent), height_at(px - vec2(0.0, reach), extent)));
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	vec2 px = floor(at) + 0.5;
	ivec2 size = textureSize(heights, 0);
	ivec2 cell = clamp(ivec2(floor(px / cell_px)), ivec2(0), size - 1);
	float own = texelFetch(heights, cell, 0).r;
	int fill = texel.a > 0.5 ? ground_key(texel.rgb) : -1;
	float beach = beach_cut;
	bool foam = false;
	vec2 extent = vec2(size) * cell_px;
	float height = height_at(px, extent);
	// The ground that stays is 1 but where it meets the cells the sea takes: its own edge lies inside it.
	if (own > 0.0 && height < 0.9999) {
		if (height < cut) {
			discard;
		}
		bool broken = fract(sin(dot(floor(px / 2.0), vec2(12.99, 78.23))) * 437.58) > 0.8;
		foam = cut > 0.0 && lowest(px, extent, broken ? 1.0 : 2.0) < cut;
		bool lapped = cut > 0.0 && lowest(px, extent, 4.0) < cut;
		// It dries from the land's side: the damp ends along a line like the sea's edge, never at a cell's.
		float line = mix(8.0 * per_px, 1.0 - 7.0 * per_px, float(wet) / WETS);
		if (lapped || (wet > 0 && height < line)) {
			beach = ALL_DAMP;
		}
	}
	if (fill >= 0) {
		texel.rgb = ground_fill(fill, floor(at), fill == GROUND_BEACH ? beach : patch_cut);
	}
	if (foam && texel.a > 0.5) {
		texel.rgb = FOAM;
	}
	COLOR = texel * art_modulate;
}
