shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float clock;
uniform float power;
uniform sampler2D cloud : repeat_enable, filter_linear;
void fragment(){
	vec2 p=(floor(UV*74.)-36.5)/25.;
	float r=length(p);
	float t=clock*1.7;
	float a=atan(p.y,p.x);
	float swirl=a-t+4.*r;
	float mist=texture(cloud,vec2(cos(swirl),sin(swirl))*r*.48+t*.034).r;
	float ripple=.5+.5*sin(3.*a+12.*r-t*2.+mist*8.);
	float rim=exp(-abs(r-.91-.055*sin(a*6.-t))*16.);
	float core=pow(max(.0,1.-r),4.);
	float energy=(mist*.92+ripple*.35)*(1.-smoothstep(.72,1.,r));
	vec3 col=vec3(.015,.23,.84)*energy+vec3(.32,.95,1.)*(rim+core*1.6)+vec3(.04,.36,.39)*pow(ripple,3.)*energy;
	COLOR=vec4(col,power);
}
