shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D leaves_tex:source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D cutout:filter_linear_mipmap, repeat_disable;
uniform sampler2D normals:hint_normal,filter_linear_mipmap, repeat_disable;
varying float varied;
varying float distance_leaf;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float sway=sin(1.87*TIME+world.z*.87+world.x*.61)*.062;
	sway+=sin(TIME*4.2+world.x*1.41+world.y*.77)*.019;
	VERTEX.xz+=vec2(sway,.37*sway)*smoothstep(2.,6.,VERTEX.y);
	varied=.71+.24*sin(world.z*.97+world.y*.71)+.11*cos(world.x*.86);
	distance_leaf=distance(world,CAMERA_POSITION_WORLD);
}
void fragment(){
	ALPHA=texture(cutout,UV).r;
	ALPHA_SCISSOR_THRESHOLD=mix(.41,.29,smoothstep(14.,47.,distance_leaf));
	ALBEDO=texture(leaves_tex,UV).rgb*vec3(.74,.87,.94)*varied;
	if (!FRONT_FACING){NORMAL=-NORMAL;}
	NORMAL_MAP=texture(normals,UV).rgb;
	NORMAL_MAP_DEPTH=.72;
	ROUGHNESS=.57;
	SPECULAR=.27;
	BACKLIGHT=ALBEDO*.28;
}
