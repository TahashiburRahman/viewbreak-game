import bpy, math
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
# Coordinate space: x across, y back, z up. Keep the eight rigid pivots
# compatible with Roster._figure and the existing enemy hit envelopes.
palette.update(ink='#141f2b',steel='#36475a',shadow='#27303e',metal='#78929d',light='#becacd',
    enamel='#dddaca',copper='#cf5528',bolt='#f7a544',glass='#1b8586',cyan='#76e3d4',hot='#fffbd0',
    shell='#704059',gill='#ac4d59',veil='#e29c79',edge='#ffdc98',chitin='#222039',
    wax='#476366',pale='#92a677',coat='#2c4344',bandage='#c1b896',crust='#752b21',cap='#b5491a',
    amber='#ef8930',coal='#211c2f',slate='#473f5a',mica='#9786b1',quartz='#ab8e8b',magma='#ee6232',
    shard='#d53d45',heart='#fec14b',pit='#080f19',fever='#ffe192')
def frond(p,c,*points):
    # Crooked, tapered spans; each perpendicular section carries a ridge.
    vertices=[];faces=[]
    for i,(x,y,z,u,v) in enumerate(points):
        a=points[max(i-1,0)];b=points[min(i+1,len(points)-1)]
        angle=math.atan2(b[2]-a[2],b[0]-a[0])
        for dx,dy in ((1,0),(.43,-.83),(-.5,-1),(-1,0),(-.44,.83),(.44,.8)):
            vertices.append((x+u*dx*math.sin(angle),-y-v*dy,z-u*dx*math.cos(angle)))
    for k in range(len(points)-1):
        for i in range(6):
            j=(i+1)%6
            faces.append((6*k+i,6*k+j,6*k+6+j,6*k+6+i))
    faces.extend([tuple(reversed(range(6))),tuple(range(len(vertices)-6,len(vertices)))])
    m=bpy.data.meshes.new('Ridge');m.from_pydata(vertices,[],faces);m.update()
    ob=bpy.data.objects.new('Ridge',m);bpy.context.collection.objects.link(ob)
    mark(ob,p,c,'Ridge')
def cap(p,x,y,z,r,tilt):
    shell(p,'crust',(z-r*.38,.48*r,.43*r,x,y),(z,r,r*.84,x+tilt*r,y))
    shell(p,'edge',(z-.022,r,r*.84,x+tilt*r,y),(z+.024,r,r*.86,x+tilt*r,y))
    shell(p,'cap',(z+.024,r,r*.86,x+tilt*r,y),(z+r*.47,r*.72,.63*r,x+tilt*r*.7,y),(z+r*.64,r*.2,r*.2,x,y))
def robot(b,h):
    # Floodline: weathered rescue drone. The iris is the only luminous mass.
    shell(b,'shadow',(.54,.22,.22,0,0),(.71,.38,.42,0,.03),(.99,.35,.37,0,.055),(1.1,.22,.18,0,.08))
    shell(b,'copper',(.66,.33,.38,0,.02),(.73,.37,.44,0,.015),(.80,.36,.42,0,.05))
    shell(b,'metal',(.98,.31,.36,0,.046),(1.145,.289,.344,0,.055),(1.24,.21,.245,0,.065))
    for t in range(4):
        plate(b,(0,.012+t*.071,1.243),(.31,.043,.025),'ink')
    for y,r,t,d,c in [(.11,.27,.319,.16,'metal'),(-.05,.319,.282,.116,'steel'),(-.16,.287,.267,.06,'enamel'),(-.218,.248,.235,.03,'pit'),(-.248,.18,.146,.043,'glass'),(-.29,.145,.106,.026,'cyan'),(-.315,.105,.08,.02,'hot')]:
        rod(h,(0,y,0),(0,y-d,0),r,t,c,12)
    plate(h,(0,-.134,.249),(.465,.26,.092),'copper')
    for s in [-1,1]:
        plate(b,(s*.305,.116,1.032),(.13,.47,.24),'enamel',s*.34)
        plate(b,(s*.34,.24,1.14),(.063,.12,.051),'ink')
        rod(b,(s*.27,.19,1.12),(s*.35,.29,1.41 if s>0 else 1.31),.041,.023,'shadow')
def crab(s,A,L,S):
    for p,q,t in [(A,A,-1),(L,S,1)]:
        # Back joint is at (.28,.17,-.081). Visible knee is raised above its pivot.
        v=(s*.28,.17*t,-.081);e=(0,0,0) if p!=q else v
        rod(p,(0,0,0),v,.094,.089,'ink')
        rod(p,(0,0,0),(.29*s,.17*t,.11),.125,.09,'steel')
        x,y,z=e
        shell(q,'metal',(z-.118,.1,.125,x+.035*s,y),(z+.014,.139,.164,x,y),(z+.227,.099,.131,x+.018*s,y))
        shell(q,'copper',(z+.086,.152,.17,x+.012*s,y),(z+.211,.127,.15,x+.017*s,y),(z+.274,.052,.067,x+.047*s,y+.02*t))
        rod(q,(x,y-.144,z+.025),(x,y-.181,z+.025),.079,.063,'ink',8)
        rod(q,(x,y-.179,z+.025),(x,y-.188,z+.025),.04,.04,'light',8)
        d=(x+.121*s,y+t*.09,z-.307)
        rod(q,e,d,.113,.061,'steel')
        rod(q,d,(x+.059*s,y+.167*t,z-.64),.078,.032,'ink')
        rod(q,d,(x+.103*s,y+.12*t,z-.434),.08,.073,'metal')
        plate(q,(x+.057*s,y+.18*t,z-.611),(.111,.18,.076),'shadow')
def alien(b,h):
    # Falling Signal: manta raider, high-brow mask with recessed cheek gills.
    shell(b,'chitin',(.7,.194,.14,0,.09),(.93,.122,.12,0,.04),(1.17,.255,.18,0,0),(1.36,.125,.1,0,0))
    for i in range(3):
        shell(b,'shell',(.8+.096*i,.115+.026*i,.14,0,.032),(.907+.096*i,.158+.026*i,.16,0,.047))
    pearl(b,(0,-.141,1.121),(.109,.079,.185),'edge')
    pearl(b,(0,-.184,1.13),(.065,.045,.137),'hot')
    shell(h,'chitin',(-.157,.023,.034,0,-.146),(.046,.187,.18,0,-.018),(.216,.193,.18,0,.06),(.28,.084,.081,0,.09))
    shell(h,'veil',(.088,.174,.193,0,.007),(.201,.254,.235,0,.068),(.30,.18,.171,0,.172),(.43,.077,.081,0,.326),(.49,.006,.006,0,.529))
    for s in (-1,1):
        frond(h,'shell',(0,-.185,.092,.052,.053),(.175*s,-.074,.174,.11,.109),(.314*s,.07,.219,.091,.104),(.495*s,.31,.431,.006,.004))
        frond(h,'edge',(.021*s,-.178,.004,.018,.032),(.145*s,-.142,.063,.031,.028),(.237*s,-.082,.117,.004,.012))
        frond(h,'gill',(.122*s,-.065,.052,.064,.086),(.14*s,-.119,-.126,.048,.057),(.039*s,-.19,-.234,.003,.006))
        for i in range(3):
            frond(b,'veil',(.04*s,-.152,1.135-i*.07,.026,.03),((.218-i*.016)*s,-.08,1.23-i*.076,.052,.055),((.23-i*.02)*s,.121,1.29-i*.09,.018,.018))
    frond(b,'shell',(0,.11,.806,.112,.08),(-.233,.421,.56,.073,.061),(-.491,.49,.494,.049,.047),(-.615,.431,.65,.006,.008))
def mantis(s,A,L,S):
    frond(A,'chitin',(0,0,0,.099,.087),(.179*s,.1,-.17,.06,.067),(.255*s,.031,-.357,.076,.059))
    frond(A,'shell',(-.032*s,0,.002,.115,.133),(.24*s,.097,.04,.112,.187),(.415*s,.184,-.127,.067,.128),(.517*s,.26,-.355,.003,.008))
    frond(A,'veil',(.063*s,-.099,.036,.065,.05),(.217*s,-.083,.065,.086,.044),(.39*s,.041,-.09,.023,.035),(.495*s,.199,-.315,.004,.003))
    frond(A,'edge',(.241*s,.047,-.239,.054,.079),(.306*s,-.07,-.419,.093,.114),(.225*s,-.164,-.626,.052,.06),(.079*s,-.26,-.716,.002,.004))
    frond(A,'gill',(.304*s,-.18,-.416,.045,.027),(.354*s,-.144,-.527,.03,.02),(.327*s,-.149,-.649,.002,.003))
    rod(L,(0,0,0),(.053*s,.14,-.36),.117,.05,'shell')
    frond(S,'chitin',(0,0,.055,.088,.1),(.045*s,-.071,-.17,.063,.084),(.032*s,-.105,-.41,.036,.05))
    rod(S,(0,0,0),(.096*s,.194,.121),.071,.003,'veil')
    frond(S,'veil',(.028*s,-.14,-.295,.021,.015),(.036*s,-.112,-.117,.045,.016),(-.017*s,-.071,.025,.007,.023))
    rod(S,(.032*s,-.105,-.389),(.047*s,-.281,-.412),.049,.019,'edge')
def clinic(b,h):
    # Cinder Clinic: raincoat hanging off one shoulder, split collar and comb fungus.
    shell(b,'coat',(.48,.244,.186,.015,0),(.76,.206,.167,0,-.012),(1.15,.361,.242,0,.039),(1.36,.293,.225,-.114,.076),(1.429,.154,.144,-.162,.121))
    shell(b,'wax',(.62,.246,.187,.015,0),(.72,.231,.184,0,.017))
    for i in range(3):
        frond(b,'coat',((.13*i-.139),-.15,.572,.069,.054),((.13*i-.147),-.16,.307+i*.062,.005,.022))
    shell(h,'pale',(-.195,.101,.105,-.024,-.06),(-.047,.175,.18,-.005,-.017),(.121,.204,.185,.002,.009),(.203,.136,.129,-.022,.054))
    pearl(h,(-.007,-.166,-.092),(.127,.076,.108),'pit')
    for i in range(4):rod(h,((i-1.5)*.042,-.22,-.045),((i-1.5)*.041,-.237,-.085+(i%2)*.021),.024,.003,'enamel')
    for s in (-1,1):
        frond(h,'pit',(.004*s,-.167,.02,.024,.028),(.084*s,-.156,.049-.021*s,.063,.048),(.175*s,-.11,.086-.023*s,.019,.015))
        frond(h,'fever',(.017*s,-.193,.019,.004,.009),(.083*s,-.204,.043-.011*s,.019,.011),(.135*s,-.177,.059-.008*s,.004,.007))
        frond(h,'wax',(.004*s,-.197,.042,.027,.028),(.112*s,-.175,.098-.019*s,.041,.038),(.175*s,-.089,.116-.022*s,.007,.015))
        frond(b,'bandage',(.244*s,-.154,1.237,.077,.049),(.128*s,-.203,.963,.06,.036),(.054*s,-.188,.841,.028,.03))
    plate(b,(0,-.205,.929),(.181,.06,.153),'enamel',-.222)
    plate(b,(0,-.242,.927),(.081,.021,.078),'cap',-.222)
    rod(b,(-.206,.109,1.361),(-.122,.103,1.641),.121,.075,'crust')
    for x,y,z,r,t in [(-.194,.056,1.339,.308,-.25),(-.238,.089,1.498,.236,-.53),(-.122,.103,1.624,.149,-.41),(.119,.16,1.296,.181,.5),(-.303,-.119,1.277,.157,-.54),(-.239,.261,1.23,.22,-.4)]:
        cap(b,x,y,z,r,t)
def infected(s,A,L,S):
    rise=.26 if s<0 else -.11
    elbow=(.151*s,-.085,-.302+rise*.42)
    wrist=(.176*s,-.398,-.659+rise)
    rod(A,(0,0,0),elbow,.143,.117,'wax')
    pearl(A,(.049*s,.011,-.061),(.183,.194,.191),'coat')
    rod(A,elbow,wrist,.17 if s<0 else .13,.081,'coat')
    rod(A,elbow,(.152*s,-.16,-.392+rise*.54),.176 if s<0 else .135,.152,'bandage')
    pearl(A,wrist,(.114,.099,.115),'pale')
    if s<0:
        cap(A,-.178,-.156,-.12,.17,-.4)
        cap(A,-.152,-.331,-.241,.122,-.4)
    for i in range(3):
        frond(A,'pale',((.096+i*.074)*s,-.417,wrist[2]-.01,.043,.044),((.063+i*.096)*s,-.508,wrist[2]-.116+i*.018,.032,.028),((.068+i*.092)*s,-.56,wrist[2]-.206+i*.038,.009,.014))
    rod(L,(0,0,0),(.062*s,.024,-.31),.121,.101,'shadow')
    rod(S,(0,0,.043),(.021*s,0,-.241),.103,.08,'wax')
    rod(S,(0,0,-.127),(.018*s,0,-.191),.109,.094,'bandage')
    plate(S,(.025*s,-.054,-.267),(.193,.298,.146),'ink',s*.066)
def rift(b,h):
    # Signal Fault: obsidian geode with exposed amber seam, hewn stone mantle.
    shell(b,'coal',(.554,.211,.179,0,.019),(.782,.277,.199,0,.025),(1.164,.398,.249,0,.015),(1.362,.244,.181,0,.017))
    shell(h,'slate',(-.076,.172,.133,0,.007),(.107,.229,.19,0,.01),(.28,.146,.119,-.059,.011),(.358,.044,.062,-.036,.052))
    pearl(h,(0,-.158,.068),(.142,.052,.12),'pit')
    plate(h,(0,-.21,.074),(.063,.031,.131),'heart',-.093)
    pearl(b,(0,-.205,1.029),(.176,.132,.235),'shard')
    pearl(b,(0,-.279,1.049),(.121,.119,.179),'magma')
    frond(b,'hot',(-.034,-.367,.916,.01,.015),(.017,-.402,1.041,.065,.023),(-.017,-.373,1.172,.007,.013))
    for s in (-1,1):
        frond(h,'mica',(.038*s,-.195,.14,.042,.048),(.147*s,-.104,.203,.084,.09),(.204*s,-.014,.425-.063*s,.004,.001))
        frond(b,'slate',(.014*s,-.211,.611,.051,.084),(.204*s,-.18,.905,.114,.142),(.284*s,-.141,1.137,.103,.156),(.221*s,-.07,1.294,.063,.06))
        frond(b,'mica',(.016*s,-.262,.745,.031,.049),(.167*s,-.297,.918,.057,.042),(.191*s,-.24,1.128,.017,.03))
        frond(b,'mica',(.058*s,-.219,1.158,.022,.048),(.24*s,-.205,1.266,.092,.115),(.336*s,-.06,1.371,.064,.062))
        frond(b,'shard',(.037*s,-.199,.548,.014,.022),(.061*s,-.259,.718,.027,.028),(.015*s,-.278,.852,.015,.019))
def colossus(s,A,L,S):
    frond(A,'coal',(-.077*s,.02,0,.152,.186),(.173*s,0,-.146,.162,.169),(.181*s,-.01,-.422,.09,.107))
    frond(A,'slate',(-.022*s,.021,-.06,.17,.199),(.159*s,.039,.106,.199,.204),(.327*s,.081,.364,.099,.109),(.274*s,.109,.681-.072*s,.005,.004))
    frond(A,'mica',(.004*s,-.128,.047,.106,.09),(.139*s,-.158,.208,.121,.123),(.251*s,-.082,.357,.061,.069),(.259*s,.018,.58-.06*s,.003,.004))
    frond(A,'shard',(.078*s,-.197,.017,.011,.023),(.185*s,-.228,.185,.031,.033),(.199*s,-.201,.238,.009,.019))
    frond(A,'quartz',(.104*s,-.264,.201,.012,.015),(.217*s,-.154,.318,.028,.029),(.28*s,-.061,.524-.059*s,.003,.013))
    frond(A,'slate',(.126*s,.142,.048,.141,.166),(.342*s,.135,.101,.127,.111),(.498*s,.148,.224,.004,.01))
    rod(A,(.17*s,-.019,-.297),(.169*s,-.049,-.492),.107,.091,'shard')
    shell(A,'slate',(-.733,.145,.158,.136*s,-.161),(-.565,.204,.216,.16*s,-.11),(-.394,.167,.157,.167*s,-.054),(-.315,.109,.109,.24*s,-.069))
    frond(A,'mica',(.026*s,-.169,-.667,.042,.046),(.173*s,-.257,-.548,.11,.094),(.291*s,-.146,-.217,.006,.012))
    for i in range(3):
        frond(A,'coal',((.046+i*.101)*s,-.184,-.636,.062,.078),((.039+i*.104)*s,-.202,-.824+i*.027,.051,.069),((.009+i*.097)*s,-.127,-.905+i*.021,.007,.012))
    rod(L,(0,0,0),(.05*s,0,-.34),.144,.107,'coal')
    shell(S,'slate',(-.331,.161,.197,.026*s,-.037),(-.239,.136,.138,.022*s,-.017),(-.065,.118,.129,.027*s,0),(.065,.148,.174,.02*s,0))
    frond(S,'mica',(.016*s,-.151,-.159,.037,.042),(.018*s,-.158,.012,.096,.054),(.091*s,-.079,.147,.011,.017))
    shell(S,'coal',(-.352,.164,.227,.028*s,-.072),(-.274,.15,.216,.026*s,-.069),(-.186,.107,.117,.02*s,-.019))
for k,name in enumerate(('robot','alien','zombie','monster')):
    begin()
    b=empty('Body',empty('Faction'))
    h=empty('Head',b,(0,[-.18,-.13,-.255,-.13][k],[.99,1.35,1.23,1.27][k]))
    [robot,alien,clinic,rift][k](b,h)
    for s in (-1,1):
        side='L' if s<0 else 'R'
        A=empty('Arm'+side,b,([.24,.227,.285,.316][k]*s,[-.177,0,0,0][k],[.73,1.224,1.149,1.186][k]))
        L=empty('Leg'+side,b,([.24,.126,.151,.159][k]*s,[.224,.085,0,0][k],[.73,.795,.656,.69][k]))
        S=empty('Shin' if s<0 else 'ShinR',L,([.28,.053,.062,.05][k]*s,[.17,.14,.024,0][k],[-.081,-.36,-.313,-.338][k]))
        [crab,mantis,infected,colossus][k](s,A,L,S)
    finish(name+'.glb')
