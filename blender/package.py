"""Run after rendering the frames to create a standalone motion viewer."""
from PIL import Image
from pathlib import Path
from io import BytesIO
import base64,json
folder=Path(__file__).resolve().parent
data=[]
for f in range(1,209):
    im=Image.open(folder/'renders'/f'f_{f:04}.png').convert('RGBA')
    bounds=im.getbbox()
    if not (bounds and min(bounds)>0 and bounds[2]<im.width and bounds[3]<im.height):
        raise ValueError(f'Clipping or missing geometry on frame {f} at {bounds}')
    out=BytesIO()
    im.save(out,format='WEBP',quality=91,method=3)
    data.append(base64.b64encode(out.getvalue()).decode('ascii'))
(folder/'renders'/'OwlGuardian.html').write_text((folder/'player.html').read_text().replace('FRAMEDATA',json.dumps(data)))
