"""Where Dawn Echoes | Owl Guardian. Run via blender -b --factory-startup -P guardian.py"""
from pathlib import Path
import bpy as b, sys, math
from math import sin, cos, pi, radians as rad, sqrt
from mathutils import Matrix,Vector as V
base=Path(__file__).resolve().parent
if not b.app.background:
    raise RuntimeError("Use background mode to protect open Blender scenes.")
if (base/'OwlGuardian.blend').exists() and '--replace' not in sys.argv:
    raise RuntimeError("Save a copy of your edits first. Pass -- --replace to rebuild.")
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.name='Where Dawn Echoes | Guardian'
s.render.engine='CYCLES'
s.cycles.samples=5
s.cycles.use_denoising=True
s.cycles.max_bounces=3
s.render.resolution_x=800
s.render.resolution_y=660
s.render.resolution_percentage=100
s.render.film_transparent=True
s.render.fps=24
s.view_settings.view_transform='AgX'
s.view_settings.look='AgX - Medium High Contrast'
s.world=b.data.worlds.new('Twilight')
s.world.color=(.38,.43,.56)
def mat(name,hexcode,metal=0,rough=.46,glow=0):
    m=b.data.materials.new(name)
    col=tuple((v/255)**2.2 for v in bytes.fromhex(hexcode))+(1,)
    m.diffuse_color=col
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    for key,v in [('Base Color',col),('Metallic',metal),('Roughness',rough),('Emission Color',col),('Emission Strength',glow)]:
        bs.inputs[key].default_value=v
    return m
white=mat('Moon ivory','fff7e9')
snow=mat('Porcelain','fffefe')
ash=mat('Silver down','b7b7cf')
ink=mat('Ink','171325')
eye=mat('Obsidian','090616',.12,.17)
honey=mat('Fire opal','c05a10',.28,.26)
star=mat('Starlight','fffcdf',0,.25,1.6)
navy=mat('Night watch','1c2445')
blue=mat('Indigo','354774')
satin=mat('Blue steel','43588b',.38)
gold=mat('Old gold','f8ae45',.72,.28)
shine=mat('Gilt','ffe19b',.58,.23)
bronze=mat('Tarnish','93532c',.62)
steel=mat('Blade','e1faff',.78,.21,.12)
red=mat('Vermilion','d11528')
wine=mat('Carmine','810f25')
leather=mat('Leather','402533')
hide=mat('Oxblood','623844')
rig=b.data.armatures.new('Guardian skeleton')
owl=b.data.objects.new('OWL  |  Pose controls',rig)
s.collection.objects.link(owl)
b.context.view_layer.objects.active=owl
owl.select_set(True)
b.ops.object.mode_set(mode='EDIT')
bones={}
def bone(name,point,parent=None):
    a=rig.edit_bones.new(name)
    a.head=point
    a.tail=V(point)+V((0,.19,0))
    if parent:a.parent=rig.edit_bones[parent]
    bones[name]=V(point)
bone('Root',(0,0,0))
bone('Hips',(0,0,1.31),'Root')
bone('Chest',(0,0,1.44),'Hips')
bone('Head',(0,0,2.85),'Chest')
bone('Blink',(0,0,3.56),'Head')
bone('Cloak',(-.34,0,2.56),'Chest')
for i in range(6):bone('Scarf'+str(i),(-.42-.37*i,.08,2.79),'Chest' if i==0 else 'Scarf'+str(i-1))
for sign,side in [(-1,'R'),(1,'L')]:
    for name,x,y,z,parent in [('Thigh',0,.266,1.31,'Hips'),('Shin',0,.266,.77,'Thigh.'+side),('Boot',0,.266,.23,'Shin.'+side),('Arm',0,.55,2.39,'Chest'),('Elbow',0,.55,1.86,'Arm.'+side),('Hand',0,.55,1.33,'Elbow.'+side)]:
        bone(name+'.'+side,(x,y*sign,z),parent)
bone('Rapier',(0,-.55,1.33),'Hand.R')
b.ops.object.mode_set(mode='OBJECT')
rig.display_type='OCTAHEDRAL'
owl.show_in_front=False
groups={}
part='Head'
basis=Matrix.Identity(4)
def mesh(name,pts,faces,m,smooth=True):
    data=b.data.meshes.new(name)
    data.from_pydata([basis@V(v) for v in pts],[],faces)
    data.materials.append(m)
    for f in data.polygons:f.use_smooth=smooth
    data.update()
    ob=b.data.objects.new(name,data)
    if part not in groups:
        groups[part]=b.data.collections.new(part)
        s.collection.children.link(groups[part])
    groups[part].objects.link(ob)
    ob.parent=owl
    ob.parent_type='BONE'
    ob.parent_bone=part
    ob.matrix_parent_inverse=Matrix.Translation(-rig.bones[part].tail_local)
    return ob
def loft(name,rings,m,smooth=True):
    n=len(rings[0])
    k=len(rings)
    faces=[(i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j) for i in range(k-1) for j in range(n)]
    faces.extend([tuple(reversed(range(n))),tuple(range((k-1)*n,k*n))])
    return mesh(name,sum(rings,[]),faces,m,smooth)
def spin(name,center,profile,m,n=32,angle=0):
    x,y,z=center
    rings=[]
    for h,a,d,*rest in profile:
        dx=rest[0] if rest else 0
        rings.append([(x+dx+a*cos(t)*cos(angle)+h*sin(angle),y+d*sin(t),z+h*cos(angle)-a*cos(t)*sin(angle)) for t in [2*pi*j/n for j in range(n)]])
    return loft(name,rings,m)
def ball(name,center,size,m,angle=0,n=28):
    a,d,h=size
    return spin(name,center,[(h*sin(t),a*cos(t),d*cos(t)) for t in [-1.568+3.136*i/16 for i in range(17)]],m,n,angle)
def rod(name,start,end,r,m,tip=None,n=12):
    u,v=V(start),V(end)
    axis=(v-u).normalized()
    e=axis.orthogonal().normalized()
    f=axis.cross(e)
    rings=[[p+radius*(cos(t)*e+sin(t)*f) for t in [2*pi*j/n for j in range(n)]] for p,radius in [(u,r),(v,r if tip==None else tip)]]
    return loft(name,rings,m)
def trim(name,pts,width,m):
    for u,v in zip(pts,pts[1:]):rod(name,u,v,width,m,n=8)
def plume(name,start,end,w,d,m):
    a=V(start);q=V(end)-a
    side=q.cross(V((0,1,0))).normalized()
    depth=q.normalized().cross(side)
    rings=[]
    for t,r in [(0,.2),(.16,.76),(.38,1),(.61,.86),(.85,.45),(1,.01)]:
        rings.append([a+q*t+r*(side*w*cos(j*pi/8)+depth*d*sin(j*pi/8)) for j in range(16)])
    return loft(name,rings,m)
# Facial disk in local coordinates. Local -Y looks out along the beak.
basis=Matrix.Translation((0,0,3.63))@Matrix.Rotation(rad(60),4,'Z')
ball('Skull',(0,.055,0),(1.045,.89,.96),white,n=48)
for j in range(2):
    u=1 if j else -1
    for i in range(6):
        h=.56-.195*i
        plume('Swept ear',(.56*u,.09,h),((1.11-.046*i)*u,.72,h+.40-.15*i),.24,.24,white if i%2==0 else ash)
    for i in range(3):
        plume('Crown',(.18*u,.04,.68-i*.12),((.57+.19*i)*u,.68,1.10-i*.085),.19,.23,white)
    for m,r,y in [(bronze,1,-.535),(gold,.966,-.566),(snow,.904,-.62)]:
        ball('Heart mask',(.395*u,y,-.035),(.55*r,.342,.805*r),m,.31*u,40)
    part='Blink'
    ball('Eye surround',(.428*u,-.913,-.06),(.261,.094,.32),ink,.23*u)
    ball('Amber iris',(.425*u,-.944,-.077),(.223,.093,.275),honey,.23*u)
    ball('Pupil',(.405*u,-.975,-.038),(.175,.088,.234),eye,.23*u)
    ball('Glint',(.405*u-.069,-1.054,.022),(.052,.017,.055),star,n=14)
    ball('Glint',(.405*u+.069,-1.047,-.133),(.021,.014,.02),star,n=12)
    part='Head'
    plume('Brow',(.116*u,-.975,.027),(.87*u,-.939,.406),.076,.062,ink)
    for i in range(3):
        plume('Cheek',(.57*u,-.61,-.22-i*.105),((1.02-i*.103)*u,-.42,-.43-i*.15),.13,.12,white)
spin('Beak',(0,-.958,-.36),[(-.179,.006,.01),(-.035,.102,.102),(.09,.119,.117),(.19,.014,.019)],ink,8)
basis=Matrix.Identity(4)
part='Chest'
spin('Coat',(0,0,1.47),[(-.34,.54,.57),(0,.413,.42),(.34,.411,.444),(.78,.52,.555),(1,.453,.52),(1.18,.292,.34)],navy)
for z,r,m in [(1.56,.46,bronze),(1.603,.47,leather),(1.705,.46,gold)]:
    ball('Belt',(0,0,z),(r,r+.025,.09 if m==leather else .044),m)
ball('Buckle',(.444,-.13,1.618),(.096,.17,.141),gold)
ball('Inset',(.487,-.154,1.618),(.073,.102,.082),ink)
for i in [-1,1]:
    trim('Breast braid',[(.38,.25*i,1.74),(.463,.225*i,1.98),(.52,.1*i,2.27),(.437,.04*i,2.43)],.027,gold)
for i in range(3):
    ball('Scarf wrap',(-.08,0,2.58+i*.103),(.72,.76,.178),[wine,red,red][i],(.10-i*.078))
for r,m,x in [(.182,bronze,.46),(.154,shine,.538),(.116,wine,.599),(.075,gold,.66)]:
    ball('Sun clasp',(x,-.502,2.555),(r,r*.78,r),m)
for u,side in [(-1,'R'),(1,'L')]:
    y=u*.266
    part='Thigh.'+side
    ball('Breeches',(0,y,1.037),(.206,.221,.374),ink)
    ball('Ivory cuff',(0,y,.861),(.217,.219,.138),white)
    part='Shin.'+side
    spin('Greave',(0,y,.23),[(-.024,.132,.139),(.25,.154,.163),(.496,.193,.185),(.534,.193,.185)],hide)
    for z,r in [(.28,.159),(.664,.2),(.736,.209)]:
        spin('Greave rim',(0,y,z),[(0,r,r),(.041,r,r)],gold)
    ball('Knee',( .115,y,.727),(.122,.163,.142),bronze)
    part='Boot.'+side
    ball('Sole',(.091,y,.064),(.305,.192,.064),ink)
    ball('Boot',(.084,y,.151),(.303,.189,.14),leather)
    ball('Toe cap',(.257,y,.135),(.146,.173,.116),bronze)
    y=u*.55
    part='Arm.'+side
    ball('Sleeve',(0,y,2.119),(.157,.16,.36),navy)
    for i in range(2):
        ball('Pauldron trim',(0,y,2.242+i*.145),(.253,.239,.137),gold)
        ball('Pauldron',(0,y,2.28+i*.145),(.259,.25,.142),satin)
    part='Elbow.'+side
    ball('Bracer',(0,y,1.6),(.152,.16,.296),hide)
    for z in [1.411,1.72]:
        spin('Cuff',(0,y,z),[(0,.17,.17),(.06,.166,.166)],gold)
    part='Hand.'+side
    ball('Glove',(0,y,1.33),(.161,.148,.184),leather)
    for i in range(3):ball('Knuckle',(.112,y+u*.051,1.24+.076*i),(.083,.088,.054),hide)
part='Rapier'
rod('Grip',(-.328,-.55,1.33),(.34,-.55,1.33),.052,ink)
ball('Pommel',(-.328,-.55,1.33),(.093,.09,.093),gold)
rod('Sunblade',(.33,-.55,1.33),(2.34,-.55,1.33),.102,shine,.002,4)
rod('Edge',(.35,-.581,1.314),(2.325,-.55,1.33),.073,steel,.001,4)
for u in [-1,1]:
    trim('Quillon',[(.25,-.55,1.33),(.299,-.55,1.33+.19*u),(.22,-.55,1.33+.32*u)],.042,gold)
    ball('Quillon tip',(.22,-.55,1.33+.32*u),(.061,.062,.061),shine)
    pts=[(.276+.168*sin(t),-.565,1.33+.193*u*sin(t/2)) for t in [j*pi/10 for j in range(11)]]
    trim('Guard',pts,.025,gold)
ball('Hilt',(.299,-.55,1.33),(.092,.091,.11),gold)
# Layered mantle
part='Cloak'
for u in [-1,1]:
    for row in range(3):
        for j in range(5):
            y=u*(.04+.102*j)
            start=(-.20-.042*row,y*(1.16+.13*row),2.61)
            end=(-2.18+.23*row+.244*j,y*(1.67+.17*row), .89+row*.51-.10*j)
            plume('Mantle',start,end,.213,.129,[navy,blue,satin][row])
            if j>1:
                q=V(start).lerp(V(end),.68)
                plume('Gilt pinion',q,(end[0]-.05,end[1]-.018*u,end[2]-.070),.11,.062,gold)
# A continuous dual tail with soft weights across all six scarf joints.
part='Scarf0'
for k in range(2):
    rings=[]
    for j in range(49):
        u=j/48
        x=-.42-2.22*u
        h=2.79-.085*k+(.094 if k==0 else -.26)*u+.041*sin(10*u)
        width=(.203 if k==0 else .125)*(1-.045*sin(10*u))*(1-.97*u**8)
        rings.append([(x,.08+k*.091+width*.32*cos(t),h-width*sin(t)) for t in [2*pi*i/12 for i in range(12)]])
    ribbon=loft('Ribbon',rings,red if k==0 else wine)
    ribbon.parent_type='OBJECT'
    ribbon.matrix_parent_inverse=Matrix.Identity(4)
    mod=ribbon.modifiers.new('Wind chain','ARMATURE')
    mod.object=owl
    for i in range(6):
        g=ribbon.vertex_groups.new(name='Scarf'+str(i))
        for j in range(49):
            w=max(0,1-abs(i-min(5,max(0,j/8-.45))))
            if w:g.add(list(range(j*12,(j+1)*12)),w,'REPLACE')
    smooth=ribbon.modifiers.new('Silk','SUBSURF')
    smooth.levels=1
    smooth.render_levels=1
def obj(name,data,loc):
    ob=b.data.objects.new(name,data);s.collection.objects.link(ob);ob.location=loc
    return ob
def aim(o,at):o.rotation_euler=(V(at)-o.location).to_track_quat('-Z','Y').to_euler()
cam=obj('Portrait camera',b.data.cameras.new('Ortho'),(6,-17,5.4))
aim(cam,(.06,0,2.4));cam.data.type='ORTHO';cam.data.ortho_scale=7.1;s.camera=cam
for name,loc,power,color,size in [('Softbox',(4,-6,8),680,(1,.83,.66),5),('Moon rim',(-3,3,6),1040,(.58,.8,1),3),('Fill',(-5,-4,4),360,(.56,.68,1),4),('Dawn',(4,3,4),510,(1,.61,.25),3)]:
    l=obj(name,b.data.lights.new(name,'AREA'),loc);l.data.energy=power;l.data.color=color;l.data.shape='DISK';l.data.size=size;aim(l,(0,0,2))
for a in owl.pose.bones:a.rotation_mode='XYZ'
def ry(n,d): owl.pose.bones[n].rotation_euler.y=rad(d)
# Rest bones share a common axis so that a local Y rotation swings in the XZ plane.
# Bake a compact two-link leg solve into FK controls. Feet stay level during contact.
def leg(side,x,z,pitch,H):
    a=math.atan2(x,H-.23-z)
    bend=math.acos(min(1,math.hypot(x,H-.23-z)/1.08))
    thigh=-a-bend
    owl.pose.bones['Thigh.'+side].rotation_euler.y=thigh
    owl.pose.bones['Shin.'+side].rotation_euler.y=2*bend
    owl.pose.bones['Boot.'+side].rotation_euler.y=rad(pitch)-thigh-2*bend
def lerp(table,t):
    for a,d in zip(table,table[1:]):
        if a[0]<=t<=d[0]:
            r=(t-a[0])/(d[0]-a[0])
            return tuple(x+r*(y-x) for x,y in zip(a[1:],d[1:]))
    return table[-1][1:]
def runfoot(t):
    return lerp([(0,.54,.022,-12),(.09,.33,0,0),(.25,-.04,0,0),(.415,-.43,.026,14),
        (.50,-.65,.147,48),(.62,-.6,.44,71),(.74,-.09,.525,52),(.88,.41,.343,12),(1,.54,.022,-12)],t%1)
def pose(frame,run=None,jump=None,attack=None,turn=0):
    t=2*pi*(frame-1)/48 if frame<49 else 0
    H=1.187+.021*sin(t)
    X=Z=0
    pitch=2+1.3*sin(t);nod=-1.8*cos(t);yaw=-6*sin(t)
    right=(.425,0,0);left=(-.425,0,0)
    arm=-4+3*cos(t);elbow=-38;blade=22+3*sin(t)
    far=21;far_elbow=-30
    wind=3;lift=0
    if run!=None:
        f=2*pi*run
        right=runfoot(run)
        left=runfoot(run+.5)
        H=1.087-.084*sin(2*f)
        pitch=21+2.8*sin(2*f)
        nod=-9+3*cos(2*f)
        arm=38*cos(f-.47)+8
        elbow=-50+20*cos(f-.47)
        far=-38*cos(f-.47)+8;far_elbow=-58-20*cos(f-.47)
        blade=13+11*cos(f)+3*sin(2*f)
        wind=19;lift=25;t=f
    if jump!=None:
        # takeoff at 6, impact at 29
        j=jump
        H,pitch,nod,arm,elbow,blade,far,far_elbow,wind,lift=lerp([
        (0,H,2,-2,-4,-38,22,21,-30,3,0),
        (4,.82,26,-10,6,-48,14,44,-22,25,-6),
        (6,1.29,13,-14,-24,-48,6,19,-34,-9,4),
        (13,1.17,8,-7,-60,-34,-33,38,-13,-31,4),
        (18,1.17,4,1,-46,-36,-12,45,-14,-6,13),
        (25,1.16,10,4,9,-45,17,54,-23,21,36),
        (29,1.23,11,2,17,-50,27,40,-25,29,42),
        (31,.78,31,-11,-17,-53,14,17,-32,31,19),
        (36,1.187,2,-2,-4,-38,22,21,-30,3,0)],j)
        a=max(0,min(1,(j-6)/23));Z=4*1.38*a*(1-a)
        right=lerp([(0,.394,0,0),(6,.12,0,23),(15,.36,.47,28),(21,.49,.35,14),(29,.394,0,0)],j)
        left=lerp([(0,-.394,0,0),(6,-.12,0,23),(14,-.55,.19,60),(20,-.47,.11,45),(29,-.25,0,9),(32,-.394,0,0)],j)
        t=j*.29
    if attack!=None:
        # The tip pauses in anticipation, accelerates and settles after a short hold.
        X,H,pitch,nod,arm,elbow,blade,far,far_elbow,wind,lift=lerp([
        (0,0,1.187,2,-2,-4,-38,22,21,-30,3,0),
        (6,-.26,1.012,-7,13,39,-87,-38,-31,-62,14,-9),
        (9,-.30,.98,-8,14,51,-103,-29,-46,-51,14,-12),
        (11,.055,1.03,12,-6,-23,-63,-8,18,-35,6,4),
        (13,.56,.979,25,-14,-108,-8,-1,66,-8,3,25),
        (16,.57,.97,25,-14,-108,-8,0,66,-8,8,28),
        (19,.45,1.01,18,-8,-89,-16,5,46,-23,13,18),
        (25,.18,1.095,6,-4,-11,-58,31,31,-25,-7,6),
        (32,0,1.187,2,-2,-4,-38,22,21,-30,3,0)],attack)
        t=attack*.28
        front=lerp([(0,.394,0,0),(8,.394,0,0),(11,.84,.22,-14),(13,1.03,0,0),(19,1.03,0,0),(25,.665,.08,13),(30,.394,0,0)],attack)
        right=(front[0]-X,*front[1:])
        left=(-.394-X,max(0,X-.29)*.64,max(0,X-.25)*120)
    rp=owl.pose.bones
    rp['Root'].rotation_euler.z=rad(turn)
    rp['Hips'].location=(X,0,H-1.31+Z)
    ry('Chest',pitch);ry('Head',nod)
    rp['Head'].rotation_euler.z=rad(yaw)
    leg('R',*right,H);leg('L',*left,H)
    ry('Arm.R',arm);ry('Elbow.R',elbow)
    ry('Hand.R',-pitch-arm-elbow);ry('Rapier',blade)
    ry('Arm.L',far);ry('Elbow.L',far_elbow)
    ry('Cloak',lift-pitch+4*sin(t+.4))
    for i in range(6):
        ry('Scarf'+str(i),(wind-pitch if i==0 else 0)+10*sin(t-i*1.19+.4))
    rp['Blink'].scale.z=lerp([(1,1),(19,1),(21,.056),(22,.18),(24,1),(70,1),(71,.16),(73,1)],frame)[0]
    rp['Blink'].keyframe_insert('scale',frame=frame,group='Blink')
    for a in rp:
        a.keyframe_insert('rotation_euler',frame=frame,group=a.name)
    rp['Hips'].keyframe_insert('location',frame=frame,group='Hips')
for f in sorted(set(range(1,50,3))|{21,24}):pose(f)
for i in range(17):pose(50+i,run=i/16)
for i in range(37):pose(67+i,jump=i)
for i in range(33):pose(104+i,attack=i)
for i in range(0,73,3):pose(137+i,turn=i*5)
s.frame_start=1;s.frame_end=208
for f,name in [(1,'01   Breathe'),(50,'02   Sprint'),(67,'03   Vault'),(104,'04   Lunge'),(137,'05   Turnaround')]:
    s.timeline_markers.new(name,frame=f)
owl.animation_data.action.name='Guardian • five motion studies'
# Fixed orthographic projection, room for the lunge and the jump.
cam.location=(6.65,-17,5.6);aim(cam,(.58,0,2.78))
cam.data.ortho_scale=8.25
s.render.resolution_x=800;s.render.resolution_y=688
s.frame_set(1)
# Keep the editable source self-contained. Blender does not auto-run this text.
b.data.texts.load(str(base/'guardian.py'),internal=True)
info=b.data.texts.new('READ ME')
info.write('Owl Guardian  /  24 fps\n01–48 Breathe    50–65 Sprint    67–102 Vault    104–135 Lunge    137–208 Turnaround\nSelect OWL in the Outliner, enter Pose Mode and switch on overlays (Shift Alt Z).\nY raises and lowers the limbs. Hips translates the character. Root controls facing.\nRender F12 for the final lighting. Each clip has an extra matching endpoint key.\n')
owl.show_in_front=True
owl.select_set(False)
s.render.image_settings.color_mode='RGBA'
s.render.image_settings.file_format='PNG'
s.render.fps=24
for area in b.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.overlay.show_overlays=False
        sp.shading.color_type='MATERIAL'
        sp.shading.light='STUDIO'
        sp.region_3d.view_perspective='CAMERA'
        sp.region_3d.view_camera_zoom=9
        sp.region_3d.view_distance=8
        sp.region_3d.view_location=(0,0,2.4)
s.render.filepath='//renders/guardian_'
b.ops.wm.save_as_mainfile(filepath=str(base/'OwlGuardian.blend'),compress=True)
