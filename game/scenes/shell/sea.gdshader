// The picture behind the title and the menus (ui-shell "Title screen", la-portada): Havana at sundown
// from the water. The sky, the bank of cloud that drifts across it and the shore are painted
// (tools/art/title.py); the sea under them is drawn here, every pixel a whole one of the 640x360 view
// and every colour the master palette's. Written for 90 Millas.
shader_type canvas_item;

uniform sampler2D sky : filter_nearest, repeat_disable;
uniform sampler2D clouds : filter_nearest, repeat_enable;
uniform sampler2D city : filter_nearest, repeat_disable;
uniform vec2 view_size = vec2(640.0, 360.0);
// The first row of water, and the sun's column.
uniform float horizon = 160.0;
uniform float sun_x = 461.0;
// How fast the cloud goes by, in px a second.
uniform float cloud_pace = 1.4;

const float CLOUDS_HIGH = 64.0;
const vec2 CITY = vec2(320.0, 56.0);
// The shore's own dark lies on this many rows of water.
const float CITY_IN_WATER = 2.0;
// The water from the horizon to the raft: the glow on it, then deeper blues. The row each is whole at.
const int BANDS = 6;
const vec3 WATER[BANDS] = {
	vec3(0.8510, 0.3412, 0.3882), vec3(0.4627, 0.2588, 0.5412), vec3(0.2471, 0.2471, 0.4549),
	vec3(0.1882, 0.3765, 0.5098), vec3(0.1647, 0.3333, 0.4706), vec3(0.1333, 0.1255, 0.2039)
};
const float ROWS[BANDS] = {0.0, 12.0, 34.0, 68.0, 126.0, 214.0};
const vec3 LIT[BANDS] = {
	vec3(0.8745, 0.4431, 0.1490), vec3(0.8510, 0.3412, 0.3882), vec3(0.4627, 0.2588, 0.5412),
	vec3(0.2275, 0.4353, 0.5725), vec3(0.2902, 0.5216, 0.6588), vec3(0.1882, 0.3765, 0.5098)
};
const vec3 SUN[3] = {vec3(0.9804, 0.9098, 0.7686), vec3(0.9333, 0.7647, 0.6039), vec3(0.8745, 0.4431, 0.1490)};

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(127.1, 311.7))) * 43758.5453);
}

// The share of a 4x4 dither at `px` that comes on last, from 0 to 1.
float dither(vec2 px) {
	ivec2 at = ivec2(px) - (ivec2(px) / 4) * 4;
	int order[16] = {0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5};
	return (float(order[at.y * 4 + at.x]) + 0.5) / 16.0;
}

vec3 water(vec2 px) {
	float row = px.y - horizon;
	// The glow reaches further down the water under the sun.
	float glow = row - 16.0 * max(0.0, 1.0 - abs(px.x - sun_x) / 170.0) * smoothstep(0.0, 24.0, row);
	int band = 0;
	for (int i = 0; i < BANDS - 1; i++) {
		if (glow >= ROWS[i]) {
			float step_in = ((glow - ROWS[i]) / (ROWS[i + 1] - ROWS[i]) - 0.5) / 0.5;
			band = step_in > dither(px) ? i + 1 : i;
		}
	}
	vec3 color = WATER[band];
	// Swells: rows that open out toward the raft, each with crests of its own length going by.
	float far = log(1.0 + row * 0.055) * 9.0;
	float swell = floor(far);
	float within = fract(far);
	float wide = 9.0 + swell * swell * 0.28;
	float pace = (2.0 + swell * 0.55) * (hash(vec2(swell, 3.0)) < 0.5 ? 1.0 : -1.0);
	float along = px.x + floor(TIME * pace) + hash(vec2(swell, 7.0)) * 90.0;
	float crest = floor(along / wide);
	float pick = hash(vec2(crest, swell));
	float reach = abs(fract(along / wide) - 0.5) * 2.0;
	float body = 0.3 + 0.5 * hash(vec2(crest, swell + 40.0));
	if (pick > 0.42 && reach < body) {
		// A crest is thicker in its middle and dips at its ends.
		float dip = 0.18 + reach * reach * 0.4;
		float thick = swell < 9.0 ? 0.5 : 0.2;
		if (within > dip && within < dip + thick * (1.0 - reach * 0.6)) {
			color = LIT[band];
		} else if (swell > 9.0 && within >= dip + thick * (1.0 - reach * 0.6) && within < dip + thick * 1.9 * (1.0 - reach)) {
			color = WATER[min(band + 1, BANDS - 1)];
		}
	}
	// The sun's road: glints that lie on the swells, wider and fewer as they come nearer.
	float road = abs(px.x - sun_x) / (22.0 + row * 0.2);
	float strips = 1.0 + floor(swell / 4.0);
	float strip = floor(within * strips);
	float long = 4.0 + swell * 1.3;
	float glint = hash(vec2(floor((px.x + floor(TIME * pace * 1.5)) / long), swell * 5.0 + strip + 11.0 * floor(TIME * 1.3 + hash(vec2(swell, strip)))));
	if (road < 1.0 && glint > 0.4 + road * road * 0.5 && fract(within * strips) < 0.62) {
		color = SUN[road < 0.42 ? 0 : road < 0.68 ? 1 : 2];
	}
	return color;
}

void fragment() {
	vec2 px = floor(UV * view_size);
	vec3 color;
	if (px.y < horizon) {
		color = texture(sky, (px + 0.5) / vec2(view_size.x, horizon)).rgb;
		float into = px.y - (horizon - CLOUDS_HIGH);
		if (into >= 0.0) {
			vec4 cloud = texture(clouds, vec2(px.x + 0.5 + floor(TIME * cloud_pace), into + 0.5) / vec2(view_size.x, CLOUDS_HIGH));
			color = mix(color, cloud.rgb, step(0.5, cloud.a));
		}
	} else {
		color = water(px);
	}
	vec2 shore = px - vec2(0.0, horizon + CITY_IN_WATER - CITY.y);
	if (shore.y >= 0.0 && shore.y < CITY.y && shore.x < CITY.x) {
		vec4 land = texture(city, (shore + 0.5) / CITY);
		color = mix(color, land.rgb, step(0.5, land.a));
	}
	COLOR = vec4(color, 1.0);
}
