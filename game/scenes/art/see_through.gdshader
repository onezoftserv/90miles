shader_type canvas_item;
// a-la-medida: a building, a palm or a mast turns see-through round what stands behind it. SeeThrough
// hands it the points, the finds and the picture's own foot, in the world.

#include "res://scenes/art/see_through.gdshaderinc"

uniform float foot = 0.0;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	COLOR = art_opened(COLOR, world, foot);
}
