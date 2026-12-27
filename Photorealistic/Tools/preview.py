"""Record an in-game sample from the standalone Windows binary using Godot's MovieWriter."""
from pathlib import Path
from tempfile import TemporaryDirectory
import hashlib,json,subprocess,os,shutil
base=Path(__file__).resolve().parents[1]
binary=Path(os.environ.get('DIEMDANH_OUT',base/'Build'/'DiemDanh.exe')).resolve()
qa=base/'QA'/'footage'
preview=base/'Preview'
qa.mkdir(exist_ok=True,parents=True)
preview.mkdir(exist_ok=True,parents=True)

def probe(file):
    result=subprocess.run(['ffprobe','-v','error','-of','json','-show_entries',
      'stream=codec_type,codec_name,width,height,nb_frames,duration,channels,r_frame_rate,sample_rate',
      str(file)],capture_output=True,check=True)
    return json.loads(result.stdout)['streams']

def validate(output,exe):
    stats=json.loads((qa/'sample.json').read_text(encoding='utf8'))
    assert stats['case']=='sample' and stats['passes']==5 and stats['failures']==0
    streams=probe(output)
    v=next(track for track in streams if track['codec_type']=='video')
    a=next(track for track in streams if track['codec_type']=='audio')
    # MovieWriter can use the project viewport even when the window size is overridden.
    assert (v['width'],v['height']) in ((1440,810),(1280,720))
    assert v['codec_name']=='h264' and v['r_frame_rate']=='30/1'
    assert a['codec_name']=='aac' and a['channels']==2
    assert 20.<float(v['duration'])<34. and abs(float(v['duration'])-float(a['duration']))<.15
    subprocess.run(['ffmpeg','-v','error','-xerror','-i',str(output),'-f','null','-'],check=True)
    stats.update(streams=streams,bytes=output.stat().st_size,sha256_exe=hashlib.sha256(exe.read_bytes()).hexdigest(),
                 sha256_clip=hashlib.sha256(output.read_bytes()).hexdigest())
    (qa/'clip.json').write_text(json.dumps(stats,indent=2),encoding='utf8')
    print(output,streams,flush=True)

def capture():
    log=qa/'sample.log'
    summary=qa/'sample.json'
    if summary.exists():summary.unlink()
    with TemporaryDirectory(prefix='DiemDanh-movie-') as td:
        home=Path(td)
        exe=home/binary.name
        shutil.copyfile(binary,exe)
        video=home/'game.avi'
        cmd=[str(exe),'--log-file',str(log),'--windowed','--resolution','1280x720','--position','-2400,90',
             '--disable-vsync','--fixed-fps','30','--write-movie',str(video),'--quit-after','1300',
             '--','--qa=sample','--out='+str(qa)]
        print('Recording the game at 30 fps',flush=True)
        result=subprocess.run(cmd,cwd=home,capture_output=True,timeout=570)
        info=log.read_text(encoding='utf8',errors='replace') if log.exists() else result.stdout.decode('utf8','replace')
        print(info[-1400:],flush=True)
        stats=json.loads(summary.read_text(encoding='utf8')) if summary.exists() else {}
        if result.returncode or 'ERROR:' in info or stats.get('failures')!=0 or not video.exists():
            raise RuntimeError('Movie capture failed')
        source=probe(video)
        print(source,flush=True)
        v=next(track for track in source if track['codec_type']=='video')
        end=float(v['duration'])-.65
        output=preview/'Gameplay.tmp.mp4'
        cmd=['ffmpeg','-hide_banner','-v','error','-y','-i',str(video),'-map','0:v:0','-map','0:a:0',
            '-c:v','libx264','-crf','17','-preset','medium','-threads','6','-pix_fmt','yuv420p',
            '-c:a','aac','-b:a','192k','-af',f'volume=5dB,afade=t=in:d=0.35,afade=t=out:st={end:.3f}:d=0.6','-movflags','+faststart',
            '-metadata','title=Điểm Danh • HCM-UTE • Ca trực đêm',str(output)]
        subprocess.run(cmd,check=True,timeout=260)
        validate(output,exe)
        output.replace(preview/'Gameplay.mp4')
if __name__=='__main__':
    capture()
