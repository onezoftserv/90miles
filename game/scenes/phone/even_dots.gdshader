shader_type canvas_item;
// llena-la-pantalla: the game's picture at a scale between two whole numbers. A dot keeps its own colour up
// to its edge, and only the screen's pixel that lies on the edge mixes the two: linear, but one pixel wide.
// At a whole number this gives what nearest gives.

uniform float zoom = 1.0;

void fragment() {
	vec2 dots = UV / TEXTURE_PIXEL_SIZE;
	vec2 edge = floor(dots + 0.5);
	COLOR = texture(TEXTURE, (edge + clamp((dots - edge) * zoom, -0.5, 0.5)) * TEXTURE_PIXEL_SIZE);
}
