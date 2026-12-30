shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform vec4 pigment : source_color;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y += sin(6.0*p.x)*0.093 + cos(12.1*p.x)*0.062;
	float d = length(p);
	float ragged = sin(27.1*p.x + 12.0*p.y)*cos(14.0*p.y)*0.041 +
			cos(18.3*p.x - 15.2*p.y)*0.047 + sin(p.y*9.1)*0.05;
	float bank = d + ragged;
	float wave = sin(bank*37.0 - TIME*2.3 + sin(p.y*14.0));
	float reflected = 0.032 * smoothstep(0.77,1.0,wave) + 0.088*smoothstep(0.71,0.85,bank);
	ALBEDO = pigment.rgb * (1.0 + 0.12*wave) + vec3(reflected);
	ALPHA = 0.94*(1.0 - smoothstep(0.68,0.89,bank));
}
