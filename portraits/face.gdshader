shader_type canvas_item;

uniform sampler2D faces : source_color, filter_linear;
uniform sampler2D extra : source_color, filter_linear;
uniform vec2 bridge;
uniform vec2 tile_anchor;
uniform vec2 tile_scale;
uniform int previous;
uniform int current;
uniform float blend;
uniform float blink;

// Coordinates in the original 1024 x 1536 painting, independent of import size.
vec3 sample_face(sampler2D atlas, vec2 p, int index) {
	vec2 tile = vec2(float((index-1)%2),float((index-1)/2));
	vec2 uv = (tile + (tile_anchor + p * tile_scale) / 627.0) * 0.5;
	vec2 d = vec2(0.00063, 0.00063);
	vec3 ink = (texture(atlas,uv+d).rgb + texture(atlas,uv-d).rgb +
		texture(atlas,uv+vec2(d.x,-d.y)).rgb + texture(atlas,uv+vec2(-d.x,d.y)).rgb) * 0.25;
	return ink;
}

vec3 expression(vec3 base, vec2 p, int index) {
	if (index == 0) { return base; }
	vec3 ink;
	if (index == 9) {
		ink = sample_face(faces,p,1);
		float cheek = length((abs(p-vec2(0.,34.))-vec2(55.,0.))/vec2(49.,26.));
		ink *= mix(vec3(1.,0.56,0.63),vec3(1.),smoothstep(0.,1.,cheek));
		ink = mix(ink,sample_face(extra,p,2),smoothstep(60.,75.,p.y));
	} else if (index == 10) {
		ink = mix(sample_face(faces,p,1),sample_face(extra,p,2),smoothstep(36.,54.,p.y));
	} else if (index > 4) {
		ink = sample_face(extra,p,index-4);
	} else {
		ink = sample_face(faces,p,index);
	}
	// Feather inside the jawline and temples, leaving the silhouette untouched.
	float width = mix(106.,53.,smoothstep(10.,86.,p.y));
	float mask = (1.-smoothstep(width-16.,width,abs(p.x))) *
		smoothstep(-72.,-48.,p.y) * (1.-smoothstep(108.,126.,p.y));
	return mix(base, ink, mask);
}

void fragment(){
	vec2 p = UV * vec2(1024.,1536.) - bridge;
	if(abs(p.x)<110. && p.y > -74. && p.y < 128.){
		vec3 base = COLOR.rgb;
		vec3 face = mix(expression(base,p,previous),expression(base,p,current),blend);
		float lid = 1.-smoothstep(13.,24.,abs(p.y));
		COLOR.rgb = mix(face,expression(base,p,2),blink*lid);
	}
}
