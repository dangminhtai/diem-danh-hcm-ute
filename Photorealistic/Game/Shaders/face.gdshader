shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D pores: source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D creases: hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 p;
float s2(vec2 q) { return dot(q,q); }
float fall(vec2 a) { return exp(-s2(a)); }
float hash(vec2 p0) {
	vec3 t = fract(vec3(p0.xyx)*vec3(.2212,.1931,.1736));
	t+=dot(t,t.yzx+8.23);
	return fract((t.x+t.y)*t.z);
}
float fb(vec2 a){
	vec2 f=fract(a);
	f=f*f*(3.0-2.0*f);
	vec2 i=floor(a);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void vertex(){p=VERTEX;}
void fragment(){
	vec2 v=p.xy;
	float x=abs(p.x);
	float y=p.y;
	float side=2.*smoothstep(-.029,.029,p.x)-1.;
	float front=smoothstep(.006,.097,p.z);
	float noise=.52*fb(v*23.)+.29*fb(v*83.)+.19*fb(v*191.);
	float grain=texture(pores,v*1.48+.53).r;
	float pits=fb(v*143.)*.54+fb(v*502.)*.46;
	vec3 skin=vec3(.297,.259,.19)*(.44+.34*grain+.69*noise+.26*pits);
	float grime=smoothstep(.49,.78,.54*noise+.46*pits);
	skin*=1.-vec3(.33,.53,.61)*grime;
	// Pallor and bruising along the cheekbones, temples and hollows.
	float gaunt=fall((vec2(x,y)-vec2(.081,.067))/vec2(.024,.04));
	float temple=fall((vec2(x,y)-vec2(.102,.19))/vec2(.024,.055));
	float jaw=fall((vec2(x,y)-vec2(.042,-.018))/vec2(.03,.021));
	skin*=1.-.46*gaunt-.61*temple-.38*jaw;
	skin=mix(skin,skin*vec3(.53,.66,.71),.32+.31*fb(v*68.));
	float eye_y=y-.147-.08*(x-.05)-.0023*side;
	vec2 socket=vec2((x-.051)/.038,eye_y/.025);
	float bruise=fall(socket*.79);
	skin=mix(skin,vec3(.041,.018,.016),smoothstep(.086,.67,bruise+noise*.13)*front*.97);
	vec2 lids=vec2((x-.051)/.029,eye_y/.0104);
	float aperture=1.-smoothstep(.83,1.19,length(lids)+.34*pow(abs(lids.x),.7)*abs(lids.y));
	float crease=1.-smoothstep(.0,.0026,abs(eye_y-.026+(x-.05)*(x-.05)*6.9984));
	skin*=1.-.43*crease*fall(vec2(socket.x,0.))*front;
	float drips=0.;
	for(int i=0;i<5;i++){
		float seed=float(i)+side*.32;
		float line=.032+.008*float(i)+.0033*sin(y*(83.+seed*9.1)+seed*11.8)+.006*(.13-y)*11.+.0021*fb(v*141.);
		float ly=.049+.044*hash(vec2(seed,.71));
		float w=(.00064+.0019*hash(vec2(seed,1.71)))*(.32+1.19*fb(v*123.));
		float run=(1.-smoothstep(w*.12,w*1.69,abs(x-line)))*smoothstep(ly-.015,ly+.01,y)*(1.-smoothstep(.13,.146,y));
		drips=max(drips,run);
	}
	skin=mix(skin,vec3(.031,.009,.008),front*drips*(.48+.46*noise));
	float nostrils=fall(vec2((x-.012)/.0052,(y-.0892)/.0038));
	skin*=1.-.97*nostrils*front;
	float dy=(y-.029-.004*side)/.059;
	float dx=(p.x+.003*sin(48.*y))/.037;
	float opening=length(vec2(dx*(1.0+.065*dy),dy))+.136*(noise-.5);
	float cracked=fb(v*147.)*fb(v*62.);
	float lipstick=1.-smoothstep(.987,1.075+.41*cracked,opening);
	skin=mix(skin,vec3(.058,.008,.007)*(.44+noise),lipstick*smoothstep(.001,.072,p.z));
	skin=mix(skin,vec3(.0014,.0008,.0013),(1.-smoothstep(.845,.99,opening))*smoothstep(-.019,.043,p.z));
	float tear=1.-smoothstep(.0002,.0004+.0036*pits*noise,abs(y-(.047+.57*(x-.034)+.0024*sin(x*195.)+.004*fb(v*132.))));
	skin=mix(skin,vec3(.025,.003,.005),tear*front*smoothstep(.028,.036,x)*(1.-smoothstep(.068,.096,x)));
	// One pinprick reflection is all that remains in each socket.
	float iris=length(vec2((x-.048+.001*side)/.0064,(eye_y+.0004)/.0068));
	vec3 eye=mix(vec3(.0012,.0011,.0018),vec3(.224,.226,.171),1.-smoothstep(.39,.98,iris));
	eye*=.15+.85*smoothstep(.18,.32,iris);
	float glint=fall(vec2((x-.0469)/.0015,(eye_y-.0012)/.0018));
	ALBEDO=mix(skin,eye,aperture*front);
	EMISSION=(glint*.8+.052*(1.-smoothstep(.66,1.1,iris)))*vec3(.92,.96,.87)*front;
	ROUGHNESS=mix(.74,.25,max(aperture,.81*drips));
	SPECULAR=.16;
	NORMAL_MAP=texture(creases,v*1.74+.24).rgb;
	NORMAL_MAP_DEPTH=.62;
	if(!FRONT_FACING){NORMAL=-NORMAL;}
}
