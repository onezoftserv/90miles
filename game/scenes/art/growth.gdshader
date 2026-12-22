shader_type canvas_item;
// monte-adentro: a tree or a shrub turns see-through round what stands behind it. `seen` holds each
// point's feet in the world and its radius (0 for none). Every sheet of growth_tiles.tres is one row of
// pieces with no padding, so the foot of the piece a pixel belongs to is the bottom of its texture.

const int POINTS = 16;
// Things this many pixels behind a piece's foot are behind it.
const float BEHIND = 7.0;
// The middle of a figure above its feet, and what is left of the leaves over it.
const float WAIST = 11.0;
const float LEFT_OVER = 0.3;

uniform vec3 seen[POINTS];

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float foot = world.y + (1.0 - UV.y) / TEXTURE_PIXEL_SIZE.y;
	float left = 1.0;
	for (int i = 0; i < POINTS; i++) {
		if (seen[i].z > 0.0 && foot > seen[i].y + BEHIND) {
			float away = distance(world, seen[i].xy - vec2(0.0, WAIST));
			left = min(left, mix(LEFT_OVER, 1.0, smoothstep(seen[i].z * 0.7, seen[i].z, away)));
		}
	}
	COLOR.a *= left;
}
