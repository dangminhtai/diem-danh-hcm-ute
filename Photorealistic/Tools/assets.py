"""Cache a small, pinned set of CC0 scan textures from Poly Haven and OFL fonts."""
from pathlib import Path
from concurrent.futures import ThreadPoolExecutor
import hashlib, json, requests, time
root=Path(__file__).resolve().parents[1]
assets=root/'Game'/'Materials'
source=root/'Art'
headers={'User-Agent':'HCMUTE-Nightshift/1.0 (local student game assets)'}
names={
    'wall':'worn_cracked_plaster', 'damp':'worn_mossy_plasterwall',
    'tile':'dirty_tiles','cement':'concrete_floor_worn_02',
    'paint':'peeling_painted_wall', 'metal':'rusty_painted_metal',
    'oak':'wood_table_worn', 'brick':'red_brick_03', 'road':'asphalt_02',
    'pave':'concrete_pavement_02', 'ground':'forest_floor','bark':'bark_brown_02',
    'fabric':'denim_fabric', 'glass':'dirty_concrete',
    'plaster':'worn_plaster_wall', 'stucco':'white_plaster_rough_01', 'grit':'concrete_wall_007',
}
files={}
def get(url):
    for i in range(4):
        try:
            r=requests.get(url,headers=headers,timeout=45)
            r.raise_for_status()
            return r.content
        except Exception as e:
            if i==3: raise
            time.sleep(1.5+i)
def download(p):
    name,asset=p
    try:
        d=json.loads(get('https://api.polyhaven.com/files/'+asset))
        for k,suffix in [('Diffuse','diff'),('nor_gl','nor'),('arm','arm')]:
            if not k in d: continue
            sz='2k' if name in ['wall','tile','paint','road','pave','damp','oak'] and suffix!='arm' else '1k'
            info=d[k][sz]['jpg']
            dest=assets/f'{name}_{suffix}.jpg'
            if not dest.exists() or hashlib.md5(dest.read_bytes()).hexdigest()!=info['md5']:
                data=get(info['url'])
                if hashlib.md5(data).hexdigest()!=info['md5']:raise ValueError(info['url'])
                dest.write_bytes(data)
            files[dest.name]=info
        print(name,'OK',flush=True)
    except Exception as e:print(name,e,flush=True)
def font(p):
    family,name=p
    path=root/'Game'/'Typography'
    for file in (name,'OFL.txt'):
        dest=path/(file if file==name else family+'-OFL.txt')
        if not dest.exists():
            dest.write_bytes(get('https://raw.githubusercontent.com/google/fonts/main/ofl/'+family+'/'+requests.utils.quote(file)))
    print(family,'OK',flush=True)
if __name__=='__main__':
    with ThreadPoolExecutor(4) as pool:
        list(pool.map(download,names.items()))
        list(pool.map(font,[('bevietnampro','BeVietnamPro-Medium.ttf'),('bevietnampro','BeVietnamPro-Bold.ttf'),('oswald','Oswald[wght].ttf'),('literata','Literata[opsz,wght].ttf')]))
    (source/'materials.json').write_text(json.dumps(dict(sorted(files.items())),indent=2),encoding='utf8')
