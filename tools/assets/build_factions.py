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
palette.update(ink='#101929',steel='#354558',glint='#93aebe',signal='#ff5921',ice='#31f5fa',white='#ebfff9',wine='#511e69',pulp='#be4cc7',toxic='#d4ff53',bone='#ffe7ba',moss='#3c6058',sage='#99bc75',spore='#ffbe33',scar='#9c3224',rock='#302356',fault='#8354cc',lode='#ff52a8')
def rod(p,a,b,r,t,c,N=7):
    u,v=[Vector((x,-y,z)) for x,y,z in (a,b)]
    bpy.ops.mesh.primitive_cone_add(vertices=N,radius1=r,radius2=t,depth=(u-v).length,location=(u+v)/2)
    ob=bpy.context.object;ob.rotation_euler=(v-u).to_track_quat('Z','Y').to_euler()
    mark(ob,p,c,'Segment')
def pearl(p,pos,scale,c):
    x,y,z=pos
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=1,location=(x,-y,z))
    ob=bpy.context.object;ob.scale=scale;mark(ob,p,c,'Facet')
def plate(p,pos,d,c,t=0):box(p,'Cut',pos,d,c,.026,t)
def shell(p,c,*R):loft(p,'Carapace',R,c)
for k in range(4):
    begin()
    b=empty('Body',empty('Faction'))
    h=empty('Head',b,(0,[-.18,-.13,-.255,-.13][k],[.99,1.35,1.23,1.27][k]))
    if k==0:
        shell(b,'steel',(.52,.22,.25,0,0),(.71,.405,.44,0,.025),(.96,.34,.34,0,.04),(1.19,.208,.195,0,.13))
        plate(b,(0,.16,1.185),(.26,.31,.08),'signal')
        for y in (.08,.16,.24):plate(b,(0,y,1.23),(.18,.035,.02),'ink')
        for y,r,c in [(.09,.303,'glint'),(-.10,.27,'ink'),(-.20,.20,'ice'),(-.23,.147,'ink'),(-.26,.087,'white')]:
            rod(h,(0,y,0),(0,y-.095,0),r,r*.96,c,12)
        plate(h,(0,-.095,.25),(.47,.28,.072),'signal')
        rod(b,(.20,.21,1.09),(.25,.27,1.5),.026,.014,'ink')
        plate(b,(.25,.27,1.5),(.055,.06,.09),'ice')
    if k==1:
        shell(b,'wine',(.73,.185,.14,0,.11),(.99,.102,.095,0,.04),(1.23,.275,.14,0,0),(1.34,.13,.09,0,0))
        pearl(b,(0,-.14,1.16),(.085,.064,.16),'toxic')
        shell(h,'bone',(-.13,.04,.06,0,-.15),(.04,.18,.19,0,0),(.2,.23,.19,.042,.1),(.32,.13,.13,.2,.29),(.45,.008,.01,.54,.52))
        shell(h,'pulp',(.11,.19,.20,0,.016),(.21,.24,.18,.055,.105),(.36,.147,.135,.235,.29),(.46,.005,.006,.54,.52))
        pearl(h,(0,-.138,.029),(.162,.092,.08),'ink')
        pearl(h,(0,-.224,.025),(.039,.027,.078),'toxic')
        for j in range(3):rod(h,(.11+j*.09,.2+j*.06,.28+j*.05),(.01+j*.135,.43+j*.1,.49-j*.005),.075,.004,'wine')
        rod(b,(0,.13,.8),(-.3,.52,.5),.098,.046,'pulp')
        rod(b,(-.3,.52,.5),(-.56,.57,.72),.048,.003,'toxic')
    if k==2:
        shell(b,'moss',(.58,.164,.16,0,0),(.91,.285,.195,0,.02),(1.22,.379,.286,0,.034),(1.42,.169,.151,-.08,.12))
        for j in range(5):
            x,y,z,r=[(-.16,.16,1.39,.176),(.092,.24,1.37,.14),(-.29,.014,1.34,.114),(-.048,.052,1.53,.081),(.24,.104,1.29,.105)][j]
            pearl(b,(x,y,z),(r,r,r),'scar')
            pearl(b,(x,y,z+r*.55),(r*.93,r*.98,r*.64),'spore')
        pearl(h,(0,0,.015),(.18,.206,.199),'sage')
        pearl(h,(0,-.15,-.079),(.152,.11,.112),'ink')
        for i in range(5):rod(h,((i-2)*.047,-.23,-.032),((i-2)*.048,-.252,-.11+(i%2)*.037),.022,.002,'bone')
        plate(h,(0,-.178,.05),(.292,.059,.066),'scar',-.13)
        plate(b,(.066,-.218,1.01),(.096,.043,.308),'bone',-.5)
    if k==3:
        shell(b,'rock',(.59,.19,.16,0,0),(.82,.252,.19,0,.016),(1.23,.43,.262,0,.048),(1.38,.205,.15,0,.053))
        plate(b,(0,-.224,1.054),(.31,.13,.31),'fault',.785)
        plate(b,(0,-.30,1.054),(.199,.064,.199),'lode',.785)
        plate(b,(0,-.346,1.054),(.102,.034,.102),'white',.785)
        shell(h,'ink',(-.073,.12,.119,0,0),(.17,.208,.166,0,0),(.32,.04,.075,0,.103))
        plate(h,(0,-.151,.127),(.23,.03,.04),'lode')
        for j in range(3):plate(h,(0,-.012,.39+j*.093),(.087-j*.02,.076,.087-j*.02),'lode',.785)
    for s in (-1,1):
        side='L' if s<0 else 'R'
        A=empty('Arm'+side,b,([.24,.227,.285,.316][k]*s,[-.177,0,0,0][k],[.73,1.224,1.149,1.186][k]))
        L=empty('Leg'+side,b,([.24,.126,.151,.159][k]*s,[.224,.085,0,0][k],[.73,.795,.656,.69][k]))
        S=empty('Shin' if s<0 else 'ShinR',L,([.28,.053,.062,.05][k]*s,[.17,.14,.024,0][k],[-.081,-.36,-.313,-.338][k]))
        if k==0:
            for p,q,t in [(A,A,-1),(L,S,1)]:
                v=(s*.28,.17*t,-.081);e=(0,0,0) if p!=q else v
                rod(p,(0,0,0),v,.097,.113,'ink')
                plate(p,(s*.14,.073*t,.017),(.304,.186,.135),'signal',s*.19)
                x,y,z=e;d=(x+.084*s,y+t*.107,z-.351)
                rod(q,e,d,.10,.055,'steel')
                rod(q,d,(x+.037*s,y+.159*t,z-.649),.068,.016,'ink')
                pearl(q,e,(.102,.092,.11),'glint')
                rod(q,e,(x+.029*s,y+.042*t,z-.14),.109,.085,'ice')
            plate(b,(s*.26,.105,1.05),(.116,.44,.156),'glint',s*.44)
        if k==1:
            rod(A,(0,0,0),(.14*s,.082,-.284),.072,.048,'wine')
            rod(A,(.14*s,.082,-.284),(.24*s,-.114,-.469),.109,.024,'bone')
            rod(A,(0,0,0),(.39*s,.28,.117 if s<0 else -.18),.117,.003,'pulp')
            for j in range(2):rod(A,(.24*s,-.114,-.469),((.18+j*.107)*s,-.227,-.607),.032,.001,'toxic')
            rod(L,(0,0,0),(.053*s,.14,-.36),.116,.056,'wine')
            rod(S,(0,0,0),(.059*s,-.128,-.435),.096,.016,'bone')
            rod(S,(0,0,0),(.11*s,.18,.028),.068,.002,'pulp')
        if k==2:
            pearl(h,(.076*s,-.211,.05+.009*s),(.032,.025,.028),'spore')
            rod(A,(0,0,0),(.105*s,-.054,-.41),.171,.116,'sage')
            pearl(A,(.038*s,.015,-.044),(.162,.192,.183),'moss')
            rod(A,(.108*s,-.053,-.376),(.092*s,-.355,-.66),.171,.122,'moss')
            rod(A,(.108*s,-.157,-.472),(.103*s,-.223,-.54),.174,.16,'bone')
            for j in range(3):rod(A,((.025+j*.072)*s,-.336,-.637),((.014+j*.079)*s,-.462,-.82+.04*j),.043,.014,'sage')
        if k==3:
            plate(A,(.081*s,0,.093),(.316,.415,.607),'fault',s*.375)
            plate(A,(.081*s,-.172,.093),(.285,.132,.527),'rock',s*.375)
            plate(A,(.09*s,-.243,.108),(.036,.024,.314),'lode',s*.375)
            rod(A,(.02*s,.103,.266),(.293*s,.239,.668),.116,.005,'bone')
            plate(A,(.173*s,.059,.542),(.121,.121,.121),'lode',.77)
            plate(A,(.089*s,0,-.398),(.252,.31,.303),'rock',-.13*s)
            plate(A,(.089*s,0,-.596),(.201,.253,.063),'lode')
            plate(A,(.089*s,-.04,-.729),(.225,.296,.164),'fault',.14*s)
        if k>=2:
            c='ink' if k==2 else 'rock'
            rod(L,(0,0,0),(.06*s,.02,-.326),.138,.103,c)
            plate(S,(0,0,-.125),(.19,.213,.292),c)
            plate(S,(0,-.044,-.279),(.212,.323,.128),'ink')
            plate(S,(0,-.102,-.032),(.172,.091,.127),'sage' if k==2 else 'fault')
    finish(['robot','alien','zombie','monster'][k]+'.glb')
