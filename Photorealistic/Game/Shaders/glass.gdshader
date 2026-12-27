shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, specular_schlick_ggx;
uniform sampler2D grime : filter_linear_mipmap,repeat_enable;
varying vec3 w;
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 q=vec2(w.x+w.z,w.y);
	float stains=texture(grime,q*.48).r;
	float drops=texture(grime,q*vec2(1.8,.096)+vec2(.0,-TIME*.007)).g;
	float k=pow(1.-abs(dot(NORMAL,VIEW)),3.);
	ALBEDO=vec3(.053,.093,.108)*(.68+stains);
	ROUGHNESS=.14+.16*drops;
	METALLIC=.39;
	ALPHA=clamp(.22+abs(stains-.48)*.49+k*.35+.14*drops,.12,.8);
}
