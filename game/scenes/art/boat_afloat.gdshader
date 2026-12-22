// barcos-de-verdad: a boat as tall as it is beside a person, lying in the water. It is cut at its water
// line with the ripple on it, as waterline.gdshader cuts a swimmer, and it turns see-through round
// whoever stands behind it, as see_through.gdshader turns a building. A sprite has one material, so a
// boat needs both in one. SeeThrough hands it the points and the foot.
shader_type canvas_item;

#include "res://scenes/art/art_common.gdshaderinc"
#include "res://scenes/art/see_through.gdshaderinc"

// Node-local px of the water line.
uniform float water_line_y = 0.0;
uniform vec4 foam_color : source_color = vec4(0.56078434, 0.8784314, 0.9411765, 1.0);
uniform float foot = 0.0;

varying vec2 world;

void vertex() {
	art_modulate = COLOR;
	art_local_y = VERTEX.y;
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 texel = texture(TEXTURE, UV);
	bool ripple = texel.a > 0.0 && art_on_ripple(art_local_y, water_line_y);
	texel.rgb = ripple ? foam_color.rgb : texel.rgb;
	texel = art_opened(texel, world, foot);
	texel.a *= art_water_alpha(art_local_y, water_line_y);
	COLOR = texel * art_modulate;
}
