// la-tierra-viva: the wind low over the ground (LandWind), for the shaders of what grows there. The driver
// (LandWindDriver) hands it over in columns across the view, a few times a second: x how far it bends, in
// the trade wind's measure and east positive, y how much of it is a puff or a gust.
const int WIND_COLUMNS = 24;
const float WIND_TAU = 6.2831853;
const vec3 WIND_LEAF = vec3(106.0, 190.0, 48.0) / 255.0;
const vec3 WIND_LIT = vec3(153.0, 229.0, 80.0) / 255.0;
// The most of a plant's leaves that turn at once.
const float WIND_TURNED = 0.45;

uniform vec2 wind[WIND_COLUMNS];
// The first column's place (global px) and the px between two.
uniform float wind_from = 0.0;
uniform float wind_every = 32.0;
// The day clock, in steps.
uniform float wind_clock = 0.0;
// "Reducir destellos": no quick flutter and no light on the leaves.
uniform bool wind_calm_eye = false;

vec2 wind_at(float x) {
	float at = clamp((x - wind_from) / wind_every, 0.0, float(WIND_COLUMNS - 1));
	int left = int(at);
	return mix(wind[left], wind[min(left + 1, WIND_COLUMNS - 1)], fract(at));
}

// How far the top of the plant whose foot is at `foot` leans now, in whole pixels, for a plant that gives
// `give` px to the trade wind. It never stands stiff in a wind: it swings about its lean, each plant in
// its own time, less far and faster the harder it blows.
float wind_bend(vec2 foot, float give) {
	float blows = wind_at(foot.x).x;
	float hard = clamp(abs(blows) - 1.0, 0.0, 1.0);
	float phase = foot.x * 0.171 + foot.y * 0.293;
	float slow = sin(WIND_TAU * wind_clock / 3.2 + phase);
	float quick = wind_calm_eye ? 0.0 : sin(WIND_TAU * wind_clock / 0.9 + phase * 1.7);
	float swing = mix(slow, quick, 0.25 + 0.4 * hard);
	return floor(blows * give * (mix(0.6, 0.8, hard) + mix(0.4, 0.2, hard) * swing) + 0.5);
}

float wind_hash(vec2 at) {
	return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453);
}

// The leaves turn their pale side as a puff goes over: a share of the leaf green shows the light green, two
// pixels at a time. Palette colours only.
vec3 wind_leaves(vec3 rgb, vec2 foot, vec2 texel) {
	if (wind_calm_eye || any(greaterThan(abs(rgb - WIND_LEAF), vec3(0.002)))) {
		return rgb;
	}
	return wind_hash(floor(texel * vec2(0.5, 1.0))) < wind_at(foot.x).y * WIND_TURNED ? WIND_LIT : rgb;
}
