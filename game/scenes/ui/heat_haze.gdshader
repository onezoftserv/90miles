// body-tells "Heat haze steps": a warm wash in from every edge of the screen, deepest at the edge
// and clear in the centre, whose inner edge wobbles slowly like hot air. It reads no screen
// texture, so it never fights the Ánimo veil or the sunstroke blur. HeatHaze sets the uniforms;
// `time_s` stays 0 with "Reducir destellos" on, which holds the wash still.
shader_type canvas_item;

uniform vec4 haze_color : source_color = vec4(0.87, 0.44, 0.15, 1.0);
uniform float strength = 0.0;
uniform float edge_px = 40.0;
uniform vec2 size_px = vec2(640.0, 360.0);
uniform float shimmer_px = 3.0;
uniform float shimmer_hz = 0.6;
uniform float time_s = 0.0;

const float STEPS = 4.0;
// The wobble's wavelength along the edge, in pixels.
const float WAVE_PX = 48.0;

void fragment() {
	vec2 px = floor(UV * size_px);
	float turn = time_s * shimmer_hz * 6.2831853;
	float wave_x = sin(px.y / WAVE_PX * 6.2831853 + turn) * shimmer_px;
	float wave_y = sin(px.x / WAVE_PX * 6.2831853 + turn * 1.3) * shimmer_px;
	float from_side = min(px.x, size_px.x - px.x) + wave_x;
	float from_top = min(px.y, size_px.y - px.y) + wave_y;
	float depth = clamp(1.0 - min(from_side, from_top) / max(edge_px, 1.0), 0.0, 1.0);
	float stepped = ceil(depth * STEPS) / STEPS;
	COLOR = vec4(haze_color.rgb, strength * stepped * stepped);
}
