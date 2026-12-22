// The fog that closes round the viewer (la-neblina, weather-daynight "Fog on screen"; lo-que-quedaba D3).
// Clear round `eye`, then grey in whole steps out to `radius`. Two slow layers of value noise, held to
// the world and drifting past each other, push the steps in and out, so the edge is tongues of fog and
// not a ring, and a 4x4 dither softens each step. FogOverlay sets the uniforms every frame.
shader_type canvas_item;

// The viewer and how far they see, in this node's pixels.
uniform vec2 eye = vec2(0.0);
uniform float radius = 128.0;
uniform float time_s = 0.0;
// The size of a bank of fog in px, and how far it drifts in a second.
uniform float bank_px = 34.0;
uniform float drift_px_s = 5.0;
// How much of the sight a bank may push the edge in or out.
uniform float reach = 0.3;

// The grey begins at this share of the sight and is whole at 1; it goes up in this many steps.
const float FROM = 0.58;
const float STEPS = 5.0;
const float THICKEST = 0.95;
// Past the sight nothing shows; the banks are told apart by this much light instead, in SHADES steps.
const float SHADE = 0.1;
const float SHADES = 3.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float hash(ivec2 cell) {
	uint h = uint(cell.x) * 374761393u + uint(cell.y) * 668265263u;
	h = (h ^ (h >> 13u)) * 1274126177u;
	return float((h ^ (h >> 16u)) & 65535u) / 65535.0;
}

float noise(vec2 p) {
	ivec2 cell = ivec2(floor(p));
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + ivec2(1, 0)), f.x), mix(hash(cell + ivec2(0, 1)), hash(cell + ivec2(1, 1)), f.x), f.y);
}

float dither(ivec2 p) {
	const int BAYER[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(BAYER[(p.y & 3) * 4 + (p.x & 3)]) + 0.5) / 16.0;
}

void fragment() {
	vec2 p = floor(at) + 0.5;
	// Banks lie flatter than they are wide, as they do seen from above and in front.
	vec2 q = p * vec2(1.0, 1.5) / bank_px;
	float drift = time_s * drift_px_s / bank_px;
	float bank = noise(q + vec2(drift, 0.0)) * 0.6 + noise(q * 2.1 - vec2(drift * 1.4, drift * 0.3)) * 0.4;
	float far = length(p - eye) / max(radius, 1.0);
	float edge = far + (bank - 0.5) * 2.0 * reach * smoothstep(0.35, 0.7, far);
	float thick = clamp((edge - FROM) / (1.0 - FROM), 0.0, 1.0);
	float rough = dither(ivec2(floor(at)));
	COLOR.a *= floor(thick * STEPS + rough) / STEPS * THICKEST;
	COLOR.rgb *= 1.0 - SHADE * floor(smoothstep(0.25, 0.75, 1.0 - bank) * SHADES + rough) / SHADES;
}
