// Sunstroke (survival-meters; lo-que-pide-el-cuerpo "Sunstroke sees double"): everything drawn before this rect
// is seen twice, the second picture a few pixels off, and its rows swim sideways like hot air. Whole pixels
// only, two looks at the screen a pixel. SunstrokeSight sets where the second picture is and how far it has
// come; both stand still with "Reducir destellos" on.
// en-la-mala: up to 8 rects of this rect's own pixels stay clear (the speech bubbles over the
// players, which explain the danger the blur stands for); MetersHud hands them over each frame.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
// The second picture's place, in whole pixels, and how much of it is seen.
uniform vec2 ghost_px = vec2(4.0, 0.0);
uniform float ghost = 0.42;
// How far a row swims, how many rows a wave takes, and where the wave is (radians).
uniform float swim_px = 1.4;
uniform float swim_rows = 40.0;
uniform float roll = 0.0;
// How much of the warm haze color is mixed in.
uniform float haze = 0.12;
uniform vec3 haze_color : source_color = vec3(1.0, 0.85, 0.6);
// en-la-mala: the clear rects (x, y, width, height in this rect's pixels) and how many are in use.
uniform vec4 clear_rects[8];
uniform int clear_count = 0;

varying vec2 local_px;

void vertex() {
	local_px = VERTEX;
}

bool is_clear(vec2 px) {
	for (int i = 0; i < 8; i++) {
		if (i >= clear_count) {
			return false;
		}
		vec4 r = clear_rects[i];
		if (px.x >= r.x && px.y >= r.y && px.x < r.x + r.z && px.y < r.y + r.w) {
			return true;
		}
	}
	return false;
}

void fragment() {
	if (is_clear(local_px)) {
		discard;
	}
	float swim = floor(sin(floor(local_px.y) / swim_rows * 6.2831853 + roll) * swim_px + 0.5);
	vec2 off = vec2(swim, 0.0);
	vec3 seen = texture(screen_texture, SCREEN_UV + off * SCREEN_PIXEL_SIZE).rgb;
	// What stays clear is there once: neither look takes a piece of it.
	if (is_clear(local_px + off)) {
		seen = texture(screen_texture, SCREEN_UV).rgb;
	}
	off += ghost_px;
	vec3 again = is_clear(local_px + off) ? seen : texture(screen_texture, SCREEN_UV + off * SCREEN_PIXEL_SIZE).rgb;
	COLOR = vec4(mix(mix(seen, again, ghost), haze_color, haze), 1.0);
}
