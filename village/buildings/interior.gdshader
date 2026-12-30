shader_type canvas_item;
render_mode unshaded;
uniform bool chapel;
uniform vec3 ambient;
uniform float fade;
varying vec2 foot;

void vertex() {
	foot = VERTEX;
}

float room(vec2 p, vec2 center, vec2 half_size) {
	vec2 q = abs(p - center) - half_size;
	return max(q.x,q.y);
}

void fragment() {
	float dist = room(foot,vec2(0.,-119.),vec2(137.,115.));
	if (chapel) {
		dist = min(room(foot,vec2(0.,-328.),vec2(123.,252.)),
			min(room(foot,vec2(-175.,-417.),vec2(59.,104.)),
				room(foot,vec2(0.,-42.),vec2(63.,44.))));
	}
	float recess = smoothstep(-38.,0.,dist);
	float outside = smoothstep(-3.,4.,dist);
	vec3 col = mix(ambient,vec3(0.016,0.013,0.036),outside);
	COLOR = vec4(col,fade*(0.08+0.24*recess+0.65*outside));
}
