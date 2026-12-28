"""Exercise a copy of the standalone distribution without the project or editor next to it."""
from pathlib import Path
from tempfile import TemporaryDirectory
import argparse, hashlib, json, os, shutil, subprocess, sys, time
base=Path(__file__).resolve().parents[1]
def digest(file):return hashlib.sha256(file.read_bytes()).hexdigest()
def verify(cases,dest,render_cases=('review','bench','graphics','soundcheck','controls','perf','cinema')):
    dest.mkdir(exist_ok=True,parents=True)
    binary=Path(os.environ.get('DIEMDANH_OUT',base/'Build'/'DiemDanh.exe')).resolve()
    hash1=digest(binary)
    record={'exe':binary.name,'sha256':hash1,'bytes':binary.stat().st_size,'cases':{}}
    with TemporaryDirectory(prefix='DiemDanh-') as td:
        work=Path(td)
        exe = work/binary.name
        shutil.copyfile(binary,exe)
        record['standalone_copy']=list(work.iterdir())==[exe] and digest(exe)==hash1
        if not record['standalone_copy']:raise RuntimeError('Binary copy failed')
        for case in cases:
            test=case.split(':')[0]
            renderer=case.split(':')[1] if ':' in case else ''
            folder=dest/renderer if renderer else dest
            folder.mkdir(exist_ok=True)
            log=folder/(test+'.log')
            summary=folder/(test+'.json')
            if summary.exists():summary.unlink()
            if log.exists():log.unlink()
            args=[str(exe),'--log-file',str(log),'--audio-driver','Dummy']
            if test in render_cases:
                args.extend(['--windowed','--resolution','1600x900' if test=='graphics' else ('1440x810' if test in ('bench','perf') else '1280x720'),'--position','-2400,90','--disable-vsync'])
                if renderer:args.extend(['--rendering-method',renderer])
            else:args.extend(['--headless','--fixed-fps','60'])
            args.extend(['--','--qa='+test,'--out='+str(folder)])
            start=time.monotonic()
            print('Verifying',case,'...',flush=True)
            try:
                job=subprocess.run(args,cwd=work,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=245)
                code=job.returncode
                raw=job.stdout.decode('utf8','replace')
            except subprocess.TimeoutExpired as exc:
                code='timeout'
                raw=(exc.stdout or b'').decode('utf8','replace')
            elapsed=round(time.monotonic()-start,2)
            if not log.exists() or not log.stat().st_size:log.write_text(raw,encoding='utf8')
            text=log.read_text(encoding='utf8',errors='replace')
            data=json.loads(summary.read_text(encoding='utf8')) if summary.exists() else {}
            errors=[row for row in text.splitlines() if 'ERROR:' in row or 'SCRIPT ERROR' in row or 'QA: FAIL' in row]
            warnings=[row for row in text.splitlines() if row.startswith('WARNING:')]
            ok=code==0 and data.get('failures')==0 and not errors and data.get('case')==test
            result={'result':'PASS' if ok else 'FAIL','return':code,'elapsed_s':elapsed,'checks':data.get('passes'),'failures':data.get('failures'),'errors':errors[:15],'warnings':warnings[:15]}
            print(case,result,flush=True)
            if not ok:print(text[-1300:],flush=True)
            record['cases'][case]=result
            (dest/'verification.json').write_text(json.dumps(record,indent=2,ensure_ascii=False),encoding='utf8')
    return all(c['result']=='PASS' for c in record['cases'].values())
if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('cases',nargs='*',default=['systems','route','resume','review'])
    parser.add_argument('--folder',default='repeat')
    parser.add_argument('--headless',action='store_true',help='Run all specified tests without a display')
    a=parser.parse_args()
    options={'render_cases': ()} if a.headless else {}
    sys.exit(0 if verify(a.cases,base/'QA'/a.folder,**options) else 1)
