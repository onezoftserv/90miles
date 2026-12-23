shader_type canvas_item;
// monte-adentro: a tree or a shrub turns see-through round what stands behind it. Every sheet of
// growth_tiles.tres is one row of pieces with no padding, so the foot of the piece a pixel belongs to is
// the bottom of its texture.

#include "res://scenes/art/see_through.gdshaderinc"

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	COLOR = art_opened(COLOR, world, world.y + (1.0 - UV.y) / TEXTURE_PIXEL_SIZE.y);
}
