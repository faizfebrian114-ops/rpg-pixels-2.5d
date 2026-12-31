shader_type canvas_item;
uniform float beat = 0.0;
varying vec2 local;
void vertex() {
	local = VERTEX / vec2(313.,310.) + vec2(.5,1.);
}
void fragment() {
	// Atlas residents share one 313x310 cut. Alternate foot lift and arm swing.
	vec2 p=local;
	float side=smoothstep(.46,.54,p.x)*2.-1.;
	float legs=smoothstep(.64,.87,p.y);
	float arms=smoothstep(.09,.2,abs(p.x-.5))*smoothstep(.25,.47,p.y)*(1.-legs);
	vec2 delta = vec2(beat*(arms*8.-legs*5.),max(0.,side*beat)*legs*20.-side*beat*arms*11.);
	vec2 uv=UV+round(delta)*TEXTURE_PIXEL_SIZE;
	COLOR=texture(TEXTURE,uv);
}
