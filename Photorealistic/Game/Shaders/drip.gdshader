shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
uniform float hit=1.;
void fragment(){
	float radius=length(UV-.5);
	float wave=radius-hit*.45;
	float a=1.-smoothstep(.0,.027,abs(wave));
	float b=1.-smoothstep(.0,.018,abs(wave+.118));
	ALBEDO=vec3(.58,.72,.71);
	ALPHA=(.44*a+.19*b)*(1.-hit)*max(0.,.27+abs(UV.y-.5));
}
