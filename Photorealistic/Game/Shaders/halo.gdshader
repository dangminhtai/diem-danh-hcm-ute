shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;
uniform vec3 glow_color:source_color=vec3(1.);
uniform float haze=.11;
varying float visibility;
void vertex(){
	vec3 center=MODELVIEW_MATRIX[3].xyz;
	visibility=smoothstep(1.41,4.55,-center.z);
	POSITION=PROJECTION_MATRIX*vec4(center+vec3(VERTEX.xy,.24),1.);
}
void fragment(){
	vec2 q=UV-.5;
	float r=length(q);
	float glow=pow(max(0.,1.-r*2.),3.)+.38*exp(-r*31.);
	ALBEDO=glow_color;
	ALPHA=haze*glow*visibility;
}
