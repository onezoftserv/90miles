// lo-chiquito: a figure of Los aparecidos (AparecidosView). It takes a person's own frame and leaves
// three tones of it, so it has a body, clothes and hair but no face to know anyone by. On land its legs
// come apart into nothing before they reach the ground; on water only the head and the shoulders are
// out, dark, with the sea closing round them.
shader_type canvas_item;

// The three tones: the drawing's own line, its middle colours and its light ones.
uniform vec4 line_tone : source_color = vec4(0.25, 0.25, 0.45, 1.0);
uniform vec4 body_tone : source_color = vec4(0.6, 0.68, 0.72, 1.0);
uniform vec4 light_tone : source_color = vec4(0.8, 0.86, 0.99, 1.0);
// How solid it is, 0 to 1.
uniform float solid = 1.0;
// On water: only what stands over `cut_row` shows.
uniform bool in_water = false;
uniform float cut_row = 20.0;
// On land: the legs come apart between these rows.
uniform float fade_from = 21.0;
uniform float fade_to = 34.0;

const float THRESHOLDS[16] = {
	0.03, 0.53, 0.16, 0.66,
	0.78, 0.28, 0.91, 0.41,
	0.22, 0.72, 0.09, 0.59,
	0.97, 0.47, 0.84, 0.34
};

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float threshold(vec2 spot) {
	ivec2 cell = ivec2(floor(spot)) % 4;
	return THRESHOLDS[cell.y * 4 + cell.x];
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	float light = dot(texel.rgb, vec3(0.299, 0.587, 0.114));
	vec4 tone = light < 0.2 ? line_tone : (light < 0.6 ? body_tone : light_tone);
	float shown = texel.a > 0.5 ? 1.0 : 0.0;
	if (in_water) {
		float below = floor(at.y) - cut_row;
		float aside = abs(at.x - 16.0);
		if (below >= 0.0) {
			// The sea round it: a wide mark at the line, a short one under it.
			shown = (below == 0.0 && aside < 10.0) || (below == 2.0 && aside < 5.0) ? 1.0 : 0.0;
			tone = light_tone;
		}
	} else {
		shown *= step(smoothstep(fade_from, fade_to, at.y), threshold(at));
	}
	COLOR = vec4(tone.rgb, tone.a * shown * solid);
}
