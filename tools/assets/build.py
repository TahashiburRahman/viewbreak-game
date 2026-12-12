import bpy, math, json
from mathutils import Vector
from pathlib import Path
OUT=Path(__file__).parent
palette=dict(ink='#17232a', slate='#30454e', teal='#207d78', foam='#70d9ca', amber='#ffb454', hide='#bf7b59', paper='#fee3b7', rust='#a75136')
def rgb(c):
    def lin(i): return ((i+.055)/1.055)**2.4 if i>.04045 else i/12.92
    return tuple(lin(int(palette[c][i:i+2],16)/255) for i in (1,3,5))+(1,)
def begin():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
def empty(n,p=None, xyz=(0,0,0)):
    o=bpy.data.objects.new(n,None); bpy.context.collection.objects.link(o); o.parent=p;o.location=(xyz[0],-xyz[1],xyz[2]);return o
parts={}
def mark(o,p,c,name):
    o.name=name;o.parent=p
    m=o.data; a=m.color_attributes.new(name='DispatchColor',type='BYTE_COLOR',domain='CORNER')
    for e in a.data: e.color=rgb(c)
    m.color_attributes.active_color=a
    parts.setdefault(p,[]).append(o)
    return o
def box(p,n,loc,dim,c,b=.02,angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(loc[0],-loc[1],loc[2]))
    o=bpy.context.object;o.dimensions=dim
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if b:
        mod=o.modifiers.new('Cut edges','BEVEL');mod.width=b;mod.segments=1
        bpy.ops.object.modifier_apply(modifier=mod.name)
    o.rotation_euler.y=angle
    return mark(o,p,c,n)
def loft(p,n,rings,c):
    vertices=[]; faces=[]
    for z,x,y,xx,yy in rings:
        for a in range(8):
            t=(a+.5)*math.tau/8
            vertices.append((xx+x*math.cos(t),-yy-y*math.sin(t),z))
    faces.append(tuple(reversed(range(8))))
    for k in range(len(rings)-1):
        a=k*8
        for i in range(8):
            j=(i+1)%8;faces.append((a+i,a+j,a+j+8,a+i+8))
    faces.append(tuple(range(len(vertices)-8,len(vertices))))
    m=bpy.data.meshes.new(n);m.from_pydata(vertices,[],[tuple(reversed(f)) for f in faces]);m.update()
    o=bpy.data.objects.new(n,m);bpy.context.collection.objects.link(o)
    return mark(o,p,c,n)
def finish(filename):
    mat=bpy.data.materials.get('Dispatch matte') or bpy.data.materials.new('Dispatch matte')
    mat.use_nodes=True
    nodes=mat.node_tree.nodes
    if not nodes.get('Dispatch vertex colors'):
        n=nodes.new('ShaderNodeVertexColor');n.name='Dispatch vertex colors'; n.layer_name='DispatchColor'
        mat.node_tree.links.new(n.outputs['Color'],nodes.get('Principled BSDF').inputs['Base Color'])
        nodes.get('Principled BSDF').inputs['Roughness'].default_value=.82
    for p,group in parts.items():
        bpy.ops.object.select_all(action='DESELECT')
        for o in group:o.select_set(True)
        bpy.context.view_layer.objects.active=group[0]
        if len(group)>1:bpy.ops.object.join()
        o=group[0];o.name=p.name+'_Surface';o.data.materials.clear();o.data.materials.append(mat)
    bpy.ops.export_scene.gltf(filepath=str(OUT/filename),export_format='GLB',export_yup=True,export_animations=False)
    parts.clear()
begin()
root=empty('Courier');body=empty('Body',root)
loft(body,'Motorcycle-cut jacket',[(.94,.164,.111,0,0),(1.08,.213,.145,0,0),(1.29,.24,.135,0,0),(1.36,.127,.098,0,0)],'teal')
loft(body,'Hip',[(.815,.169,.101,0,0),(.973,.17,.118,0,0)],'slate')
box(body,'Courier harness',(-.027,-.137,1.168),(.052,.024,.375),'paper',.009,-.32)
box(body,'ID fob',(-.09,-.164,1.137),(.058,.025,.082),'amber',.009)
box(body,'Back dispatch pack',(.026,.168,1.143),(.305,.175,.325),'ink',.035)
box(body,'Pack cap',(.026,.17,1.308),(.26,.16,.052),'amber',.02)
box(body,'Packet',(.063,.266,1.145),(.137,.022,.177),'rust',.017)
box(body,'Belt buckle',(.0,-.12,.95),(.085,.033,.05),'ink',.009)
head=empty('Head',body,(0,0,1.46))
loft(head,'Face',[(-.027,.089,.076,0,0),(.018,.112,.096,0,0),(.124,.117,.103,0,0),(.204,.103,.092,0,0)],'hide')
loft(head,'Helmet',[(.114,.121,.113,0,.012),(.21,.132,.122,0,.015),(.277,.099,.100,0,.019),(.285,.062,.075,0,.019)],'amber')
box(head,'Smoked courier visor',(0,-.098,.113),(.214,.033,.088),'ink',.017)
box(head,'Visor signal',(0,-.119,.122),(.139,.008,.013),'foam',.003)
for side,s in ((-1,'L'),(1,'R')):
    box(head,'Ear cover',(side*.106,.012,.121),(.052,.091,.119),'slate',.018)
    arm=empty('Arm'+s,body,(side*.232,0,1.30))
    loft(arm,'Jacket sleeve',[(-.385,.057,.065,side*.04,0),(-.255,.066,.068,side*.027,0),(-.059,.086,.088,side*.009,0),(.039,.071,.075,0,0)],'teal')
    box(arm,'Signal shoulder',(side*.061,0,-.022),(.097,.149,.115),'amber' if s=='L' else 'slate',.021)
    box(arm,'Cuff',(side*.048,0,-.362),(.132,.130,.061),'ink',.012)
    box(arm,'Glove',(side*.048,-.014,-.425),(.092,.099,.106),'hide',.016)
    if s=='R': empty('Grip',arm,(.035,-.068,-.439))
    leg=empty('Leg'+s,body,(side*.104,0,.84))
    loft(leg,'Trouser',[(-.333,.068,.080,side*.014,0),(-.245,.082,.089,side*.008,0),(.044,.097,.103,0,.023)],'slate')
    box(leg,'Side pocket',(side*.062,0,-.136),(.083,.157,.139),'ink',.024)
    shin=empty('Shin',leg,(side*.014,-.008,-.355))
    loft(shin,'Gaiter',[(-.377,.06,.068,0,0),(-.167,.061,.072,0,0),(.026,.075,.076,0,0)],'slate')
    box(shin,'Kneepad',(0,-.075,-.013),(.118,.042,.106),'teal',.012)
    box(shin,'Boot',(0,-.052,-.409),(.143,.251,.129),'ink',.023)
    box(shin,'Sole',(0,-.051,-.468),(.148,.259,.034),'slate',.009)
finish('courier.glb')
begin()
p=empty('TransitBarrier')
box(p,'Battered plinth',(0,0,.11),(2.48,.57,.22),'ink',.07)
loft(p,'Transit battery',[(.18,1.23,.31,0,0),(.31,1.19,.29,0,0),(.78,1.13,.19,0,0),(.92,.99,.16,0,0)],'slate')
box(p,'Cap rail',(0,0,.91),(2.07,.30,.11),'paper',.035)
for side in (-1,1):
    for x in (-.67,0,.67):
        box(p,'Amber hazard slash',(x,side*.231,.52),(.17,.034,.43),'amber',.006,-.39)
    box(p,'Foot',(side*.91,0,.075),(.26,.72,.15),'rust',.025)
finish('transit_barrier.glb')
begin()
p=empty('SignalRelay')
box(p,'Mount',(0,0,.1),(.94,.77,.20),'ink',.056)
box(p,'Column',(0,0,.82),(.51,.44,1.48),'slate',.06)
box(p,'Relay shell',(0,0,1.189),(.59,.51,.498),'paper',.065)
box(p,'Status glass',(0,-.244,1.2),(.44,.041,.34),'ink',.025)
for i,x in enumerate((-.11,0,.11)):
    box(p,'Signal LED',(x,-.269,1.2),(.049,.018,.134),'foam' if i!=2 else 'amber',.006)
box(p,'Relay crown',(0,0,1.46),(.61,.5,.12),'teal',.04)
box(p,'Antenna',(.15,.03,1.62),(.047,.047,.33),'slate',.008)
box(p,'Antenna tip',(.15,.03,1.785),(.09,.068,.064),'foam',.012)
finish('signal_relay.glb')
begin()
p=empty('PowerCrate')
box(p,'Crate',(0,0,.37),(1.17,.88,.74),'slate',.07)
for x in (-.42,.42):
    box(p,'Foot',(x,0,.055),(.19,.92,.11),'ink',.02)
    box(p,'Shock hoop',(x,0,.422),(.115,.919,.704),'teal',.027)
box(p,'Cell cover',(0,0,.75),(.62,.51,.067),'ink',.017)
for x in (-.2,0,.2):
    box(p,'Charge tread',(x,0,.793),(.055,.33,.022),'amber',.005,.09)
box(p,'Power jack',(0,-.444,.389),(.284,.048,.201),'ink',.027)
box(p,'Power latch',(0,-.473,.39),(.17,.025,.05),'foam',.009)
finish('power_crate.glb')
# Blender object names are scene-unique; glTF/Godot permit identical names under different parents.
import struct
f=OUT/'courier.glb'
b=f.read_bytes()
n=struct.unpack_from('<I',b,12)[0]
d=json.loads(b[20:20+n])
for node in d['nodes']:
    if node['name']=='Shin.001': node['name']='Shin'
a=json.dumps(d,separators=(',',':')).encode()
a+=b' '*((-len(a))%4)
tail=b[20+n:]
f.write_bytes(struct.pack('<4sII',b'glTF',2,20+len(a)+len(tail))+struct.pack('<I4s',len(a),b'JSON')+a+tail)
