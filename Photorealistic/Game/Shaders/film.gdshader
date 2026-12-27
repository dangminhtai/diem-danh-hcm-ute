shader_type canvas_item;
render_mode unshaded;
uniform sampler2D frame : hint_screen_texture, filter_linear;
uniform float fear = 0.;
uniform float shock = 0.;
uniform float menu = 0.;
uniform float hidden = 0.;
uniform float blink = 0.;
uniform float quiet = 0.;
uniform float muted = 0.;
uniform float fade = 0.;
float hash(vec2 p) {
	vec3 p3=fract(vec3(p.xyx)*.1031);
	p3+=dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
void fragment(){
	vec2 q=SCREEN_UV-.5;
	float r=dot(q,q);
	float f=fear*(1.-.75*muted);
	vec2 uv=.5+q*(.994+.015*r+.019*f*r);
	float band=(1.-muted)*step(.958,hash(vec2(floor(uv.y*63.),floor(TIME*21.))));
	uv.x+=band*(hash(vec2(floor(uv.y*458.),floor(TIME*24.)))-.5)*(.017*f+.04*shock);
	float ab=.0014+r*.0032+f*.009+shock*.022*(1.-.91*muted);
	vec3 c=texture(frame,uv).rgb;
	c.r=texture(frame,uv+q*ab).r;
	c.b=texture(frame,uv-q*ab).b;
	float y=dot(c,vec3(.24,.68,.08));
	c=mix(c,vec3(y),.09+.26*shock);
	c*=mix(vec3(.897,1.027,1.03),vec3(1.063,1.,.939),smoothstep(.155,.775,y));
	c=clamp((c-.19)*1.083+.196,vec3(.002,.008,.009),vec3(1.));
	float grain=(hash(FRAGCOORD.xy+floor(TIME*29.)*17.)-.5)*(.034+.04*f+.192*shock);
	c+=grain*(1.-.58*muted);
	c*=1.-(.73+f*.25)*smoothstep(.091,.478,r);
	c+=vec3(.131,.005,.0)*smoothstep(.044,.45,r)*fear*(.72+.28*sin(TIME*9.));
	c*=1.-menu*.92*(1.-smoothstep(.14,.67,uv.x));
	c*=1.-menu*.4*smoothstep(.41,.96,uv.y);
	c*=1.-quiet*.68;
	float slit=1.-smoothstep(.012,.023,abs(fract((uv.y-.5)*8.6)-.5)*.1);
	float open=slit*(1.-smoothstep(.14,.26,abs(q.y)))*(1.-smoothstep(.26,.39,abs(q.x)));
	c=mix(c,c*open+vec3(.007,.014,.013)*(1.-open),hidden);
	c*=1.-smoothstep(1.-blink,1.-blink+.094,abs(q.y)*1.94);
	COLOR=vec4(mix(c,vec3(.004,.007,.008),fade),1.);
}
