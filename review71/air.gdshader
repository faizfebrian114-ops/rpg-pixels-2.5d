shader_type canvas_item;
render_mode unshaded;
uniform int site;
uniform sampler2D cloud : repeat_enable, filter_linear;
uniform float clock;
void fragment(){
	vec2 p=floor((UV-.5)*vec2(1024.,640.));
	float beam=p.x+.42*p.y+48.;
	float noise=texture(cloud,p/340.+vec2(clock*.008,0.)).r;
	float bands=texture(cloud,vec2(beam*.007,clock*.006)).r;
	float ray=exp(-pow(abs(beam+122.)/55.,2.))+.45*exp(-pow(abs(beam-136.)/24.,2.));
	float light=ray*(.16+.7*bands)*(.75+.25*noise)*(1.-smoothstep(-126.,220.,p.y));
	vec3 tint=site==1?vec3(.49,.76,1.):vec3(1.,.85,.55);
	float fog=site==0?0.:.10*smoothstep(.34,.8,noise);
	COLOR=vec4(mix(vec3(.38,.51,.7),tint,smoothstep(.0,.13,light)),fog+light*.5);
}
