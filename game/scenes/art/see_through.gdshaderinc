// A tall picture opens round what stands behind it (monte-adentro, a-la-medida). `seen` holds the feet of
// each person and creature in the world and a radius (0 for none); `finds` (los-trastos-del-monte) the
// left, top, right and bottom of the hole round each thing on the ground, all four 0 for none.
// The hole is cut on the pixel grid in two hard steps, as the art is: what is left of the picture over
// whoever is there, and a closed edge of one pixel in the outline's tone, one edge round holes that meet.

const int POINTS = 16;
// Things this many pixels behind a piece's foot are behind it.
const float BEHIND = 7.0;
// The middle of a figure above its feet, and the share of its radius that opens.
const float WAIST = 11.0;
const float OPEN = 0.7;
// A find's hole has its corners off: how near both sides of one a pixel can be.
const float CORNER = 3.0;
// What is left of the picture inside, and the edge's tone (#222034).
const float LEFT_OVER = 0.3;
const vec3 EDGE = vec3(34.0, 32.0, 52.0) / 255.0;

uniform vec3 seen[POINTS];
uniform vec4 finds[POINTS];

// Whether the pixel whose middle is `at` in the world lies in a hole of a piece that stands on `foot`.
bool art_opens(vec2 at, float foot) {
	for (int i = 0; i < POINTS; i++) {
		if (seen[i].z > 0.0 && foot > seen[i].y + BEHIND && distance(at, floor(seen[i].xy) - vec2(0.0, WAIST)) < seen[i].z * OPEN) {
			return true;
		}
		vec2 side = min(at - finds[i].xy, finds[i].zw - at);
		if (min(side.x, side.y) > 0.0 && side.x + side.y >= CORNER) {
			return true;
		}
	}
	return false;
}

// `colour`, a pixel at `world` of a piece whose foot is at `foot` in the world, as it is drawn.
vec4 art_opened(vec4 colour, vec2 world, float foot) {
	vec2 at = floor(world + 0.01) + 0.5;
	if (colour.a == 0.0 || !art_opens(at, foot)) {
		return colour;
	}
	if (art_opens(at + vec2(1.0, 0.0), foot) && art_opens(at - vec2(1.0, 0.0), foot) && art_opens(at + vec2(0.0, 1.0), foot) && art_opens(at - vec2(0.0, 1.0), foot)) {
		return vec4(colour.rgb, colour.a * LEFT_OVER);
	}
	return vec4(EDGE, colour.a);
}
