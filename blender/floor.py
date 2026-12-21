"""Verify rig, markers and blade clearance in a saved Blender project."""
import bpy as b
s=b.context.scene
assert len(b.data.armatures[0].bones)==25
assert len(s.timeline_markers)==11
blade=next(o for o in s.objects if o.name=='Sunblade')
low=[]
for i in range(1,s.frame_end+1):
    s.frame_set(i)
    low.append(min((blade.matrix_world@v.co).z for v in blade.data.vertices))
assert min(low)>0, f'Blade below floor on frame {low.index(min(low))+1}'
print(f'{len(low)} frames checked. Minimum blade height {min(low):.3f}.')
