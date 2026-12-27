"""Run the Godot editor, autoplays or packaged game from PowerShell with a real exit code."""
from pathlib import Path
import os, sys, subprocess, time
root=Path(__file__).resolve().parents[1]
godot=Path(os.environ.get('GODOT4',Path(os.environ['LOCALAPPDATA'])/'HCMUTE-Nightshift'/'Godot'/'Godot_v4.8-stable_win64.exe'))
game=root/'Game'
out=Path(os.environ.get('DIEMDANH_OUT',root/'Build'/'DiemDanh.exe')).resolve()
def run(args,log,timeout=300):
    print('Running',*args,flush=True)
    dest=root/'QA'/log
    dest.parent.mkdir(exist_ok=True)
    with dest.open('w',encoding='utf-8') as f:
        p=subprocess.run([str(a) for a in args],cwd=root,stdout=f,stderr=subprocess.STDOUT,timeout=timeout)
    text=dest.read_text(encoding='utf-8',errors='replace')
    alerts=[line for line in text.splitlines() if any(a in line for a in ['ERROR','WARNING','FAILED','SCRIPT ERROR','Parse Error','QA:','Renderer','Vulkan'])]
    print('\n'.join(alerts[:60]),flush=True)
    if p.returncode or 'SCRIPT ERROR' in text or 'ERROR:' in text:
        if not alerts:print(text[-1300:])
        raise SystemExit(p.returncode or 1)
    return text
def setup():
    for path in [*(game/'Materials').glob('*.jpg.import'),*(game/'Props').rglob('*.jpg.import')]:
        raw=path.read_text()
        new=raw.replace('compress/mode=0','compress/mode=2').replace('mipmaps/generate=false','mipmaps/generate=true').replace('detect_3d/compress_to=1','detect_3d/compress_to=0')
        if '_nor.' in path.name or '_nor_gl' in path.name:new=new.replace('compress/normal_map=0','compress/normal_map=1')
        if new!=raw:path.write_text(new)
    for path in (game/'Audio').glob('*.ogg.import'):
        raw=path.read_text()
        new=raw.replace('loop=false','loop=true') if path.stem.startswith('loop_') else raw
        if new!=raw:path.write_text(new)
def refresh():
    setup()
    run([godot,'--headless','--path',game,'--import'],'import.log',600)
    setup()
    run([godot,'--headless','--path',game,'--import'],'import-second.log',600)
def export():
    preset=game/'export_presets.cfg'
    original=preset.read_text(encoding='utf-8')
    cfg=original
    for build in ['release','debug']:
        template=godot.parent/'templates'/f'windows_{build}_x86_64.exe'
        if template.exists():cfg=cfg.replace(f'custom_template/{build}=""',f'custom_template/{build}="{template.as_posix()}"')
    out.parent.mkdir(exist_ok=True,parents=True)
    try:
        preset.write_text(cfg,encoding='utf-8')
        run([godot,'--headless','--path',game,'--export-release','Windows',out],'export.log',600)
    finally:preset.write_text(original,encoding='utf-8')
    print('Game size',out.stat().st_size)
if __name__=='__main__':
    name,*opts=sys.argv[1:]
    if name=='import':refresh()
    elif name=='build':refresh();export()
    elif name=='export':export()
    elif name in ['play','test','release','check']:
        args=[out] if name=='release' else [godot,'--path',game]
        if name=='check':args.extend(['--headless','--quit-after','4'])
        if name in ['test','release']:
            args+=['--audio-driver','Dummy','--windowed','--resolution','1280x720','--position','-2400,90','--disable-vsync']
        run(args+opts,name+'.log',600)
    else:raise ValueError(name)
