shader_type canvas_item;
uniform float beat = 0.;
uniform float turn = 0.;
uniform bool profile = false;
varying vec2 local;
void vertex() {
	local = VERTEX / 48. + vec2(.5,1.);
}
void fragment() {
	float side=smoothstep(.46,.54,local.x)*2.-1.;
	float legs=smoothstep(.7,.94,local.y);
	float arms=smoothstep(.08,.18,abs(local.x-.5))*smoothstep(.36,.52,local.y)*(1.-legs);
	float shift=turn*(1.-smoothstep(.38,.8,local.y));
	float stride=profile ? side*legs*(1.-abs(beat))*5. : -beat*legs;
	vec2 delta=vec2(stride+beat*arms-shift,max(0.,side*beat)*legs*3.-side*beat*arms);
	COLOR=texture(TEXTURE,UV+round(delta)*TEXTURE_PIXEL_SIZE);
}
