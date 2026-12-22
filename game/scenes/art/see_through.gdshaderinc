// A tall picture turns see-through round what stands behind it (monte-adentro, a-la-medida). `seen`
// holds each point's feet in the world and its radius (0 for none; below 0, los-trastos-del-monte, for a
// thing on the ground, whose middle is lower).

const int POINTS = 16;
// Things this many pixels behind a piece's foot are behind it.
const float BEHIND = 7.0;
// The middle of a figure above its feet, and what is left of the picture over it.
const float WAIST = 11.0;
const float LYING = 6.0;
const float LEFT_OVER = 0.3;

uniform vec3 seen[POINTS];

// What is left of a pixel at `world` of a piece whose foot is at `foot` in the world.
float art_left_over(vec2 world, float foot) {
	float left = 1.0;
	for (int i = 0; i < POINTS; i++) {
		if (seen[i].z != 0.0 && foot > seen[i].y + BEHIND) {
			float away = distance(world, seen[i].xy - vec2(0.0, seen[i].z < 0.0 ? LYING : WAIST));
			float reach = abs(seen[i].z);
			left = min(left, mix(LEFT_OVER, 1.0, smoothstep(reach * 0.7, reach, away)));
		}
	}
	return left;
}
