"""Fetch a small selection of CC0 game props and a leaf atlas from Poly Haven."""
from assets import get, root, source, assets
import json, hashlib
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
pdir=root/'Game'/'Props'
pdir.mkdir(exist_ok=True)
props=['boombox','wheelchair_01','fern_02','trashbag','fire_alarm','vintage_flashlight','cardboard_box_01','desk_lamp_arm_01','SchoolChair_01','korean_fire_extinguisher_01','power_box_01']
files={}
def verified(path,info):
    path=path.resolve()
    assert path.is_relative_to(root/'Game')
    path.parent.mkdir(exist_ok=True,parents=True)
    md5=info['md5']
    files[path.relative_to(root).as_posix()]={'url':info['url'],'md5':md5,'bytes':info['size']}
    if not path.exists() or hashlib.md5(path.read_bytes()).hexdigest()!=md5:
        data=get(info['url'])
        if hashlib.md5(data).hexdigest()!=md5:raise ValueError(path)
        path.write_bytes(data)
def download(name):
    try:
        data=json.loads(get('https://api.polyhaven.com/files/'+name))
        if name=='jacaranda_tree':
            for kind in ['leaves_alpha','leaves_diff','leaves_nor_gl']:
                info=data[kind]['1k']['jpg']
                verified(assets/(kind+'.jpg'),info)
            return
        if name=='fern_02':
            verified(assets/'fern_alpha.jpg',data['Alpha']['1k']['jpg'])
        gl=data['gltf']['1k']['gltf']
        folder=pdir/name
        total=sum(x['size'] for x in gl['include'].values())
        if total>36000000:raise ValueError(total)
        for key,info in gl['include'].items():verified(folder/key,info)
        f=folder/(name+'.gltf')
        verified(f,gl)
        j=json.loads(f.read_bytes())
        print(name,len(j.get('nodes',[])),total,[n.get('name') for n in j.get('nodes',[])[:10]],flush=True)
    except Exception as e:print('Failed',name,e,flush=True)
if __name__=='__main__':
    with ThreadPoolExecutor(4) as pool:list(pool.map(download,['jacaranda_tree']+props))
    (source/'details.json').write_text(json.dumps(dict(sorted(files.items())),indent=2),encoding='utf8')
