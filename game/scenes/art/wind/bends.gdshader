// la-tierra-viva: something tall that stands by itself and gives to the wind (the casuarinas, a mango, a scarecrow).
// Its rows shift by whole pixels, the top the most, the foot not at all, and a sway climbs from the foot to the
// top, so the tip comes last. It turns see-through round whoever stands behind it, as see_through.gdshader does: a
// sprite has one material, so it needs both in one. WindBend hands it the wind; SeeThrough the points and the foot.
shader_type canvas_item;

#include "res://scenes/art/see_through.gdshaderinc"

uniform float foot = 0.0;
// How far the top leans, how far it swings either side of that, in pixels, and where the swing is (radians).
uniform float lean = 0.0;
uniform float swing = 0.0;
uniform float turn = 0.0;
// A picture of up to three trees: where the second and the third begin, in its pixels (0: one tree).
uniform vec2 trees = vec2(0.0);

// How far behind its foot the top is, and one tree behind the one beside it, in radians.
const float CLIMB = 1.1;
const float NEXT = 1.9;

varying vec2 world;
varying vec4 tint;

// Room at either side for what bends past the picture's own edge, in pixels.
const float ROOM = 16.0;

void vertex() {
	float side = UV.x < 0.5 ? -ROOM : ROOM;
	VERTEX.x += side;
	UV.x += side * TEXTURE_PIXEL_SIZE.x;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tint = COLOR;
}

// Which column of the picture is at this pixel once the tree numbered `number`, which fills the columns from `begins`
// to `ends`, bends; -1 for none of its own. (A function cannot be handed TEXTURE: the Compatibility renderer objects.)
float column(vec2 at, float high, vec2 fills, float number) {
	float shift = floor(high * high * (lean + swing * sin(turn - high * CLIMB - number * NEXT)) + 0.5);
	float from = at.x - shift;
	return from >= fills.x && from < fills.y ? from : -1.0;
}

void fragment() {
	vec2 at = floor(UV / TEXTURE_PIXEL_SIZE);
	float high = 1.0 - at.y * TEXTURE_PIXEL_SIZE.y;
	float wide = 1.0 / TEXTURE_PIXEL_SIZE.x;
	vec4 edges = vec4(0.0, trees.x > 0.0 ? trees.x : wide, trees.y > 0.0 ? trees.y : wide, wide);
	vec4 drawn = vec4(0.0);
	for (int i = 0; i < 3; i++) {
		float from = column(at, high, i == 0 ? edges.xy : (i == 1 ? edges.yz : edges.zw), float(i));
		vec4 found = texture(TEXTURE, (vec2(max(from, 0.0), at.y) + 0.5) * TEXTURE_PIXEL_SIZE);
		drawn = from >= 0.0 && found.a > 0.0 ? found : drawn;
	}
	COLOR = art_opened(drawn * tint, world, foot);
}
