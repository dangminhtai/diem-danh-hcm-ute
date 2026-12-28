import * as T from 'three'
import data from './field.json'
import {loadCampus} from './campus.js'
import {focus,sky,weather,clock,split} from './weather.js'

const $=id=>document.getElementById(id)
const views=data.views
const qa=['Gate','Tower',null,null,'Library',null,null,null,'E1','Round','Canteen','GateE','F1',null,null,'G1','Bikes','GateB',null,null]
const framed={
 2:[[28,24,-18],[-6,4,-59]],3:[[25,23,-104],[4,1,-134]],
 5:[[74,21,-248],[43,4,-272]],6:[[-84,24,-210],[-48,5,-239]],
 7:[[-87,23,-109],[-48,4,-137]],13:[[82,17,-114],[107,3,-141]],
 19:[[38,2,-287],[28,1.7,-299]]
}
const spots=[
 ['Toàn cảnh',[-232,450,580],[-24,0,-44],true],
 ...data.places.map(([name,eye,[x,z]],i)=>[name,...(framed[i]||views[qa[i]]||[eye,[x,3,z]])]),
 ['Sảnh A2 – A3',...views.Atrium],
 ['Quảng trường',...views.Court],
 ['Khu tự học',...views.Study],
 ['Phố sinh viên',[-11,1.84,151],[-33,3.76,165]],
 ['Mặt bằng',[-24,795,-43],[-24,0,-44],true]]
spots.forEach(([title],i)=>$('place').add(new Option(title,i)))
const canvas=document.querySelector('canvas'),scene=new T.Scene(),cam=new T.PerspectiveCamera(55,1,.08,2500)
let renderer,idx=0,yaw,pitch,distance,orbit,night=false,dirty=true,ready=false
const eye=new T.Vector3(),target=new T.Vector3(),dir=new T.Vector3()
let rain,showGhost
function mode(name){
 night=name!=='day'
 document.body.dataset.mode=name
 document.body.classList.toggle('night',night)
 for(const id of ['day','night','compare'])$(id).ariaPressed=String(id===name)
 split.value=name==='compare'?Number($('divider').value)/100:night?0:1
 dirty=true
}
$('divider').oninput=()=>{
 document.body.style.setProperty('--cut',$('divider').value+'%')
 mode('compare')
}
$('compare').onclick=()=>mode('compare')
$('version').textContent='Điểm Danh · v'+data.version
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
 cam.near=Math.max(.08,eye.y-95);cam.position.copy(eye);cam.lookAt(target);cam.updateProjectionMatrix()
 focus(cam,renderer)
 showGhost?.(eye)
 rain.visible=night && eye.y<13 && !reduced
}
function zoom(v){
 if(orbit)distance=T.MathUtils.clamp(distance*v,3,1050)
 else cam.fov=T.MathUtils.clamp(cam.fov*v,18,105)
 dirty=true
}
$('overview').onclick=()=>select(0)
$('view').onclick=()=>{orient();orbit=!orbit;if(orbit)pitch=Math.min(-.04,pitch);updateView()}
$('place').onchange=e=>select(+e.target.value)
$('prev').onclick=()=>select(idx-1);$('next').onclick=()=>select(idx+1)
$('reset').onclick=()=>select(idx)
$('plus').onclick=()=>zoom(.82);$('minus').onclick=()=>zoom(1.22)
$('day').onclick=()=>mode('day');$('night').onclick=()=>mode('night')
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
 if(!ready||(!dirty&&(!rain.visible||t-lastFrame<50)))return
 if(dirty)orient()
 clock.value=t/1000
 renderer.render(scene,cam)
 dirty=false;lastFrame=t
 $('loading').style.display='none'
}
async function start(){
 renderer=new T.WebGLRenderer({canvas,antialias:true})
 renderer.setPixelRatio(Math.min(devicePixelRatio,1.5))
 resize();window.addEventListener('resize',resize)
 sky(scene);rain=weather(scene)
 select(1);mode('compare')
 showGhost=await loadCampus(scene,n=>{
   $('loading').textContent=n>6264000?'Đang dựng cảnh 3D…':'Đang tải bản đồ · '+(n/1e6).toFixed(1)+' MB'
 })
 ready=true;draw(0)
}
start().catch(e=>{console.error(e);$('loading').textContent='Không tải được bản đồ. Kiểm tra mạng, bật WebGL 2 và tải lại trang.'})
