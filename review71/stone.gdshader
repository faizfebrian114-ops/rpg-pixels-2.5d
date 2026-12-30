shader_type canvas_item;
uniform sampler2D slate : source_color, filter_nearest;
uniform sampler2D moss : source_color, filter_nearest;
uniform sampler2D rubble : source_color, filter_nearest;
uniform sampler2D marble : source_color, filter_nearest;
uniform sampler2D meadow : source_color, filter_nearest;
uniform sampler2D cloud : repeat_enable, filter_linear;
uniform int site;
uniform bool blend_edge = false;
vec2 mirror_tile(vec2 x) {return 1.0-abs(mod(x,2.0)-1.0);}
void fragment(){
	vec2 p=floor((UV-.5)*vec2(1024.,640.));
	vec2 u=mirror_tile((p+vec2(97.,51.))/192.);
	float n=texture(cloud,p/360.).r+0.28*texture(cloud,p/60.).r-.14;
	vec3 slab=texture(slate,u).rgb;
	vec3 dirt=texture(rubble,mirror_tile(p/192.)).rgb;
	float distance_side=abs(p.x)+n*95.;
	vec3 c;
	if(site==0){
		vec3 lawn=texture(meadow,fract(p/160.)).rgb*vec3(.91,.94,.84);
		float path=distance_side-p.y*.40;
		c=mix(texture(moss,u).rgb*1.16,lawn,smoothstep(110.,140.,path));
		c=mix(c,slab*1.17,1.-smoothstep(66.,99.,path));
		c*=.78+.36*n;
	}else{
		vec3 inlay=texture(marble,mirror_tile((p+vec2(96.,60.))/192.)).rgb;
		float inner=site==1 ? 145. : 241.;
		c=mix(inlay,slab,smoothstep(inner,inner+35.,distance_side));
		c=mix(c,dirt,smoothstep(.62,.86,n)*.89);
		c*=vec3(.76,.86,1.04)*(.83+n*.32);
		float edge=abs(p.x)+max(0.,-p.y-20.)*.65;
		c=mix(c,dirt*vec3(.31,.36,.47),smoothstep(285.,320.,edge));
		c*=1.-.43*smoothstep(235.,330.,edge);
	}
	float fade=1.-smoothstep(.55,.95,length(p/vec2(434.,292.))+.13*n);
	COLOR=vec4(c,blend_edge ? fade : 1.);
}
