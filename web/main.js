import * as T from 'three'
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js'
const $=id=>document.getElementById(id)
const spots=[
 ['Toàn cảnh',[-197,363,400],[-13,2,-71],true],
 ['Cổng chính',[-28.85,1.8,128],[-28,4.22,111]],
 ['Tòa nhà trung tâm',[0,2.18,82],[0,21.87,14]],
 ['Quảng trường',[58,75,131],[0,12,6],true],
 ['Khu F',[87,18,-1],[103,14,-76]],
 ['Khu E',[-300,124,177],[-180,3,-6],true],
 ['Giảng đường',[-11.7,1.99,-135],[-16,1.92,-123.5]],
 ['Phố sinh viên',[-11,1.84,135],[-33,3.76,149]],
 ['Thư viện',[0,9,-113],[0,5,-167]],
 ['Mặt bằng',[0,575,-54],[0,0,-55],true]]
spots.forEach(([title],i)=>$('place').add(new Option(title,i)))
const canvas=document.querySelector('canvas'),scene=new T.Scene(),cam=new T.PerspectiveCamera(55,1,.08,2500)
let renderer,idx=0,yaw,pitch,distance,orbit,night=false,dirty=true,ready=false
const eye=new T.Vector3(),target=new T.Vector3(),dir=new T.Vector3()
const hemi=new T.HemisphereLight(),sun=new T.DirectionalLight(),red=new T.PointLight(0xff2913,0,70,1.4)
sun.position.set(-110,200,90)
scene.add(hemi,sun,red)
const points=new Float32Array(2250)
for(let i=0;i<points.length;i+=3){
 points[i]=Math.random()*74-37;points[i+1]=Math.random()*44-22;points[i+2]=Math.random()*74-37
}
const dust=new T.Points(new T.BufferGeometry().setAttribute('position',new T.BufferAttribute(points,3)),new T.PointsMaterial({color:0xff7040,size:.09,transparent:true,opacity:.8,depthWrite:false}))
scene.add(dust)
function mode(value){
 night=value
 document.body.classList.toggle('night',night)
 $('day').ariaPressed=String(!night);$('night').ariaPressed=String(night)
 hemi.color.set(night?0x91a9ef:0xeaf5ff);hemi.groundColor.set(night?0x401a35:0xffe8cd)
 hemi.intensity=night?.46:1.85
 sun.color.set(night?0xff5943:0xfff4df);sun.intensity=night?.54:2.05
 scene.fog=new T.FogExp2(night?0x371927:0xc3dff2,0)
 dust.visible=night;red.visible=night
 dirty=true
}
function select(i){
 idx=(i+spots.length)%spots.length
 $('place').value=idx;$('count').textContent=String(idx+1).padStart(2,'0')
 const [,a,b,o]=spots[idx]
 eye.fromArray(a);target.fromArray(b);orbit=!!o
 dir.subVectors(target,eye);distance=dir.length();dir.normalize()
 yaw=Math.atan2(dir.x,-dir.z);pitch=Math.asin(dir.y)
 cam.fov=orbit?(innerWidth<innerHeight?72:48):65
 updateView()
}
function updateView(){
 $('view').textContent=orbit?'Xoay 3D':'360°'
 dirty=true
}
function orient(){
 dir.set(Math.sin(yaw)*Math.cos(pitch),Math.sin(pitch),-Math.cos(yaw)*Math.cos(pitch))
 if(orbit)eye.copy(target).addScaledVector(dir,-distance)
 else target.copy(eye).addScaledVector(dir,distance)
 cam.position.copy(eye);cam.lookAt(target);cam.updateProjectionMatrix()
 const height=Math.max(0,eye.y)
 scene.fog.density=night?1.05/(105+height*2.3):.32/(350+height)
 red.position.copy(eye).addScaledVector(dir,Math.min(9,distance*.5));red.position.y+=2
 dust.position.copy(eye)
}
function zoom(v){
 if(orbit)distance=T.MathUtils.clamp(distance*v,3,1050)
 else cam.fov=T.MathUtils.clamp(cam.fov*v,18,105)
 dirty=true
}
$('view').onclick=()=>{orient();orbit=!orbit;if(orbit)pitch=Math.min(-.04,pitch);updateView()}
$('place').onchange=e=>select(+e.target.value)
$('prev').onclick=()=>select(idx-1);$('next').onclick=()=>select(idx+1)
$('reset').onclick=()=>select(idx)
$('plus').onclick=()=>zoom(.82);$('minus').onclick=()=>zoom(1.22)
$('day').onclick=()=>mode(false);$('night').onclick=()=>mode(true)
if(!document.fullscreenEnabled)$('full').style.display='none'
$('full').onclick=()=>document.fullscreenElement?document.exitFullscreen():document.documentElement.requestFullscreen()
const fingers=new Map()
function gap(){const [a,b]=fingers.values();return Math.hypot(a.x-b.x,a.y-b.y)}
canvas.onpointerdown=e=>{canvas.setPointerCapture(e.pointerId);fingers.set(e.pointerId,e)}
canvas.onlostpointercapture=canvas.onpointercancel=canvas.onpointerup=e=>fingers.delete(e.pointerId)
canvas.onpointermove=e=>{
 const last=fingers.get(e.pointerId);if(!last)return
 const old=fingers.size===2?gap():0
 fingers.set(e.pointerId,e)
 if(old){zoom(old/Math.max(1,gap()));return}
 const k=cam.fov*.022/innerHeight
 yaw-=(e.x-last.x)*k
 pitch=T.MathUtils.clamp(pitch+(e.y-last.y)*k,-1.569,orbit?-.015:1.569)
 dirty=true
}
canvas.onwheel=e=>{e.preventDefault();zoom(Math.exp(T.MathUtils.clamp(e.deltaY,-180,180)*.001)) }
function resize(){
 renderer.setSize(innerWidth,innerHeight);cam.aspect=innerWidth/innerHeight;dirty=true
}
const reduced=matchMedia('(prefers-reduced-motion: reduce)').matches
let lastFrame=0
function draw(t){
 requestAnimationFrame(draw)
 if(!ready||(!dirty&&(!night||reduced||t-lastFrame<50)))return
 if(dirty)orient()
 red.intensity=night?(reduced?18:20+7*Math.sin(t*.002)):0
 dust.rotation.y=t*.00005
 renderer.render(scene,cam)
 dirty=false;lastFrame=t
 $('loading').style.display='none'
}
async function start(){
 renderer=new T.WebGLRenderer({canvas,alpha:true,antialias:true})
 renderer.setPixelRatio(Math.min(devicePixelRatio,1.5))
 resize();window.addEventListener('resize',resize)
 select(0);mode(false)
 const blocks=await Promise.all(Array.from({length:6},async(_,i)=>{
  const r=await fetch('/mesh'+i+'.txt')
  if(!r.ok)throw Error('Mesh '+i)
  const a=atob(await r.text()),bytes=new Uint8Array(a.length)
  for(let j=0;j<a.length;j++)bytes[j]=a.charCodeAt(j)
  return bytes
 }))
 const data=await new Response(new Blob(blocks).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 $('loading').textContent='Đang dựng các tòa nhà…'
 const model=(await new GLTFLoader().parseAsync(data,'')).scene
 model.updateMatrixWorld(true)
 const groups=new Map()
 model.traverse(m=>{
   if(!m.isMesh)return
   const key=m.geometry.uuid+m.material.uuid
   if(!groups.has(key))groups.set(key,[])
   groups.get(key).push(m)
 })
 for(const meshes of groups.values()){
   const m=meshes[0]
   if(meshes.length===1){const obj=new T.Mesh(m.geometry,m.material);obj.applyMatrix4(m.matrixWorld);scene.add(obj)}
   else{
     const batch=new T.InstancedMesh(m.geometry,m.material,meshes.length)
     meshes.forEach((item,i)=>batch.setMatrixAt(i,item.matrixWorld))
     scene.add(batch)
   }
 }
 ready=true;draw(0)
}
start().catch(e=>{console.error(e);$('loading').textContent='Không tải được bản đồ. Kiểm tra mạng, bật WebGL 2 và tải lại trang.'})
