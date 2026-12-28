"""Build a local-only contact index from the supplied tour. No audio or game textures."""
from pathlib import Path
import requests, json, re, concurrent.futures, shutil, html
base=Path(__file__).resolve().parents[2]
local=base/'360.hcmute.edu.vn/360hcmute.theaugust.net'
ref=base/'Rebuilt/refs'
ref.mkdir(exist_ok=True,parents=True)
host='https://360hcmute.theaugust.net/'
s=(local/'script_general.js').read_text('utf8')
photos=[]
for i,e in enumerate(re.split(r'{"class":"Panorama",',s)[1:]):
    pid=re.search(r'"id":"(panorama_\w+)"',e)[1]
    title=json.loads(re.search('"data":{[^{}]{0,300}?"label":(".*?")',e[:4000])[1])
    photos.append(dict(n=i,id=pid,title=title))
def fetch(task):
    i,f=task
    pid=photos[i]['id']
    url=f'media/{pid}_0/{f}/3/0_0.webp'
    path=ref/f'{i:03}_{f}.webp'
    if (local/url).is_file():
        shutil.copyfile(local/url,path)
        return (i,f,'local',url)
    if path.exists():return (i,f,'web',url)
    try:
        r=requests.get(host+url,timeout=14)
        if r.ok and r.content[8:12]==b'WEBP':
            path.write_bytes(r.content)
            return (i,f,'web',url)
    except requests.RequestException:pass
    return (i,f,'missing',url)
if __name__=='__main__':
    chosen=[8,79,53,111,23,11,15,38,21,103,133,3,12,22,27,34,37,39,46,62,70,73,92,99,101,110,115,132,134,49,106,43,117,88,1,6,65,95]
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        shots=list(pool.map(fetch,[(i,f) for i in chosen for f in ('dfrbl' if i==8 else 'frbl')]))
    out=['<!doctype html><meta charset="utf-8"><title>HCM-UTE • Đối chiếu thực địa</title><style>body{background:#111717;color:#cedbd8;max-width:1440px;margin:auto;padding:3%;font:16px system-ui}article{display:flex;gap:6px}a{color:#e7b589;display:block}article a{width:24%}img{width:100%}h2{margin:2.2em 0 .4em;font-size:18px}p{max-width:850px;line-height:1.6}</style><h1>HCM-UTE · Các góc đối chiếu</h1><p>Nguồn <a href="https://360.hcmute.edu.vn/">Tour 360° của trường</a>Chỉ dùng để đối chiếu hình khối. Các chữ f, r, b, l là bốn hướng của máy ảnh ở từng điểm, không phải phương địa lý. Nhấp vào ảnh để mở nguồn.</p>']
    for i in chosen:
        out.append(f'<h2 id="p{i}">{i:03}　{html.escape(photos[i]["title"])}</h2><article>')
        for n,f,origin,url in shots:
            if n!=i or origin=='missing':continue
            out.append(f'<a href="{host+url}"><img loading="lazy" src="{n:03}_{f}.webp">{f} · {origin}</a>')
        out.append('</article>')
    (ref/'tour.json').write_text(json.dumps(dict(index=photos,faces=shots),ensure_ascii=False,indent=1),'utf8')
    (ref/'index.html').write_text(''.join(out),'utf8')
    from collections import Counter
    print(Counter(row[2] for row in shots))

    # Optional visual guides for the Blender cameras and the comparison page.
    plates={
        'sky.png':'https://images2.thanhnien.vn/528068263637045248/2024/5/20/dji0020-17162164717411201814899.png',
        'entry.jpg':'https://images2.thanhnien.vn/528068263637045248/2026/1/14/img9144-1768375170672172888142.jpg',
        'sky.webp':'https://vr360.com.vn/uploads/product/ao91986t-1515-dai-hoc-su-pham-ky-thuat-tp-ho-chi-minh.webp',
        'map_large.jpg':'https://media.tapchixaydung.vn/mediav2/upload/userfiles2021/images/phanthuha01/son_hinh1_19112025093334_165.jpg'
    }
    for filename,uri in plates.items():
        path=ref/filename
        if path.exists():continue
        response=requests.get(uri,timeout=24)
        response.raise_for_status()
        if not response.headers.get('Content-Type','').startswith('image/'):raise ValueError(uri)
        path.write_bytes(response.content)
    shutil.copyfile(Path(__file__).with_name('review.html'),ref.parent/'Doi-chieu.html')
