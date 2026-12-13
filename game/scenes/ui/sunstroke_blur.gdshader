// Sunstroke (survival-meters): blurs and warms everything drawn before this rect.
// A 5x5 box blur over the screen texture, which works in the Compatibility renderer.
// en-la-mala: up to 8 rects of this rect's own pixels stay clear (the speech bubbles over the
// players, which explain the danger the blur stands for); MetersHud hands them over each frame.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
// Distance between samples, in screen pixels.
uniform float spread_px = 1.0;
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

void fragment() {
	for (int i = 0; i < 8; i++) {
		if (i >= clear_count) {
			break;
		}
		vec4 r = clear_rects[i];
		if (local_px.x >= r.x && local_px.y >= r.y && local_px.x < r.x + r.z && local_px.y < r.y + r.w) {
			discard;
		}
	}
	vec2 offset = SCREEN_PIXEL_SIZE * spread_px;
	vec3 sum = vec3(0.0);
	for (int x = -2; x <= 2; x++) {
		for (int y = -2; y <= 2; y++) {
			sum += texture(screen_texture, SCREEN_UV + vec2(float(x), float(y)) * offset).rgb;
		}
	}
	COLOR = vec4(mix(sum / 25.0, haze_color, haze), 1.0);
}
