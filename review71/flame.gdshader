shader_type canvas_item;
uniform float clock;
uniform float seed;
void fragment(){
	vec2 p=UV;
	float w=smoothstep(.45,1.,1.-p.y);
	p.x+=.048*w*sin(clock*10.+seed+8.*p.y);
	p.y+=.032*w*sin(clock*14.+seed);
	COLOR=texture(TEXTURE,p)*vec4(vec3(1.)+w*.13*sin(clock*11.+seed),1.);
}
