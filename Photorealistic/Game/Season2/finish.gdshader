shader_type spatial;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color;
uniform int surface_type;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	wn=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment() {
	vec3 weights=abs(wn);
	vec2 uv = weights.y>0.55 ? wp.xz : (weights.x>0.55 ? wp.zy : wp.xy);
	vec3 sample_c=texture(tex,uv*0.43).rgb;
	float lum=dot(sample_c,vec3(.25,.63,.12));
	vec3 color=tint;
	if(surface_type==0){
		vec2 cell=floor(uv);
		float noise=fract(sin(dot(cell,vec2(34.3,12.5)))*197.3);
		color *= (0.79+noise*.085+lum*.31);
		color *= 1.0-0.23*(1.0-smoothstep(0.,.41,abs(wp.z)));
		ROUGHNESS=.39+lum*.15;
	} else if(surface_type==1){
		float damp=1.0-smoothstep(.02,.78,wp.y);
		color*=.77+.27*lum-(.34-lum*.31)*damp;
		ROUGHNESS=.89;
	} else {
		color=mix(color,sample_c,.42)*(.74+.95*lum);
		ROUGHNESS=.58;
	}
	ALBEDO=color;
}
