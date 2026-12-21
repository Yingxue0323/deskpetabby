from PIL import Image,ImageChops as C,ImageSequence
from pathlib import Path
import json,sys
root=Path(sys.argv[1])
for src in Path('Assets/small').glob('*.gif'):
    dest=root/src.stem
    dest.mkdir(parents=True,exist_ok=True)
    times=dest/'times.json'
    if times.exists() and times.stat().st_mtime>max(src.stat().st_mtime,Path(__file__).stat().st_mtime):
        continue
    delays=[]
    for i,frame in enumerate(ImageSequence.Iterator(Image.open(src))):
        delays.append(frame.info.get('duration',100)/1000)
        r,g,b,a=frame.convert('RGBA').split()
        base=C.lighter(r,b)
        matte=C.subtract(g,base).point(lambda v:max(0,min(255,(32-v)*11)))
        out=Image.merge('RGBA',(r,C.darker(g,base),b,C.darker(a,matte)))
        out.save(dest/f'{i}.png',compress_level=1)
    times.write_text(json.dumps(delays))
