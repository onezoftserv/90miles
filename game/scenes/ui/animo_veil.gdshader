// animo-tiers, ui-shell "Ánimo veil": everything drawn before this rect loses colour and the edges
// darken, in flat steps for the pixel look. AnimoVeil sets the two levels each frame. A
// BackBufferCopy sits before the rect, so it reads the screen with the sunstroke blur already on it.
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest;
uniform float desaturation = 0.0;
uniform float vignette = 0.0;
uniform vec4 edge_color : source_color = vec4(0.13, 0.13, 0.2, 1.0);
// How deep the dark edge reaches in from each side, in the rect's own pixels.
uniform float edge_px = 96.0;
uniform vec2 size_px = vec2(640.0, 360.0);

const float STEPS = 4.0;

void fragment() {
	vec3 seen = texture(screen_texture, SCREEN_UV).rgb;
	float grey = dot(seen, vec3(0.299, 0.587, 0.114));
	seen = mix(seen, vec3(grey), desaturation);
	vec2 px = UV * size_px;
	float from_edge = min(min(px.x, size_px.x - px.x), min(px.y, size_px.y - px.y));
	float depth = clamp(1.0 - from_edge / edge_px, 0.0, 1.0);
	float stepped = ceil(depth * STEPS) / STEPS;
	COLOR = vec4(mix(seen, edge_color.rgb, vignette * stepped * stepped), 1.0);
}
