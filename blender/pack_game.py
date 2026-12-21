"""Trim both styles to identical UVs and preserve the projected floor pivot."""
import json
from pathlib import Path
from PIL import Image, ImageFilter
root=Path(__file__).resolve().parent
folder=root/'renders'/'game'
target=root.parent/'art'
plan=json.loads((folder/'frames.json').read_text())
sizes={}
for f in plan['frames']:
    bounds=[]
    for style in ('model','cel'):
        with Image.open(folder/f'{style}-{f}.png') as im:
            bounds.append(im.getbbox())
    l,t,r,b=zip(*bounds)
    a=(min(l)-4,min(t)-4,max(r)+4,max(b)+4)
    assert a[0]>=0 and a[1]>=0 and a[2]<=384 and a[3]<=256,(f,a)
    sizes[f]=a
rows={};x=y=height=0
for f,(l,t,r,b) in sorted(sizes.items(),key=lambda pair:pair[1][1]-pair[1][3]):
    w,h=r-l,b-t
    if x+w>2048:x=0;y+=height+2;height=0
    rows[f]=[x,y,w,h,l-plan['anchor'][0],t-plan['anchor'][1]]
    height=max(h,height);x+=w+2
for style in ('model','cel'):
    atlas=Image.new('RGBA',(2048,y+height))
    for f,(x,y,w,h,*_) in rows.items():
        with Image.open(folder/f'{style}-{f}.png') as im:
            tile=im.convert('RGBA').crop(sizes[f])
        border=Image.new('RGBA',(w,h),(16,13,33))
        alpha=tile.getchannel('A').filter(ImageFilter.MaxFilter(7 if style=='cel' else 3))
        border.putalpha(alpha)
        border.alpha_composite(tile)
        atlas.paste(border,(x,y))
    atlas.save(target/f'{style}.webp',quality=93,method=5)
    print(style,atlas.size,len(rows),'frames')
(target/'motions.json').write_text(json.dumps({'rects':rows,'clips':plan['clips']},indent=1)+'\n')
