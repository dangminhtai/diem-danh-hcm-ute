"""Check the assets used by the game and relate the binary to the release test record."""
from pathlib import Path
import json,hashlib,struct,sys,os
import soundfile as sf
import numpy as np
base=Path(__file__).resolve().parents[1]
def data(file):return json.loads((base/file).read_bytes())
def digest(p,alg='sha256'):
    with p.open('rb') as stream:
        return hashlib.file_digest(stream,alg).hexdigest()
def main():
    binary=Path(os.environ.get('DIEMDANH_OUT',base/'Build'/'DiemDanh.exe')).resolve()
    output=base/'QA'/'files.json'
    report={}
    with binary.open('rb') as exe:
        assert exe.read(2)==b'MZ'
        exe.seek(60)
        offset=struct.unpack('<I',exe.read(4))[0]
        exe.seek(offset)
        assert exe.read(6)==b'PE\0\0d\x86'
    report['file']=binary.name
    report['platform']='Windows x86_64'
    report['sha256']=digest(binary)
    report['bytes']=binary.stat().st_size
    qa=base/'QA'/'release'/'verification.json'
    if qa.exists():
        record=json.loads(qa.read_bytes())
        assert record['standalone_copy'] and record['sha256']==report['sha256']
        report['release_tested_copy']=True
    sources=[(f'Game/Materials/{k}',v) for k,v in data('Art/materials.json').items()]
    sources+=list(data('Art/details.json').items())
    for name,row in sources:
        f=base/name
        assert f.is_file() and f.stat().st_size==row.get('size',row.get('bytes')) and digest(f,'md5')==row['md5'],name
    report['verified_source_files']=len(sources)
    report['models']={}
    for file in sorted((base/'Game'/'Models').glob('*.glb')):
        with file.open('rb') as stream:
            magic,version,length,n,tag=struct.unpack('<4sIII4s',stream.read(20))
            assert magic==b'glTF' and length==file.stat().st_size and version==2 and tag==b'JSON'
            meta=json.loads(stream.read(n))
            assert meta['meshes']
            tris=sum(meta['accessors'][p['indices']]['count']//3 for m in meta['meshes'] for p in m['primitives'])
        report['models'][file.stem]={'meshes':len(meta['meshes']),'source_triangles':tris}
    assert set(report["models"]) == {"Campus","Grounds","RainTree","A11","Caller"}
    for level in ['A11','Campus']:
        desc=data('Game/Models/'+level+'.json')
        uses=[a[0] for a in desc['use']]
        assert len(set(uses))==len(uses)
        assert all(min(box[3:6])>0.0 for box in desc['solid'])
        report['models'][level]['actions']=uses
        report['models'][level]['collision_boxes']=len(desc['solid'])
    tracks={}
    for file in sorted((base/'Game'/'Audio').glob('*.ogg')):
        signal,sr=sf.read(file)
        assert len(signal)>0 and np.isfinite(signal).all() and signal.std()>.0002 and abs(signal).max()<1.,file.name
        meta=(file.with_suffix('.ogg.import')).read_text(encoding='utf8')
        repeat=file.stem.startswith('loop_')
        assert ('loop=true' in meta)==repeat,file.name
        tracks[file.stem]={'seconds':round(len(signal)/sr,3),'peak_dbfs':round(20*np.log10(abs(signal).max()),2),'loop':repeat}
    report['tracks']=tracks
    assert len(tracks)==39
    if (base/'QA'/'release'/'mix.wav').exists():
        v,sr=sf.read(base/'QA'/'release'/'mix.wav',always_2d=True)
        assert v.shape[1]==2 and v.std()>.001 and abs(v).max()<1. and len(v)/sr>8.
        report['mix']={'sample_rate':sr,'channels':2,'duration_s':round(len(v)/sr,3),
                       'peak_dbfs':round(20*np.log10(abs(v).max()),2),'rms_dbfs':round(20*np.log10(np.sqrt((v*v).mean())),2)}
    output.write_text(json.dumps(report,indent=2,ensure_ascii=False),encoding='utf8')
    print('Verified',report['platform'],report['sha256'],len(sources),'source assets',len(tracks),'tracks')
    print(report.get('mix'))
if __name__=='__main__':main()
