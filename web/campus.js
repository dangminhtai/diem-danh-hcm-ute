import * as T from 'three'
import {GLTFLoader} from 'three/addons/loaders/GLTFLoader.js'
import {MeshoptDecoder} from 'three/addons/libs/meshopt_decoder.module.js'
import data from './field.json'
import {material,surfaces} from './weather.js'

const url=file=>'/field/'+file+'?v='+data.revision
const loader=new GLTFLoader().setMeshoptDecoder(MeshoptDecoder)
let received=0
async function model(name,progress){
 const response=await fetch(url(name+'.txt'))
 if(!response.ok)throw Error(name+' HTTP '+response.status)
 const reader=response.body.getReader(),chunks=[]
 while(true){
  const {done,value}=await reader.read()
  if(done)break
  chunks.push(value);received+=value.length
  progress(received)
 }
 const raw=atob(await new Blob(chunks).text()),bytes=new Uint8Array(raw.length)
 for(let i=0;i<raw.length;i++)bytes[i]=raw.charCodeAt(i)
 const data=await new Response(new Blob([bytes]).stream().pipeThrough(new DecompressionStream('gzip'))).arrayBuffer()
 return (await loader.parseAsync(data,'')).scene
}
function coat(root,ghost=false){
 root.traverse(m=>{
   if(m.isMesh)m.material=material(m.material.name,m.material.color,ghost,null,m.name.startsWith("Terrain"))
 })
}
function addTrees(scene,tree){
 const trees=data.prop.filter(x=>x[0]==='tree')
 tree.updateMatrixWorld(true)
 tree.traverse(m=>{
  if(!m.isMesh)return
  const group=new T.InstancedMesh(m.geometry,m.material,trees.length)
  const mat=new T.Matrix4()
  trees.forEach(([,x,s,z,r],i)=>{
    mat.makeRotationY(r).scale(new T.Vector3(s,s,s)).setPosition(x,0,z)
    group.setMatrixAt(i,mat.multiply(m.matrixWorld))
  })
  group.name='RainTree';scene.add(group)
 })
}
function sign(scene,[text,x,y,z,size,key,yaw,pitch]){
 const el=document.createElement('canvas'),ctx=el.getContext('2d')
 const lines=text.split('\n')
 ctx.font='bold 48px Arial'
 el.width=Math.ceil(Math.max(...lines.map(line=>ctx.measureText(line).width)))+10
 el.height=60*lines.length
 ctx.font='bold 48px Arial';ctx.textAlign='center';ctx.textBaseline='middle'
 ctx.fillStyle='#'+(data.TINTS[key]||key)
 lines.forEach((line,i)=>ctx.fillText(line,el.width/2,i*60+31))
 const label=new T.Mesh(new T.PlaneGeometry(el.width*size/48,el.height*size/48),
   material('label',new T.Color(1,1,1),false,new T.CanvasTexture(el)))
 label.rotation.set(pitch,yaw,0,'YXZ');label.position.set(x,y,z);scene.add(label)
}
function furnishings(scene){
 function box(x,y,z,w,h,d,key){
  const m=new T.Mesh(new T.BoxGeometry(w,h,d),material(key))
  m.position.set(x,y,z);scene.add(m)
  return m
 }
 for(const entry of data.sign)sign(scene,entry)
 for(const [x,z,a,b] of data.directions){
  box(x,1,z,.11,2,.11,'iron');box(x,1.88,z,3.65,.93,.15,'file')
  box(x,2.38,z,3.69,.05,.22,'lampcold')
  sign(scene,[a+'\n'+b,x,1.88,z+.08,.207,'ivory',0,0])
  sign(scene,[a.replace('←  ','')+'  →\n←  '+b.replace('  →',''),x,1.88,z-.08,.207,'ivory',Math.PI,0])
 }
 for(let i=0;i<11;i++)box(7.2+Math.sin(i*1.66)*.8,.083,-150-i*.63,.21,.006,.297,'oldpaper').rotation.y=i*2.39
 for(const [i,text] of ['CƠM PHẦN','BÚN BÒ','NƯỚC UỐNG'].entries()){
  const x=-109.4+i*7
  box(x,2.76,-33.47,4.68,1.28,.1,'board')
  sign(scene,[text,x,3.01,-33.4,.26,'chalk',0,0])
  sign(scene,['ĐÃ ĐÓNG CỬA',x,2.55,-33.4,.16,'ivory',0,0])
 }
}
function apparition(rig){
 // Quantized nodes have a local offset. Insert the same joint transforms as presence.gd.
 function joint(name,parent,x,y,z){
   const part=rig.getObjectByName(name)
   const pivot=new T.Group()
   pivot.position.set(x,y,z);parent.add(pivot);pivot.add(part)
   return pivot
 }
 joint('Head',rig,0,1.895,.164).rotation.z=-.12
 for(const suffix of ['L','R']){
   const side=suffix==='L'?-1:1
   const arm=joint('Upper'+suffix,rig,side*.208,1.664,.016)
   joint('Lower'+suffix,arm,side*.103,-.486,.025)
 }
 rig.visible=false
 return eye=>{
   const p=Object.values(data.ghosts).find(([x,y,z])=>{
     const d=Math.hypot(eye.x-x,eye.z-z)
     return eye.y<8 && d>3 && d<24
   })
   rig.visible=!!p
   if(!p)return
   rig.position.fromArray(p)
   rig.rotation.y=Math.atan2(eye.x-p[0],eye.z-p[2])
 }
}
export async function loadCampus(scene,progress){
 const [campus,grounds,tree,rig]=await Promise.all([
  ...['Campus','Grounds','RainTree','Caller'].map(name=>model(name,progress)),surfaces(url)
 ])
 coat(campus);coat(grounds);coat(tree);coat(rig,true)
 scene.add(campus,grounds,rig)
 addTrees(scene,tree);furnishings(scene)
 return apparition(rig)
}
