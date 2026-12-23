shader_type canvas_item;
// la-chismosa: the night's darkness away from light, on this peer's screen only. `lights` holds
// screen points (viewport pixels) and their radius; the dark comes on over `edge_px` at each
// light's edge in `steps` hard steps. Drawing only.

uniform float darkness = 0.0;
uniform int count = 0;
uniform vec3 lights[32];
uniform float edge_px = 24.0;
uniform float steps = 3.0;
uniform vec2 view_size = vec2(640.0, 360.0);
// que-se-lea: the plates of what is said (left, top, right, bottom): the dark does not cover them.
uniform int said_count = 0;
uniform vec4 said[8];
// por-encima-de-lo-dicho: each plate's tail: its middle, where it leaves the plate, how far it goes on (less
// than 0: up). It narrows to nothing over that length.
uniform vec3 tails[8];
// la-noche-no-parpadea: how much of the dark each plate holds off, 0 to 1: it lets go as the line fades.
uniform float said_seen[8];

void fragment() {
	vec2 at = UV * view_size;
	float lit = 0.0;
	for (int i = 0; i < count; i++) {
		float d = distance(at, lights[i].xy);
		lit = max(lit, clamp((lights[i].z - d) / max(edge_px, 0.001), 0.0, 1.0));
	}
	lit = ceil(lit * steps) / max(steps, 1.0);
	for (int i = 0; i < said_count; i++) {
		if (all(greaterThanEqual(at, said[i].xy)) && all(lessThan(at, said[i].zw))) {
			lit = max(lit, said_seen[i]);
		}
		float along = (at.y - tails[i].y) * sign(tails[i].z);
		if (along >= 0.0 && abs(at.x - tails[i].x) < abs(tails[i].z) - along) {
			lit = max(lit, said_seen[i]);
		}
	}
	COLOR = vec4(0.0, 0.0, 0.03, darkness * (1.0 - lit));
}
