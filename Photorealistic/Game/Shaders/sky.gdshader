shader_type sky;
uniform vec3 storm : source_color = vec3(.13,.19,.23);
uniform vec3 zenith : source_color = vec3(.026,.052,.102);
float h(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){
	vec2 i=floor(p),u=fract(p);u=u*u*(3.-2.*u);
	return mix(mix(h(i),h(i+vec2(1,0)),u.x),mix(h(i+vec2(0,1)),h(i+1.),u.x),u.y);
}
void sky(){
	vec3 d=normalize(EYEDIR);
	float alt=max(.01,d.y);
	vec2 p=d.xz/(alt+.12);
	p*=1.23;
	float c=n(p)*.51+n(p*2.6)*.23+n(p*5.2)*.17+n(p*12.5)*.09;
	float disc=distance(d,normalize(vec3(.44,.6,-1.)));
	vec3 m=vec3(.35,.53,.69)*(.07+.24*smoothstep(.28,.69,c))*pow(max(0.,1.-disc),5.);
	COLOR=mix(storm,zenith,pow(alt,.65))*(.22+c*1.11)+m;
}
