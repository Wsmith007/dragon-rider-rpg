shader_type canvas_item;

uniform vec4 deep : source_color = vec4(0.16, 0.31, 0.33, 1.0);
uniform vec4 shallow : source_color = vec4(0.39, 0.61, 0.58, 1.0);
varying vec2 local_position;

void vertex() {
	local_position = VERTEX;
}

void fragment() {
	vec2 p = local_position;
	float drift = TIME * 0.65;
	float swell = sin(p.y * 0.21 + sin(p.x * 0.062 - drift) * 1.6 - drift * 3.0);
	float cross_swell = sin(p.y * 0.37 - p.x * 0.057 + drift * 1.8);
	float glint = smoothstep(0.71, 0.99, swell) * smoothstep(0.03, 0.75, cross_swell);
	float current = 0.33 + 0.16 * sin(p.x * 0.055 + p.y * 0.034 - drift);
	COLOR = mix(deep, shallow, current + glint * 0.47);
}
