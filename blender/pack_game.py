"""Trim both styles to identical UVs and preserve the projected pivots."""
import json,sys
from pathlib import Path
from PIL import Image, ImageFilter
root=Path(__file__).resolve().parent
cast='--cast' in sys.argv
folder=root/'renders'/('cast' if cast else 'game')
target=root.parent/'art'
plan=json.loads((folder/'frames.json').read_text())
actors=plan if cast else {'':plan}
sizes={}
for name,actor in actors.items():
    for f in sorted(set(sum(actor['clips'].values(),[]))):
        bounds=[]
        slug=(name+'-' if name else '')+str(f)
        for style in ('model','cel'):
            with Image.open(folder/f'{style}-{slug}.png') as im:
                bounds.append(im.getbbox())
                width,height=im.size
        l,t,r,b=zip(*bounds)
        a=(min(l)-4,min(t)-4,max(r)+4,max(b)+4)
        assert a[0]>=0 and a[1]>=0 and a[2]<=width and a[3]<=height,(slug,a)
        sizes[slug]=a
    actor['rects']={}
rows={};x=y=height=0
for slug,(l,t,r,b) in sorted(sizes.items(),key=lambda pair:pair[1][1]-pair[1][3]):
    w,h=r-l,b-t
    if x+w>2048:x=0;y+=height+2;height=0
    name,_,f=slug.rpartition('-')
    actor=actors[name]
    actor['rects'][f]=rows[slug]=[x,y,w,h,l-actor['anchor'][0],t-actor['anchor'][1]]
    height=max(h,height);x+=w+2
assert y+height<=4096,(y+height)
for style in ('model','cel'):
    atlas=Image.new('RGBA',(2048,y+height))
    for slug,(x,y,w,h,*_) in rows.items():
        with Image.open(folder/f'{style}-{slug}.png') as im:
            tile=im.convert('RGBA').crop(sizes[slug])
        border=Image.new('RGBA',(w,h),(16,13,33))
        alpha=tile.getchannel('A').filter(ImageFilter.MaxFilter(7 if style=='cel' else 3))
        border.putalpha(alpha)
        border.alpha_composite(tile)
        atlas.paste(border,(x,y))
    prefix='cast-' if cast else ''
    atlas.save(target/f'{prefix}{style}.webp',quality=93,method=5)
    print(style,atlas.size,len(rows),'frames')
if cast:
    for actor in actors.values():del actor['anchor']
    (target/'cast.json').write_text(json.dumps(actors,indent=1)+'\n')
else:
    (target/'motions.json').write_text(json.dumps({'rects':rows,'clips':plan['clips'],'blade_tips':plan['blade_tips']},indent=1)+'\n')
