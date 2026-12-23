// de-una-pantalla-a-otra: the fade's colour with a round hole in it, cut on the rect's own whole pixels like the rest
// of the picture. There is no hole at a radius under 0.
shader_type canvas_item;

// The rect's size, and the hole's middle and radius, in the rect's own pixels.
uniform vec2 size_px = vec2(640.0, 360.0);
uniform vec2 at_px = vec2(320.0, 180.0);
uniform float radius_px = -1.0;

void fragment() {
	vec2 px = floor(UV * size_px) + 0.5;
	COLOR.a *= step(radius_px, distance(px, floor(at_px)));
}
