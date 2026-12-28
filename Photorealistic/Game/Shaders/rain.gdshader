shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
varying float dist;
varying float factor;
uniform float height=12.0;
uniform bool courtyard=false;
void vertex(){
	vec3 p=MODEL_MATRIX[3].xyz;
	float f=fract(sin(float(INSTANCE_ID)*19.413)*9345.25);
	float t=TIME*mix(.74,1.25,f);
	if(courtyard){
		vec2 origin=CAMERA_POSITION_WORLD.xz;
		p.xz=origin+mod(p.xz-origin+11.5,23.)-11.5;
	}
	p.y=mod(p.y-t*16.93,height)-1.0;
	p.x+=sin(p.y*.35+t)*.049-p.y*.102;
	p.z+=p.y*.052;
	vec3 dir=normalize(vec3(-.102,1.,.052));
	vec3 side=normalize(cross(dir,INV_VIEW_MATRIX[2].xyz));
	p+=dir*VERTEX.y*mix(.48,1.91,f)+side*VERTEX.x;
	VERTEX=(inverse(MODEL_MATRIX)*vec4(p,1.)).xyz;
	dist=distance(p,CAMERA_POSITION_WORLD);
	factor=.38+.62*f;
	if(courtyard){
		bool sheltered=(abs(p.x)<7.82 && p.z>20. && p.z<27.4) || (abs(p.x+28.)<7.63 && abs(p.z-111.)<2.11);
		bool canteen=abs(p.x+96.)<14.8 && (abs(p.z+35.)<12. || abs(p.z+2.)<12.);
		bool canopy=abs(p.x-44.)<14.5 && abs(p.z+56.)<16.;
		bool parking=(abs(p.x-156.4)<12.5 && p.z>-8. && p.z<76. && abs(mod(p.z+10.,22.)-11.)<9.)
			|| ((abs(p.x+79.)<4.1 || abs(p.x+277.)<4.1) && (abs(p.z-71.)<9. || abs(p.z-91.)<9.));
		if(((sheltered || canteen) && p.y<5.4) || (canopy && p.y<9.) || (parking && p.y<3.7))factor=0.;
	}
}
void fragment(){
	float line=(1.-abs(UV.x*2.-1.))*(1.-pow(abs(UV.y*2.-1.),1.2));
	ALBEDO=vec3(.46,.64,.75);
	ALPHA=line*factor*.265*smoothstep(.53,2.48,dist)*(1.-smoothstep(8.,20.,dist));
}
