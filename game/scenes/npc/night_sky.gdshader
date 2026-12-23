// lo-chiquito: the night of the sky window (SkyView), in whole pixels and master palette colours: darker the
// higher, the Milky Way where it truly lies among the stars, and the sea under the horizon. It turns round
// the pole as the stars do. Written for 90 Millas.
shader_type canvas_item;

uniform vec2 view_size = vec2(332.0, 196.0);
uniform vec2 pole = vec2(166.0, 98.0);
uniform float horizon = 150.0;
// Pixels a degree, and the sky's turn (degrees), as PolarisSky.place has them.
uniform float deg_px = 2.2;
uniform float turn = 0.0;

// Dark to light: #000000, #222034, #3f3f74, #306082.
const vec3 INKS[4] = { vec3(0.0), vec3(0.133, 0.125, 0.204), vec3(0.247, 0.247, 0.455), vec3(0.188, 0.376, 0.51) };
const vec3 HORIZON = vec3(0.188, 0.376, 0.51);
const vec3 GLINT = vec3(0.247, 0.247, 0.455);
// The north pole of the galaxy: right ascension and distance from the sky's pole, in degrees.
const float GALAXY_RA = 192.86;
const float GALAXY_FAR = 62.87;

float ordered(vec2 px) {
	vec2 cell = mod(px, 4.0);
	vec2 half_cell = floor(cell / 2.0);
	vec2 low = mod(cell, 2.0);
	float coarse = mod(low.x * 2.0 + low.y * 3.0, 4.0);
	float fine = mod(half_cell.x * 2.0 + half_cell.y * 3.0, 4.0);
	return (coarse * 4.0 + fine + 0.5) / 16.0;
}

// The ink of `level` at `px`: flat, but for a narrow rough edge where one gives way to the next, as the title's
// sky has.
const float EDGE = 0.15;
int tone(float level, vec2 px, float most) {
	float rest = (fract(level) - 0.5) / EDGE + 0.5;
	return int(clamp(floor(level) + (rest > ordered(px) ? 1.0 : 0.0), 0.0, most));
}

float spot(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
}

float cloud(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = smoothstep(0.0, 1.0, fract(at));
	float top = mix(spot(cell), spot(cell + vec2(1.0, 0.0)), part.x);
	float low = mix(spot(cell + vec2(0.0, 1.0)), spot(cell + vec2(1.0, 1.0)), part.x);
	return mix(top, low, part.y);
}

// How bright the Milky Way is at `px`, 0 to 1.
float milky(vec2 px) {
	vec2 from_pole = (px + 0.5 - pole) / deg_px;
	float far = radians(length(from_pole));
	float ra = radians(90.0 + turn) - atan(-from_pole.y, from_pole.x);
	float galaxy_far = radians(GALAXY_FAR);
	float height = cos(far) * cos(galaxy_far) + sin(far) * sin(galaxy_far) * cos(ra - radians(GALAXY_RA));
	float off = abs(degrees(asin(clamp(height, -1.0, 1.0))));
	// The cloud's own grain goes round with it.
	vec2 fixed_px = vec2(cos(ra), sin(ra)) * degrees(far) * deg_px;
	float grain = cloud(fixed_px / 13.0) * 0.6 + cloud(fixed_px / 5.0 + 40.0) * 0.4;
	float band = 1.0 - smoothstep(2.0, 15.0, off + (grain - 0.5) * 12.0);
	// A dark lane along its middle.
	float lane = (1.0 - smoothstep(0.0, 4.0, off)) * smoothstep(0.45, 0.7, cloud(fixed_px / 9.0 + 90.0));
	return band * (0.55 + 0.45 * grain) - lane * 0.35;
}

void fragment() {
	vec2 px = floor(UV * view_size);
	vec3 ink;
	if (px.y < horizon) {
		float down = px.y / max(horizon, 1.0);
		float level = 0.35 + 0.65 * smoothstep(0.0, 0.55, down) + 0.95 * smoothstep(0.6, 1.0, down);
		level += max(milky(px), 0.0) * 1.35 * (1.0 - 0.5 * down);
		ink = INKS[tone(level, px, 3.0)];
	} else if (px.y < horizon + 1.0) {
		ink = HORIZON;
	} else {
		float depth = (px.y - horizon) / max(view_size.y - horizon, 24.0);
		ink = INKS[tone(1.35 - depth * 0.9, px, 2.0)];
		// Short glints, fewer and longer the nearer they are.
		float row = px.y - floor(horizon);
		float run = floor(4.0 + depth * 10.0);
		vec2 cell = vec2(floor((px.x + row * 7.0 + floor(TIME * 0.8 + row * 0.37) * 2.0) / run), row);
		if (mod(row, 2.0) < 1.0 && spot(cell) > 0.86 + depth * 0.1) {
			ink = GLINT;
		}
	}
	COLOR = vec4(ink, 1.0);
}
