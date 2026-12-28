"""Run from project root with Blender 5.1 -b HCM_UTE.blend -P Source/export_web.py"""
import bpy, pathlib, gzip, shutil, tempfile
base=pathlib.Path(__file__).resolve().parents[1]/'web'
with tempfile.TemporaryDirectory() as d:
    path=pathlib.Path(d)/'campus.glb'
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_texcoords=True,export_normals=True,export_cameras=False,export_lights=False,export_materials='EXPORT',export_animations=False,export_yup=True,export_extras=False)
    with path.open('rb') as src, gzip.GzipFile(str(path.with_suffix('.gz')),'wb',compresslevel=6,mtime=0) as out:
        shutil.copyfileobj(src,out)

    import base64
    data=path.with_suffix('.gz').read_bytes()
    for i in range(6):
        (base/f'public/mesh{i}.txt').write_bytes(base64.b64encode(data[len(data)*i//6:len(data)*(i+1)//6]))
