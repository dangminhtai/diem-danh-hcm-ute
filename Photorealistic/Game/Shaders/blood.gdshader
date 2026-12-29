shader_type spatial;
render_mode cull_disabled, depth_draw_never, diffuse_burley, specular_schlick_ggx;
uniform int pattern = 0;
uniform float offset = 0.;
float hash(vec2 p) {
	vec3 x = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	x += dot(x,x.yzx+33.33);
	return fract((x.x+x.y)*x.z);
}
float noise(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float spot(vec2 p,vec2 c,vec2 w) {
	return 1.-length((p-c)/w);
}
float palm(vec2 p) {
	p.x+=.18*(p.y-.5);
	float v=spot(p,vec2(.51,.55),vec2(.224,.135));
	v=max(v,spot(p,vec2(.526,.668),vec2(.185,.105)));
	v=max(v,spot(p,vec2(.25,.525),vec2(.107,.096)));
	v=max(v,spot(p,vec2(.151,.452),vec2(.063,.056)));
	for(int i=0;i<4;i++){
		float n=float(i);
		float d=.147+.034*abs(n-1.)+.026*step(2.5,n);
		float x=.314+n*.124;
		vec2 t=p+vec2((n-1.54)*.19*(p.y-.37),0.);
		v=max(v,spot(t,vec2(x,d),vec2(.047,.053)));
		v=max(v,spot(t,vec2(x,.239+d*.36),vec2(.043,.12-d*.093)));
	}
	return v;
}
void fragment(){
	vec2 p=UV;
	vec2 q=p+offset;
	float n=noise(q*35.)*.28+noise(q*11.)*.43+noise(q*98.)*.173+noise(q*4.)*.54;
	float ink=0.;
	if(pattern==0){
		ink=.92-length((p-.5)*2.53)+(n-.716)*.83;
	}else if(pattern==1){
		float a=p.y*.57+.32+.045*sin(p.x*12.);
		ink=.88-length(vec2((p.x-.48)*2.75,(p.y-a)*4.3))+.43*noise(vec2(q.x*14.,q.y*177.))+(n-1.)*.957;
	}else if(pattern==2){
		ink=palm(p)+(n-.88)*.85;
		ink=max(ink,.613-p.y*.78-abs(p.x-.61)*106.+noise(q*35.)*.119);
	}else if(pattern==3){
		float x=p.x+.002*sin(p.y*31.);
		float stream=noise(vec2(x*96.+offset,2.9));
		float y=.29+(noise(q*9.)-.5)*.18;
		ink=max(.25-abs(p.y-y)*3.+(n-.77)*.83, min(p.y-y+.02, .165+pow(stream,6.)*.91-p.y)*5.);
	}else if(pattern==5){
		float side=step(.5,p.x);
		vec2 k=vec2(p.x-.32-.36*side,p.y+.104*side);
		ink=max(spot(k,vec2(0.,.36),vec2(.085,.152)),spot(k,vec2(.01,.661),vec2(.064,.108)))+(n-.87)*.68;
	}else{
		vec2 k=vec2(p.x-.5,p.y*4.);
		float side=mod(floor(k.y),2.)*2.-1.;
		k.x+=side*.138+.054*sin(k.y*4.);
		k.y=fract(k.y);
		ink=max(spot(k,vec2(.0,.26),vec2(.113,.19)),spot(k,vec2(.01,.58),vec2(.081,.12)))+(n-.92)*1.39;
	}
	vec2 grid=q*vec2(43.,34.);
	float dot_size=hash(floor(grid));
	float spray=step(.929,dot_size)*step(length(fract(grid)-.5),.16*hash(floor(grid)+4.));
	float alpha=max(smoothstep(-.049,.061,ink),spray);
	float edge=min(min(p.x,1.-p.x),min(p.y,1.-p.y));
	ALPHA=alpha*smoothstep(.0,.069,edge)*.93;
	ALBEDO=mix(vec3(.045,.0013,.0022),vec3(.318,.009,.004),clamp(n*.88-ink*.45,0.,1.));
	ROUGHNESS=.157+.214*n;
	if(pattern==5){
		ALBEDO=vec3(.045,.089,.088);
		ROUGHNESS=.056;
	}
	SPECULAR=.71;
	NORMAL_MAP=normalize(vec3(.09*(noise(q*127.)-.5),.12*(noise(q*63.)-.5),1.))*.5+.5;
}
