shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float gain = 1.0;
uniform float desat = 0.36;
uniform float wetness = 0.0;
uniform float rough = 0.9;
uniform float bump = 0.82;
uniform float steel = 0.0;
uniform float tiling = 1.0;
uniform bool project_uv = false;
uniform bool age = false;
uniform bool storm = false;
varying vec3 world;
varying vec3 wn;

float hash21(vec2 x){
	vec3 p = fract(vec3(x.xyx) * vec3(0.1031,0.103,0.0973));
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
float noise2(vec2 p){
	vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1)),f.x),f.y);
}
vec2 ripple(vec2 p,float t) {
	vec2 g=floor(p);
	float h=hash21(g);
	vec2 d=fract(p)-0.23-vec2(h,hash21(g+43.7))*.54;
	float f=fract(h*113.4+t*1.34);
	float l=length(d);
	float wave=l-f*.38;
	float k=(1.-smoothstep(.0,.047,abs(wave)))*(1.-smoothstep(.08,.26,l))*(1.-f);
	return d/max(.001,l)*k*sin(wave*94.)*step(.48,h);
}
// Extend reflections from the avenue lamps when their source leaves the screen.
vec3 avenue_light(vec3 p,vec3 ray,float sheen){
	if(sheen<.04 || ray.y<.024 || p.z<26. || p.z>98. || abs(p.x)>14.)return vec3(0.);
	vec2 high=p.xz+ray.xz*((5.12-p.y)/ray.y);
	float row=clamp(round((high.y-61.)/15.),0.,2.);
	vec2 high_d=vec2(abs(high.x)-5.96,high.y-61.-row*15.);
	float high_k=exp(-dot(high_d,high_d)*.264)*.34;
	vec2 near_p=p.xz+ray.xz*((.84-p.y)/ray.y);
	float z=near_p.y;
	float bell=z>88.?94.:(z>75.5?82.:(z>62.5?69.:(z>50.?56.:(z>38.?44.:32.))));
	vec2 delta=vec2(abs(near_p.x)-(bell>55.?4.44:6.44),z-bell);
	float near_k=.54*exp(-dot(delta,delta)*5.82);
	vec3 warm=vec3(1.,.54,.23);
	vec3 cold=vec3(.31,.61,1.);
	vec3 far_tint=((high.x<0.)==(row>.5))?warm:cold;
	return sheen*(high_k*far_tint+near_k*(near_p.x<0.?warm:cold));
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec2 uv=UV*tiling;
	if(project_uv){
		vec3 face=abs(wn);
		bool floor_face=face.y>=max(face.x,face.z);
		bool side_face=face.x>face.z;
		vec3 axis=(!floor_face && side_face)?vec3(0.,0.,1.):vec3(1.,0.,0.);
		vec3 across=normalize(cross(wn,axis));
		vec3 along=cross(across,wn);
		uv=vec2(dot(world,along),dot(world,across))*tiling;
		TANGENT=normalize(mat3(VIEW_MATRIX)*along);
		BINORMAL=normalize(mat3(VIEW_MATRIX)*across);
	}
	vec3 al=texture(base_map,uv).rgb;
	vec3 orm=texture(orm_map,uv).rgb;
	vec3 n=texture(normal_map_tex,uv).rgb;
	float l=dot(al,vec3(.24,.68,.08));
	al=mix(al,vec3(l),desat)*gain*tint;
	vec2 q=world.xz+world.y*vec2(.74,.31);
	float breakup=noise2(q*.51)*.62+noise2(q*2.13)*.26+noise2(q*5.41)*.12;
	float ao=mix(.77,1.,orm.r);
	if(age){
		float s=world.x+world.z;
		float drip=noise2(vec2(s*12.,world.y*.66));
		float line=noise2(vec2(s*2.04,world.y*.53));
		float grime=1.-smoothstep(.04,.31+line*line*.63+drip*.105,world.y);
		float upper=smoothstep(2.97,3.64,world.y)*(1.-smoothstep(3.63,4.0,world.y));
		al*=1.-grime*.6-upper*.23;
		al*=mix(vec3(.52,.56,.43),vec3(1.09),smoothstep(.08,.46,line*.46+drip*.26+breakup*.28));
		ao*=1.-.31*grime;
	}
	float wet=wetness*smoothstep(.29,.67,breakup+.136*orm.r-.094*orm.g);
	vec3 glint=vec3(0.);
	if(storm && wn.y>.63) {
		float falloff=1.-smoothstep(5.,22.,length(VERTEX));
		if(falloff>.001){
			vec2 drops=ripple(world.xz*2.85,TIME)+.5*ripple(world.zx*4.4+7.62,TIME*1.17);
			n.xy+=drops*.27*falloff;
		}
		vec3 ray=reflect(normalize(world-CAMERA_POSITION_WORLD),normalize(vec3((n.x-.5)*.196,1.,(n.y-.5)*.196)));
		glint=avenue_light(world,ray,wet*wet);
	}
	ALBEDO=al*(.79+.32*breakup)*(1.-.29*wet);
	EMISSION=glint;
	ROUGHNESS=clamp(mix(max(.24,orm.g)*rough,.067,wet),.052,.99);
	METALLIC=steel;
	SPECULAR=.37+.19*wet;
	AO=ao;
	AO_LIGHT_AFFECT=.64;
	NORMAL_MAP=n;
	NORMAL_MAP_DEPTH=bump*(1.-wet*.68);
	if (!FRONT_FACING){ NORMAL=-NORMAL; }
}
