"""Synchronize the Three.js viewer with Godot's outdoor scene and its QA cameras."""
from pathlib import Path
import json, base64, re, gzip, os, subprocess, tempfile, shutil, hashlib

ROOT = Path(__file__).resolve().parents[1]
GAME = ROOT / 'Photorealistic/Game'
OUT = ROOT / 'web/public/field'
OUT.mkdir(exist_ok=True)
files = {}

def source(name):
    p = GAME / name
    files[name] = hashlib.sha256(p.read_bytes()).hexdigest()
    return p

def script(name):
    return source('Scripts/'+name+'.gd').read_text('utf8')

def vec(s):
    return list(map(float, s.split(',')))

def table(name):
    block = re.search(r'const '+name+r' = (\{.*?\})', finishes,re.S)[1]
    return json.loads(re.sub(r',\s*}', '}', block).replace(':.',':0.').replace(',.',',0.'))

finishes = script('finishes')
data = {k:table(k) for k in ['TINTS','PAINT','GLOW','SCANS','ALIASES']}
for key in ('prop','light','sign'):
    data[key]=[]
for name in ['Campus','Grounds']:
    part=json.loads(source('Models/'+name+'.json').read_bytes())
    for key in ('prop','light','sign'):
        data[key].extend(part[key])
for name in ('cover','border','shapes'):
    data[name]=part[name]
data['places']=[]
campus=script('campus')
for name,label,xz,aim in re.findall(r'\["([^"]+)","([^"]+)",Vector2\(([^)]+)\),Vector2\(([^)]+)\)',campus):
    x,z=vec(xz)
    i=len(data['places'])
    if i>=2:data['light'].append([x,4.7,z,'warm' if i%2 else 'moon',4.6,13])
    data['places'].append([name,[x,1.68,z],vec(aim)])
data['directions']=[]
for x,z,a,b in re.findall(r'\[(-?\d+),(-?\d+),"([^"]+)","([^"]+)"\]',campus):
    x,z=int(x),int(z)
    data['directions'].append([x,z,a,b])
    data['light'].append([x,2.6,z,'teal',1.8,6])
data['views']={}
for name,pos,aim in re.findall(r'\["(\w+)",Vector3\(([^)]+)\),Vector3\(([^)]+)\)\]',script('tests')):
    eye=vec(pos)
    eye[1]+=1.645
    data['views'][name]=[eye,vec(aim)]
data['ghosts']={}
events=script('haunting').split('const SCENES = {')[1].split('}')[0]
for name,pos,ghost in re.findall(r'"(\w+)":\[Vector3\(([^)]+)\),[^\n]*?,(null|Vector3\([^)]+\))\]',events):
    x,_,z=vec(pos)
    if ghost!='null':data['ghosts'][name]=vec(ghost[8:-1])
    if name!='field':
        data['light'].append([x,2.76 if name=='carpark' else 3.65,z,'red' if name in ('clinic','carpark','workshop','dorm') else 'sick',3.9,8.4])
assert len(data['places'])==20 and len(data['ghosts'])==6 and len(data['directions'])==14
assert all(k in data['views'] for k in ('Gate','Tower','F1','E1','Library'))
data['version']=re.search(r'config/version="([^"]+)"',source('project.godot').read_text('utf8'))[1]
cli=os.environ.get('GLTF_TRANSFORM')
cmd=[cli] if cli else [shutil.which('npx'),'--yes','@gltf-transform/cli@4.5.1']
with tempfile.TemporaryDirectory() as tmp:
    for name in ['Campus','Grounds','RainTree','Caller']:
        src=source('Models/'+name+'.glb')
        path=Path(tmp)/(name+'.glb')
        subprocess.run(cmd+['meshopt',str(src),str(path),'--quantize-position','16'],check=True)
        payload=base64.b64encode(gzip.compress(path.read_bytes(),compresslevel=7,mtime=0))
        (OUT/(name+'.txt')).write_bytes(payload)
        print(name,len(payload))
# Encode the game's repeating surface maps at web resolution.
for key in ('brick','cement','stucco','road','pave','tile','ground','bark','leaves','metal','paint','oak','glass'):
    src=source('Materials/'+key+'_diff.jpg')
    args=['magick',str(src)]
    if key=='leaves':
        args.extend([str(source('Materials/leaves_alpha.jpg')),'-compose','CopyOpacity','-composite'])
    subprocess.run(args+['-resize','512x512>','-quality','78',str(OUT/(key+'.webp'))],check=True)
icon=source('Mark.svg')
shutil.copyfile(icon,OUT.parent/'favicon.svg')
subprocess.run(['magick','-background','none',str(icon),'-define','icon:auto-resize=64,48,32,16',str(OUT.parent/'favicon.ico')],check=True)
data['revision']=hashlib.sha256(json.dumps(files,sort_keys=True).encode()).hexdigest()[:12]
(ROOT/'web/field.json').write_text(json.dumps(data,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf8')
(ROOT/'web/game-inputs.json').write_text(json.dumps(files,indent=2,sort_keys=True)+'\n',encoding='utf8')
