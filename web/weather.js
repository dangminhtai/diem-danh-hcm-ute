import * as T from 'three'
import data from './field.json'

// One camera and one geometry pass, including in the split view.
const value = v => ({value:v})
export const split = value(1)
export const clock = value(0)
const width = value(1)
const nearest = value(Array.from({length:8},()=>new T.Vector4()))
const colors = value(Array.from({length:8},()=>new T.Vector3()))
const common = {split,clock,width,nearest,colors}
const rgb = hex=>new T.Color('#'+hex).convertLinearToSRGB()
const bulbs = data.light.map(([x,y,z,key,power,reach])=>({
  p:new T.Vector3(x,y,z),c:rgb(data.TINTS[key]||key),power,reach
}))
export function focus(camera,renderer){
  width.value=renderer.domElement.width
  const front=camera.getWorldDirection(new T.Vector3())
  for(const b of bulbs){
    const delta=b.p.clone().sub(camera.position)
    b.score=delta.length()-.56*delta.dot(front)-.27*b.reach
  }
  bulbs.sort((a,b)=>a.score-b.score)
  for(let i=0;i<8;i++){
    const {p,c,power,reach}=bulbs[i]
    nearest.value[i].set(p.x,p.y,p.z,reach)
    colors.value[i].set(c.r,c.g,c.b).multiplyScalar(power)
  }
}
const shared=`
uniform float split,width,clock;
bool dark(){return gl_FragCoord.x>=width*split;}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){
 vec2 i=floor(p),f=fract(p),u=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
`
export function sky(scene){
 const dome=new T.Mesh(new T.SphereGeometry(1750,32,16),new T.ShaderMaterial({
  depthWrite:false,side:T.BackSide,uniforms:common,
  vertexShader:`varying vec3 dir;
    void main(){dir=position;gl_Position=projectionMatrix*vec4(mat3(viewMatrix)*position,1.);}`,
  fragmentShader:shared+`varying vec3 dir;
    void main(){
      vec3 d=normalize(dir);
      float alt=max(.01,d.y);
      vec2 p=d.xz/(alt+.12)*1.23;
      float c=noise2(p)*.51+noise2(p*2.6)*.23+noise2(p*5.2)*.17+noise2(p*12.5)*.09;
      float disc=distance(d,normalize(vec3(.44,.6,-1.)));
      vec3 m=vec3(.35,.53,.69)*(.07+.24*smoothstep(.28,.69,c))*pow(max(0.,1.-disc),5.);
      vec3 storm=mix(vec3(.13,.19,.23),vec3(.026,.052,.102),pow(alt,.65))*(.22+c*1.11)+m;
      vec3 clear=mix(vec3(.91,.95,.99),vec3(.21,.56,.88),pow(alt,.55));
      clear=mix(clear,vec3(1.),smoothstep(.52,.79,c)*.68);
      vec3 backdrop=dark()?vec3(.055,.10,.14):vec3(.66,.78,.82);
      gl_FragColor=vec4(mix(backdrop,dark()?storm:clear,smoothstep(-.22,.02,d.y)),1.);
    }`
 }))
 dome.frustumCulled=false
 dome.renderOrder=-10
 scene.add(dome)
}
function atlas(roofs){
 const el=document.createElement('canvas')
 el.width=el.height=1536
 const ctx=el.getContext('2d')
 ctx.scale(1536/576,1536/576);ctx.translate(310,380)
 ctx.fillStyle='black';ctx.fillRect(-310,-380,576,576)
 if(roofs){
   ctx.fillStyle='white'
   for(const polygon of data.cover){
     ctx.beginPath()
     polygon.forEach(([x,z])=>ctx.lineTo(x,z))
     ctx.closePath();ctx.fill()
   }
 }else{
   ctx.globalCompositeOperation='lighter'
   for(const {p,c,power,reach} of bulbs){
     const radius=reach*.92
     const g=ctx.createRadialGradient(p.x,p.z,0,p.x,p.z,radius)
     const tint=c.clone().multiplyScalar(Math.min(1,power*.18)).getHexString(T.LinearSRGBColorSpace)
     g.addColorStop(0,'#'+tint);g.addColorStop(.55,'#'+tint+'45');g.addColorStop(1,'#0000')
     ctx.fillStyle=g;ctx.fillRect(p.x-radius,p.z-radius,radius*2,radius*2)
   }
 }
 const tex=new T.CanvasTexture(el);tex.flipY=false
 return tex
}
// A top-down mask softens the edge of Godot's rectangular base and
// approximates contact shadows from the actual footprints on mobile.
function groundMask(){
 const el=document.createElement('canvas')
 el.width=el.height=1536
 const ctx=el.getContext('2d')
 ctx.scale(1536/576,1536/576);ctx.translate(310,380)
 ctx.fillStyle='black';ctx.fillRect(-310,-380,576,576)
 function path(poly){
   ctx.beginPath();poly.forEach(([x,z])=>ctx.lineTo(x,z));ctx.closePath()
 }
 ctx.fillStyle='#f00';ctx.strokeStyle='#f00';ctx.lineWidth=48
 ctx.shadowColor='red';ctx.shadowBlur=36
 path(data.border);ctx.fill();ctx.stroke()
 ctx.globalCompositeOperation='lighter'
 ctx.shadowColor='#00ff00';ctx.shadowBlur=6;ctx.fillStyle='#00ff00'
 for(const [poly,type] of data.shapes){
   if(type==='park')continue
   path(poly);ctx.fill()
   ctx.save();ctx.translate(4,-3);ctx.globalAlpha=.6;path(poly);ctx.fill();ctx.restore()
 }
 for(const [kind,x,s,z] of data.prop){
   if(kind!=='tree')continue
   ctx.beginPath();ctx.arc(x+s*1.6,z-s,3.2*s,0,Math.PI*2);ctx.fill()
 }
 const tex=new T.CanvasTexture(el);tex.flipY=false
 return tex
}
const mask=value(groundMask())
const pools=value(atlas(false)),roofs=value(atlas(true))
const vertex=`
varying vec3 pos,norm;
varying vec2 coord;
void main(){
 mat4 m=modelMatrix;
 #ifdef USE_INSTANCING
   m=m*instanceMatrix;
 #endif
 pos=(m*vec4(position,1.)).xyz;
 norm=normalize(mat3(m)*normal);
 coord=uv;
 gl_Position=projectionMatrix*viewMatrix*vec4(pos,1.);
}`
const fragment=shared+`
uniform sampler2D surface,pools,mask;
uniform vec3 tint,nightTint,colors[8];
uniform vec4 nearest[8];
uniform float glow,scaleUV,desat,gain,wet;
uniform bool foliage,glass,ghost,signText,terrain;
varying vec3 pos,norm;
varying vec2 coord;
void main(){
 bool night=dark();
 if(ghost && !night)discard;
 vec3 ray=pos-cameraPosition;
 float dist=length(ray);
 vec4 base=texture2D(surface,coord*scaleUV);
 if(foliage && base.a<mix(.38,.075,smoothstep(12.,140.,dist)))discard;
 if(signText && (base.a<.36||dist>85.))discard;
 vec3 N=normalize(norm)*(gl_FrontFacing?1.:-1.);
 float l=dot(base.rgb,vec3(.24,.68,.08));
 vec3 albedo=mix(base.rgb,vec3(l),desat)*sqrt(gain)*(night?nightTint:tint);
 vec3 V=-normalize(ray);
 float sun=max(0.,dot(N,normalize(vec3(-.58,1.,.46))));
 float up=clamp(N.y,0.,1.);
 vec2 site=texture2D(mask,(pos.xz+vec2(310.,380.))/576.).rg;
 float ao=.78+.22*smoothstep(.0,2.5,pos.y)+.12*up;
 float high=max(0.,cameraPosition.y);
 if(pos.y<.35 && up>.7)ao*=1.-.31*site.g;
 vec3 col;
 if(!night){
   col=albedo*(vec3(.70,.76,.83)+vec3(.53,.46,.38)*sun)*ao;
   if(glass)col=mix(col,vec3(.67,.83,.9),.2+.36*pow(1.-abs(dot(N,V)),2.));
   if(glow>0.)col=mix(col,vec3(.70,.80,.82),.54);
   if(signText)col=albedo;
   col=mix(col,vec3(.84,.91,.96),1.-exp(-.00034*dist/(1.+high*.0015)));
 }else{
   vec3 lamps=texture2D(pools,(pos.xz+vec2(310.,380.))/576.).rgb;
   lamps*=1.-smoothstep(3.,13.,pos.y);
   vec3 light=vec3(.14,.205,.25)+vec3(.16,.19,.24)*sun+lamps*.54;
   vec3 reflection=vec3(0.);
   if(dist<60.){
     for(int i=0;i<8;i++){
       vec3 L=nearest[i].xyz-pos;
       float r=length(L);
       L/=max(.01,r);
       float fade=1.-smoothstep(.0,nearest[i].w,r);
       light+=colors[i]*fade*(.21+.79*max(0.,dot(N,L)))*1.25/(1.+r);
       if(wet>.4 && up>.7){
         float shine=max(0.,dot(reflect(-L,N),V));
         reflection+=colors[i]*fade*pow(shine,26.)*.26;
       }
     }
   }
   col=albedo*light*ao;
   if(wet>.4 && up>.7 && dist<95.){
     float water=noise2(pos.xz*2.)*.55+.45*noise2(pos.xz*vec2(9.,22.));
     col=col*(.68+.3*water)+wet*water*(reflection+vec3(.05,.085,.11)*pow(1.-abs(dot(N,V)),2.));
   }
   if(glass)col+=vec3(.02,.045,.05);
   if(glow>0.)col+=nightTint*min(1.3,glow*.45);
   if(signText)col=albedo*.84;
   if(ghost)col*=.73;
   float fog=1.-exp(-dist*.012/(1.+high*.018));
   col=mix(col,vec3(.115,.185,.235),fog*(glow>0.?.61:.92));
   float aerial=smoothstep(14.,160.,high);
   col+=aerial*(.36*albedo*vec3(.58,.79,1.)+.48*lamps);
   if(glow>.0)col+=.18*aerial;
 }
 if(terrain){
    vec3 horizon=night?vec3(.055,.10,.14):vec3(.66,.78,.82);
    col=mix(horizon,col,mix(1.,site.r,smoothstep(8.,55.,high)));
   }
   gl_FragColor=vec4(col,1.);
}`
const white=new T.DataTexture(new Uint8Array([255,255,255,255]),1,1)
white.needsUpdate=true
const textures={},cache=new Map()
export async function surfaces(url){
 const loader=new T.TextureLoader()
 await Promise.all('brick cement stucco road pave tile ground bark leaves metal paint oak glass'.split(' ').map(async name=>{
   const map=await loader.loadAsync(url(name+'.webp'))
   map.flipY=false;map.wrapS=map.wrapT=T.RepeatWrapping
   textures[name]=map
 }))
}
export function material(raw,fallback=new T.Color(.5,.5,.5),ghost=false,label=null,terrain=false){
 const key=data.ALIASES[raw]||(/^M_g\d$/.test(raw)?'glass':raw)
 const id=raw+ghost+terrain
 if(!label && cache.has(id))return cache.get(id)
 const [family,hex,gain,desat,wet,,,,repeat]=data.SCANS[key]||[]
 const nightTint=hex?rgb(hex):data.PAINT[key]?rgb(data.PAINT[key]):fallback.clone().convertLinearToSRGB()
 const tint=key==='glass'?new T.Color(.14,.39,.52):nightTint.clone()
 if(key==='canopy'){tint.setRGB(.89,.98,.83);nightTint.setRGB(.74,.87,.94)}
 const mat=new T.ShaderMaterial({vertexShader:vertex,fragmentShader:fragment,side:label?T.FrontSide:T.DoubleSide,
   uniforms:{...common,pools,mask,terrain:value(terrain),tint:value(tint),nightTint:value(nightTint),glow:value(data.GLOW[key]||0),
    surface:value(label||textures[key==='canopy'?'leaves':family]||white),
    scaleUV:value(repeat||1),desat:value(desat||0),gain:value(gain||1),wet:value(wet||0),
    foliage:value(key==='canopy'),glass:value(key==='glass'),ghost:value(ghost),signText:value(!!label)}
 })
 mat.name=raw
 if(!label)cache.set(id,mat)
 return mat
}
export function weather(scene){
 const drops=[]
 for(let i=0;i<2400;i++){
   const x=(Math.random()-.5)*23,y=Math.random()*12,z=(Math.random()-.5)*23
   drops.push(x,y,z,x,y,z)
 }
 const g=new T.BufferGeometry()
 g.setAttribute('position',new T.Float32BufferAttribute(drops,3))
 const shader=new T.ShaderMaterial({transparent:true,blending:T.AdditiveBlending,depthWrite:false,uniforms:{...common,roofs},
 vertexShader:`uniform float clock;uniform sampler2D roofs;varying float visibility;
 void main(){
   float f=fract(sin(floor(float(gl_VertexID)*.5)*19.413)*9345.25);
   vec3 p=position;
   p.xz=cameraPosition.xz+mod(p.xz-cameraPosition.xz+11.5,23.)-11.5;
   p.y=mod(p.y-clock*mix(.74,1.25,f)*16.93,12.)-1.;
   float end=mod(float(gl_VertexID),2.);
   p.y+=end*(.07+f*.32);p.xz+=vec2(-.102,.052)*p.y;
   float d=distance(p,cameraPosition);
   visibility=smoothstep(.65,2.5,d)*(1.-smoothstep(8.,15.,d))*(.035+.135*f)*(1.-end*.95);
   if(texture2D(roofs,(p.xz+vec2(310.,380.))/576.).r>.5)visibility=0.;
   gl_Position=projectionMatrix*viewMatrix*vec4(p,1.);
 }`,
 fragmentShader:shared+`varying float visibility;void main(){if(!dark())discard;gl_FragColor=vec4(.53,.74,.87,visibility);}`})
 const rain=new T.LineSegments(g,shader)
 rain.frustumCulled=false;scene.add(rain)
 const lamps=new T.BufferGeometry()
 lamps.setAttribute('position',new T.Float32BufferAttribute(bulbs.flatMap(b=>b.p.toArray()),3))
 lamps.setAttribute('color',new T.Float32BufferAttribute(bulbs.flatMap(b=>b.c.toArray()),3))
 const halos=new T.Points(lamps,new T.ShaderMaterial({transparent:true,blending:T.AdditiveBlending,depthWrite:false,uniforms:common,
 vertexShader:`attribute vec3 color; varying vec3 shade;
 void main(){vec4 p=modelViewMatrix*vec4(position,1.);gl_Position=projectionMatrix*p;
 gl_PointSize=clamp(1150./max(1.,-p.z),5.,164.);shade=color*(1.+smoothstep(45.,220.,cameraPosition.y));}`,
 fragmentShader:shared+`varying vec3 shade;void main(){
 if(!dark())discard;
 float d=length(gl_PointCoord-.5)*2.;
 gl_FragColor=vec4(shade,.23*exp(-d*d*4.)+.76*exp(-d*d*210.));}`}))
 scene.add(halos)
 return rain
}
