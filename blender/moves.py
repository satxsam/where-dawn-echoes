"""One-time extension of the original study. Normal game exports use the saved rig directly."""
from math import radians as rad, acos, hypot, atan2
from pathlib import Path
import bpy
scene=bpy.context.scene
rig=next(o for o in scene.objects if o.type=='ARMATURE')
pose=rig.pose.bones
# Each key specifies hip height, trunk, gaze, sword arm, blade, rear arm,
# mantle, silk, front foot (x, elevation, pitch), back foot, eyelid.
rest=(1.19,2,-2,-1,-38,25,21,-30,2,4,(.42,0,0),(-.42,0,0),1)
air=(1.17,7,-4,-38,-35,-8,42,-22,19,3,(.42,.32,17),(-.46,.15,40),1)
fall=(1.18,13,3,10,-39,15,46,-37,43,31,(.34,.09,9),(-.43,.22,32),1)
crouch=(.79,26,-9,-8,-48,6,24,-25,14,23,(.42,0,0),(-.42,0,0),.8)
flinch=(.98,-23,-11,-51,-52,-39,11,-33,-12,-16,(.54,.045,-12),(-.39,0,0),.1)
moves={
 'Fall':{211:fall,215:(1.14,10,5,11,-36,21,57,-41,50,44,(.31,.06,9),(-.41,.23,39),1),219:fall},
 'Wingbeat':{221:air,224:(.98,26,-16,-12,-65,14,12,-56,63,43,(.2,.46,35),(-.41,.46,65),.21),
  227:(1.24,3,-18,-83,-28,-39,77,-21,5,-24,(.36,.08,11),(-.56,.3,51),1),
  230:(1.18,5,-12,-58,-40,-28,54,-22,-13,-23,(.45,.24,17),(-.5,.2,44),1),233:air},
 'Dash':{235:crouch,237:(.96,43,-30,20,-25,6,38,-20,34,5,(-.14,.2,45),(-.65,.09,50),1),
  240:(1.01,49,-36,17,-21,0,31,-18,38,6,(-.18,.28,55),(-.81,.16,67),1),
  243:(1.03,28,-16,-15,-33,5,43,-26,27,8,(.46,.16,10),(-.59,.18,35),1),245:rest},
 'Quick cut':{247:(1.1,7,-3,9,-76,-36,-10,-59,6,6,(.44,0,0),(-.45,0,0),1),
  249:(1.08,14,-8,-76,-28,-18,36,-29,15,7,(.5,0,0),(-.46,0,0),1),
  251:(1.045,17,-8,-97,-16,5,40,-23,19,3,(.51,0,0),(-.46,0,0),1),
  253:(1.08,10,-1,-64,-24,29,36,-31,15,1,(.48,0,0),(-.45,0,0),1),257:rest},
 'Recoil':{259:rest,261:flinch,263:(1,-14,-2,-35,-64,-17,16,-37,0,6,(.44,.02,-4),(-.42,0,0),.45),266:crouch,269:rest},
 'Kneel':{271:rest,274:flinch,280:(.77,15,6,-26,-49,10,13,-35,5,6,(.46,0,0),(-.56,.1,50),.1),
  286:(.59,29,12,-17,-40,4,8,-24,13,0,(.41,0,0),(-.57,.165,61),.04),
  294:(.55,34,16,-12,-34,3,5,-29,9,-13,(.39,0,0),(-.61,.175,62),.035)}
}
def key(frame,values):
    h,lean,gaze,arm,bend,sword,back,elbow,cape,wind,right,left,blink=values
    rotations={'Root':0,'Hips':0,'Chest':lean,'Head':gaze,'Arm.R':arm,'Elbow.R':bend,
        'Hand.R':-lean-arm-bend,'Rapier':sword,'Arm.L':back,'Elbow.L':elbow,'Cloak':cape-lean}
    for i in range(6):
        rotations['Scarf'+str(i)]=wind-lean if not i else (3 if i%2 else -4)
    for p in pose:
        p.rotation_euler=(0,rad(rotations.get(p.name,0)),0)
    for side,(x,z,a) in [('L',left),('R',right)]:
        y=h-.23-z
        k=acos(min(1,hypot(x,y)/1.08))
        t=-atan2(x,y)-k
        pose['Thigh.'+side].rotation_euler.y=t
        pose['Shin.'+side].rotation_euler.y=2*k
        pose['Boot.'+side].rotation_euler.y=rad(a)-t-2*k
    pose['Hips'].location=(0,0,h-1.31)
    pose['Blink'].scale.z=blink
    for p in pose:p.keyframe_insert('rotation_euler',frame=frame,group=p.name)
    pose['Hips'].keyframe_insert('location',frame=frame,group='Hips')
    pose['Blink'].keyframe_insert('scale',frame=frame,group='Blink')
if scene.frame_end!=208:raise ValueError('Use the original study to extend the rig exactly once.')
for number,(title,poses) in enumerate(moves.items(),6):
    scene.timeline_markers.new(f'{number:02}   {title}',frame=min(poses))
    for frame,v in poses.items():key(frame,v)
scene.frame_end=294
scene.frame_set(1)
rig.animation_data.action.name='Guardian • studies and game poses'
bpy.data.texts['READ ME'].write('\nGame poses: 211–219 Fall, 221–233 Wingbeat, 235–245 Dash, 247–257 Quick cut, 259–269 Recoil, 271–294 Kneel.\n')
bpy.ops.wm.save_as_mainfile(filepath=bpy.data.filepath,compress=True)
