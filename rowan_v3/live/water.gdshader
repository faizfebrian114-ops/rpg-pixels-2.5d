shader_type canvas_item;
void fragment() {
	vec2 pos = UV * vec2(128.0,224.0);
	float time = floor(TIME*6.0)/6.0;
	float row = floor(pos.y/3.);
	float dx = floor(sin(row*7.5+time)*3.);
	float u = abs(mod(floor(pos.x)+dx,72.)-36.);
	float v = abs(mod(pos.y+floor(time*4.),224.)-112.);
	vec3 pool = texture(TEXTURE,vec2(46.+u,45.+v)/vec2(128.,224.)).rgb;
	COLOR = vec4(pool*vec3(0.65,0.96,1.12)+vec3(0.015,0.07,0.11),1.0);
}
