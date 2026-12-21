"""Where Dawn Echoes | supporting cast. Generates Cast.blend from scratch in background mode."""
from pathlib import Path
import bpy as b, sys, math
from math import sin, cos, pi, radians as rad, sqrt
from mathutils import Matrix,Vector as V
base=Path(__file__).resolve().parent
if not b.app.background:
    raise RuntimeError("Use background mode to protect open Blender scenes.")
if (base/'Cast.blend').exists() and '--replace' not in sys.argv:
    raise RuntimeError("Save a copy of your edits first. Pass -- --replace to rebuild.")
b.ops.wm.read_factory_settings(use_empty=True)
s=b.context.scene
s.name='Where Dawn Echoes | Cast'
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
def bone(name,point,parent=None):
    a=rig.edit_bones.new(name)
    a.head=point
    a.tail=V(point)+V((0,.19,0))
    if parent:a.parent=rig.edit_bones[parent]
    bones[name]=V(point)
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
        group.children.link(groups[part])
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
def obj(name,data,loc):
    ob=b.data.objects.new(name,data);s.collection.objects.link(ob);ob.location=loc
    return ob
def aim(o,at):o.rotation_euler=(V(at)-o.location).to_track_quat('-Z','Y').to_euler()
sea=mat('Ghost flame','70ffdb',.12,.34,.58)
jade=mat('Sea glass','219599',.36,.36,.15)
mist=mat('Ice','d5ffff',.08,.35,.55)
plum=mat('Mulberry','45215a')
purple=mat('Amethyst','8b4cca',.28)
orchid=mat('Membrane','c67bc8')
pink=mat('Night fire','ff337c',.1,.25,2)
ruby=mat('Furnace','ff3714',.1,.29,2)
iron=mat('Iron','303142',.7)
black=mat('Blackened steel','211e2a',.55)
silver=mat('Silver','a5c5e0',.64)
sky=mat('Lunar frost','5bcfff',.1,.28,1.6)
lapis=mat('Lapis','343286',.45)
auburn=mat('Sunset','a33324',.43)
sun=mat('Radiance','ffdc72',.12,.28,1.25)
actors={}
sides=((-1,'R'),(1,'L'))
def begin(key,name,x,z=0):
    global owl,rig,group,bones,groups,part
    group=b.data.collections.new(name);s.collection.children.link(group)
    owl=b.data.objects.new(name,b.data.armatures.new(name))
    rig=owl.data;group.objects.link(owl);owl['actor']=key
    owl.location=(x,0,z);owl.show_in_front=True
    actors[key]=owl
    rig.display_type='OCTAHEDRAL'
    b.ops.object.select_all(action='DESELECT')
    b.context.view_layer.objects.active=owl
    owl.select_set(True);b.ops.object.mode_set(mode='EDIT')
    bones={};groups={};part='Body'
    bone('Body',(0,0,1))
def finish():
    b.ops.object.mode_set(mode='OBJECT')
    for p in owl.pose.bones:p.rotation_mode='XYZ'
def keyframe(f,angles,offset=(0,0,0)):
    for p in owl.pose.bones:
        a=angles.get(p.name,0)
        p.rotation_euler=tuple(rad(v) for v in (a if isinstance(a,tuple) else (0,a,0)))
        p.keyframe_insert('rotation_euler',frame=f,group=p.name)
    root=owl.pose.bones['Body']
    root.location=offset;root.keyframe_insert('location',frame=f,group='Body')
def prism(name,pos,extent,m):
    x,y,z=pos;a,d,h=extent
    return loft(name,[[(x+i*a,y+j*d,z+k*h) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for k in [-1,1]],m,False)
def jewel(x,y,z,r,m):
    spin('Cut gem',(x,y,z),[(-r,.01,.01),(0,r*.71,r*.7),(r,.01,.01)],m,6)
def beetle():
    global part
    begin('beetle','02  |  Bronze stag',-8.2)
    bone('Mandibles',(.76,0,.8),'Body')
    for u,side in sides:
        for j in range(3):
            tag=side+str(j)
            bone('Leg'+tag,((1-j)*.59,u*.39,.8),'Body')
            bone('Claw'+tag,((1-j)*.89,u*.83,.9),'Leg'+tag)
        bone('Shell'+side,(-.38,0,1.52),'Body')
    finish()
    ball('Carapace',(-.15,0,.94),(1.24,.79,.79),black)
    ball('Cranium',(.87,0,.86),(.57,.68,.52),iron)
    for u,side in sides:
        part='Shell'+side
        ball('Elytron',(-.42,.29*u,1.17),(1.04,.58,.7),bronze,-.18)
        for j in range(3):
            x=-.89+.48*j
            ball('Ridged armor',(x,.41*u,1.22+j*.05),(.49,.5,.58),[hide,bronze,iron][j],-.38)
            plume('Thorn',(x,.55*u,1.48),(x-.49,.7*u,2.02+.04*j),.15,.13,gold)
            trim('Brass vein',[(x+.18,u*.84,1.02),(x+.09,u*.92,1.34),(x-.12,u*.8,1.63),(x-.22,u*.49,1.79)],.034,shine)
        part='Mandibles'
        ball('Ember eye',(1.23,.48*u,1.016),(.198,.112,.098),ruby,-.38)
        rod('Tusk',(1.17,.41*u,.81),(1.72,.43*u,.62),.143,bronze,.101)
        rod('Tusk tip',(1.72,.43*u,.62),(1.87,.35*u,.28),.105,shine,.003)
        part='Body'
        for j in range(3):
            tag=side+str(j)
            part='Leg'+tag
            a=bones[part];k=bones['Claw'+tag]
            rod('Femur',a,k,.107,iron,.148)
            part='Claw'+tag
            ball('Rivet',k,(.165,.146,.172),gold)
            h=k+V(((1-j)*.27,u*.25,-.52))
            rod('Tibia',k,h,.138,black,.086)
            rod('Foot',h,h+V(((1-j)*.12,-u*.06,-.37)),.097,bronze,.008)
    for f in range(1,81):
        t=(f-1)*pi/8
        anticipation=max(0,min(1,(f-17)/12,(40-f)/5))
        rush=1 if 33<=f<41 else 0
        dead=max(0,min(1,(f-65)/12))
        angles={'Mandibles':-9+sin(t*2)*7+32*anticipation-28*rush}
        for u,side in sides:
            angles['Shell'+side]=(u*(6*anticipation+52*dead),0,0)
            for j in range(3):
                swing=sin(t+j*pi)*u
                tag=side+str(j)
                angles['Leg'+tag]=(u*(7*anticipation+13*max(0,cos(t+j*pi)*u)+36*dead),swing*23*(1-anticipation),0)
                angles['Claw'+tag]=(-u*65*dead,-swing*7-23*rush,0)
        keyframe(f,angles,(-.17*anticipation,0,.046*sin(t*2)-.16*anticipation-.38*dead))
def flyer(spirit):
    global part
    if spirit:begin('spirit','01  |  Spirit owl',-11,2.12)
    else:begin('bat','03  |  Hollow Singer',-5.25,2.5)
    bone('Mask',(.18,0,1.08),'Body')
    bone('Train',(-.4,0,1.03),'Body')
    for u,side in sides:
        bone('Wing'+side,(0,.29*u,1.27),'Body')
        bone('Tip'+side,(-.18,1.23*u,1.64),'Wing'+side)
    finish()
    coat,edge,flame=(jade,sea,mist) if spirit else (plum,purple,pink)
    ball('Heart',(-.08,0,.99),(.62,.4,.5),coat)
    part='Train'
    for j in range(-2,3):
        plume('Tail',(-.24,.08*j,.95),(-1.85+.29*abs(j),j*.24,.18+.1*abs(j)),.146,.09,edge if j%2 else coat)
    part='Mask'
    ball('Hood',(.37,0,1.31),(.49,.53,.52),edge)
    for u,side in sides:
        if spirit:
            ball('Facial disc',(.691,u*.19,1.31),(.234,.314,.398),mist)
            ball('Eye',(.893,.21*u,1.34),(.072,.109,.152),navy)
            ball('Spark',(.95,.229*u,1.39),(.024,.036,.034),star)
            rod('Beak',(.88,0,1.27),(1,0,1.12),.082,gold,.004)
        else:
            plume('Ear',(.29,.25*u,1.51),(.06,.62*u,2.25),.202,.145,plum)
            plume('Ear inset',(.39,.3*u,1.59),(.15,.58*u,2.13),.082,.119,orchid)
            ball('Eye',(.765,.266*u,1.38),(.083,.164,.083),pink)
            rod('Fang',(.794,.12*u,1.158),(.84,.13*u,.947),.049,white,.004)
        part='Wing'+side
        shoulder=bones[part];tip=bones['Tip'+side]
        rod('Leading edge',shoulder,tip,.143,coat,.091)
        if spirit:
            for j in range(6):
                a=shoulder.lerp(tip,j/6)
                plume('Coverts',a,a+V((-.59,u*.22,-.42)),.172,.174,sea)
        else:
            mesh('Inner wing',[shoulder,tip,(-.65,1.21*u,.67),(-.31,.26*u,.81)],[(0,1,2,3)],purple,False)
            rod('Spur',tip,(-.65,1.21*u,.67),.065,plum,.012)
        part='Tip'+side
        if spirit:
            for j in range(8):
                a=tip+V((-.08*j,.014*j*u,-.048*j))
                plume('Flight feather',a,a+V((-.73,(1.47-.097*j)*u,.79-.174*j)),.158,.194,mist if j%3==0 else sea)
        else:
            points=[(-.38,2.61,2.24),(-.73,2.43,1.24),(-.84,2.02,.84),(-.73,1.53,.6),(-.65,1.21,.67)]
            for i in range(len(points)-1):
                A,D=[V((x,y*u,z)) for x,y,z in points[i:i+2]]
                mid=A.lerp(D,.5).lerp(tip,.22)
                mesh('Scalloped membrane',[tip,A,mid,D],[(0,1,2),(0,2,3)],orchid if i%2 else purple,False)
                rod('Wing rib',tip,A,.061,plum,.016)
            rod('Hook',tip,tip+V((.12,.11*u,.277)),.085,white,.001)
        part='Mask'
    for f in range(1,81):
        t=(f-1)*pi/8
        wind=max(0,min(1,(f-17)/12,(38-f)/5))
        dive=max(0,min(1,(f-31)/3,(48-f)/10))
        dead=max(0,min(1,(f-65)/12))
        angles={'Body':6*sin(t)-17*wind+31*dive+40*dead,'Train':13*cos(t-.3)-14*dive,'Mask':-5*sin(t)+12*wind}
        for u,side in sides:
            angles['Wing'+side]=(u*(44*sin(t)*(1-wind)+43*wind-56*dead),0,0)
            angles['Tip'+side]=(u*(24*sin(t-.95)-32*dive),0,0)
        keyframe(f,angles,(0,0,-.115*sin(t-.81)-.44*dead))
beetle()
flyer(True)
flyer(False)

def knight(key,title,x):
    global part
    begin(key,title,x)
    guard=key=='bellguard'; hunter=key=='hunter'; dawn=key=='dawn'; dusk=key=='dusk'
    plate,edge,cloak,gem={
        'bellguard':(bronze,gold,navy,ruby),'hunter':(iron,silver,plum,pink),
        'dawn':(white,gold,red,sun),'dusk':(lapis,silver,plum,sky)}[key]
    w=.44 if hunter else .62 if guard else .54
    bone('Chest',(0,0,1.58),'Body')
    bone('Helm',(0,0,3),'Chest')
    bone('Mantle',(-.4,0,2.81),'Chest')
    for u,side in sides:
        bone('Thigh'+side,(0,u*.29,1.56),'Body')
        bone('Knee'+side,(0,.29*u,.86),'Thigh'+side)
        bone('Arm'+side,(0,u*w,2.73),'Chest')
        bone('Elbow'+side,(0,u*w,1.98),'Arm'+side)
        bone('Grip'+side,(0,u*w,1.31),'Elbow'+side)
    finish()
    ball('Waist',(0,0,1.64),(.42,.51,.44),ink)
    spin('Fauld',(0,0,1.36),[(0,w+.12,.68),(.09,w+.12,.68),(.55,w*.65,.43)],plate)
    spin('Belt',(0,0,1.72),[(0,.46,.56),(.17,.43,.52)],edge)
    part='Chest'
    spin('Breastplate',(0,0,1.86),[(0,.36,.43),(.56,w,.71),(.85,w,.62),(1.09,.35,.41)],plate)
    for j in range(3):
        trim('Chevron',[(w-.18,-.53,2.48+.19*j),(w+.03,0,2.15+.19*j),(w-.18,.53,2.48+.19*j)],.038,edge)
    ball('Cowl',(-.04,0,2.97),(.59,.65,.23),cloak)
    jewel(.58,-.16,2.89,.21,gem)
    part='Mantle'
    for j in range(-2,3):
        length=(1.75 if guard else 2.53)-.14*abs(j)
        plume('Train',(-.38,j*.18,2.87),(-1.15+.14*abs(j),j*.31,2.87-length),.32,.29,cloak if abs(j)<2 else edge)
    part='Helm'
    ball('Visor',(.07,0,3.56),(.5,.52,.58),black)
    spin('Sallet',(-.06,0,3.54),[(-.41,.44,.56,-.12),(.2,.57,.6),(.42,.48,.48),(.65,.06,.09,-.17)],plate)
    spin('Diadem',(-.06,0,3.7),[(0,.61,.63),(.12,.58,.61)],edge)
    for u,side in sides:
        plume('Burning gaze',(.6,u*.04,3.5),(.26,u*.53,3.63),.078,.076,gem)
        plume('Cheek guard',(.22,u*.48,3.77),(.33,u*.34,3.04),.18,.167,plate)
        if hunter:
            plume('Mirror crest',(.21,u*.31,3.84),(-.99,u*.79,4.36),.215,.11,silver)
            plume('Glass',(.21,u*.39,3.83),(-.78,u*.83,4.3),.118,.124,jade)
        if dusk:
            a=(.01,u*.41,3.81);k=(-.31,u*.79,4.35)
            rod('Crescent',a,k,.23,silver,.156)
            rod('Crescent',k,(.19,u*.77,4.96),.165,sky,.006)
    if dawn:
        for j in range(13):
            t=(j-6)*.28
            rod('Sunburst',(-.33,.48*sin(t),3.63+.48*cos(t)),(-.48,1.32*sin(t),3.63+1.32*cos(t)),.133,gold,.009)
    if guard:
        for j in range(5):plume('Topknot',(-.1,0,4.12),(-.35-.16*j,0,4.66-.12*j),.17,.14,red)
        for j in range(-2,3):
            rod('Grille',(.57-.026*j*j,j*.12,3.41),(.42-.026*j*j,j*.109,3.11),.045,gold)
    else:jewel(.53,0,3.84,.21,gem)
    for u,side in sides:
        part='Thigh'+side
        a=bones[part];k=bones['Knee'+side]
        rod('Thigh',a,k,.214,iron,.173)
        part='Knee'+side
        ball('Poleyn',k,(.251,.24,.216),edge)
        rod('Greave',k,k+V((0,0,-.68)),.216,plate,.139)
        ball('Boot',(.09,.29*u,.17),(.337,.213,.17),black)
        part='Arm'+side
        a=bones[part];k=bones['Elbow'+side];g=bones['Grip'+side]
        rod('Sleeve',a,k,.186,ink,.153)
        ball('Pauldron',a,(w*.76,.34,.399),plate)
        spin('Lip',a,[(-.16,w*.78,.34),(-.06,w*.8,.35)],edge)
        if not hunter:plume('Fin',a,a+V((-.38,.21*u,.55)),.15,.13,edge)
        part='Elbow'+side
        rod('Vambrace',k,g,.19,plate,.146)
        ball('Cuff',g+V((0,0,.16)),(.19,.19,.08),edge)
        part='Grip'+side
        ball('Fist',g,(.19,.189,.195),leather)
        if u==1 and not hunter:
            if guard:
                p=g+V((.24,0,0))
                spin('Kite shield',p,[(-1.02,.036,.02),(-.26,.139,.68),(.76,.16,.71),(1.11,.11,.02)],gold,8)
                spin('Enamel',p+V((.09,0,0)),[(-.82,.02,.01),(-.23,.14,.57),(.71,.14,.61),(.99,.08,.01)],iron,8)
                jewel(p.x+.25,p.y,p.z,.38,ruby)
            else:jewel(g.x+.26,g.y,g.z+.18,.23,gem)
            continue
        rod('Haft',g+V((-.42,0,0)),g+V((1.64,0,0)),.075,edge)
        ball('Pommel',g+V((-.42,0,0)),(.125,.123,.125),gem)
        if hunter:
            rod('Quillons',g+V((.22,0,-.41)),g+V((.22,0,.41)),.069,gold)
            plume('Mirror blade',g+V((.18,0,0)),g+V((2.31,0,0)),.174,.082,steel)
            rod('Reflection',g+V((.29,-.079,0)),g+V((1.87,-.048,0)),.031,pink,.002)
        elif dusk:
            p=g+V((1.83,0,0))
            jewel(*p,.285,sky)
            for j in (-1,1):
                mid=p+V((-.01,0,j*.56))
                rod('Sickle',p+V((-.47,0,0)),mid,.19,edge,.13)
                rod('Sickle',mid,p+V((.62,0,j*.4)),.132,steel,.004)
        else:
            p=g+V((1.53,0,0))
            prism('Bell hammer',p,(.32,.304,.55),bronze if guard else white)
            for j in [-1,1]:prism('Striking face',p+V((0,0,j*.48)),(.389,.37,.11),edge)
            jewel(p.x,p.y-.32,p.z,.26,gem)
    # Absolute blade pitch is compensated for the torso, arm and elbow rotations.
    for f in range(1,81):
        t=(f-1)*pi/8
        def ramp(a,b):return max(0,min(1,(f-a)/(b-a)))
        wind=ramp(17,29)-ramp(30,33)
        strike=ramp(30,33)-ramp(39,48)
        draw=ramp(49,55)-ramp(56,57)
        lunge=ramp(56,57)-ramp(61,64)
        end=ramp(65,78)
        walk=sin(t) if f<=16 else 0
        lean=(14 if hunter else 4)-21*wind+29*strike-9*draw+23*lunge+44*end
        angles={'Chest':lean,'Helm':-lean*.54+33*end,'Mantle':5+6*cos(t)+24*strike+30*lunge}
        sink=.04*abs(walk)+.14*wind+.19*strike+.16*draw+.13*lunge+.61*end
        for u,side in sides:
            step=u*walk
            knee=28*max(0,step)+32*wind+38*strike+33*draw+27*lunge+108*end
            angles['Thigh'+side]=-16*u+21*step-knee*.56-12*strike
            angles['Knee'+side]=knee
            if u<0:
                arm=9+15*step-136*wind-85*strike+35*draw-102*lunge-22*end
                elbow=-55+15*wind+41*strike-28*draw+48*lunge
                blade=(-23 if hunter else -48)-83*wind+68*strike-21*draw+48*lunge+60*end
            else:
                arm=-38+step*12+59*wind+87*strike-26*draw+96*lunge
                elbow=-46+23*wind+28*strike+19*lunge
                blade=(-54+79*strike if hunter else 0)
            angles['Arm'+side]=arm
            angles['Elbow'+side]=elbow
            angles['Grip'+side]=blade-arm-elbow-lean
        keyframe(f,angles,(-.18*wind+.39*strike-.2*draw+.34*lunge,0,-sink))
knight('bellguard','04  |  Gilded Sentinel',-2)
knight('hunter','05  |  Mirror Hunter',1.55)
knight('dawn','06  |  Regent of Dawn',5.4)
knight('dusk','07  |  Regent of Dusk',9.65)
for actor in actors.values():
    actor.animation_data.action.name=actor.name+' • motion'
    actor.select_set(False)
cam=obj('Ensemble',b.data.cameras.new('Portrait'),(4,-35,6))
cam.data.type='ORTHO';cam.data.ortho_scale=27
aim(cam,(0,0,2.6));s.camera=cam
for name,pos,power,color in [('Key',(6,-8,11),2800,(1,.85,.72)),('Fill',(-7,-6,7),1900,(.55,.71,1)),('Rim',(-2,5,8),3600,(.62,.83,1))]:
    light=obj(name,b.data.lights.new(name,'AREA'),pos)
    light.data.energy=power;light.data.size=10;light.data.color=color;aim(light,(0,0,2))
s.render.resolution_x=1620;s.render.resolution_y=540
s.frame_start=1;s.frame_end=80
for f,title in [(1,'Travel'),(17,'Prepare'),(33,'Strike'),(41,'Recover'),(49,'Draw'),(57,'Lunge'),(65,'Defeat')]:
    s.timeline_markers.new(title,frame=f)
s.frame_set(1)
s.render.filepath='//renders/cast_'
b.data.texts.load(str(base/'cast.py'),internal=True)
for area in b.context.screen.areas:
    if area.type=='VIEW_3D':
        sp=area.spaces.active
        sp.overlay.show_overlays=False
        sp.shading.color_type='MATERIAL'
        sp.region_3d.view_perspective='CAMERA'
        sp.region_3d.view_camera_zoom=9
b.ops.wm.save_as_mainfile(filepath=str(base/'Cast.blend'),compress=True)
