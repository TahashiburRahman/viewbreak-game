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
palette.update(dict(wisteria='#8377a0', bloom='#c44763', red='#ba444c', spruce='#476851', clay='#94602c', sky='#4778ad', sand='#c8a665', mussel='#716180', dusky='#52413a', chestnut='#8b523d', sienna='#945e47', cane='#ad744d', mist='#bfcad0', sulfur='#e8d85a', acid='#a4bf66', moss='#67784b', orchid='#b16699', ember='#cf6558'))
# Different cut and proportions plus unique equipment silhouette. All animations share joint names.
survivors=[
 ('aiko', .91,.93,1., 'wisteria','ink','paper','hide','scout'),
 ('mateo',1.19,1.11,1.06,'rust','dusky','sand','sienna','hauler'),
 ('nabil',.96,.95,1.03,'sand','slate','paper','cane','surveyor'),
 ('luna',.92,.89,1.00,'bloom','mussel','foam','cane','runner'),
 ('amara',.88,.91,1.,'mist','teal','red','chestnut','medic'),
 ('arjun',1.13,.96,1.03,'clay','ink','sulfur','sienna','builder'),
 ('imani',1.07,1.04,1.,'sky','ink','foam','chestnut','mechanic'),
 ('ines',.86,.89,1.02,'spruce','slate','amber','hide','radio'),
 ('solveig',1.,1.1,1.10,'red','slate','mist','hide','rescue'),
]
def arc(p,n,center,r,width,depth,start,span,c):
    x,y,z=center
    for i in range(8):
        a=start+(i+.5)*span/8
        box(p,n,(x+r*math.cos(a),y,z+r*math.sin(a)),(r*span/8+0.01,depth,width),c,.005,-a)
def survivor(spec):
    tag,w,legwide,h,jacket,pants,accent,skin,kit=spec
    begin()
    root=empty('Courier'); body=empty('Body',root)
    shoulder=(.22 if kit not in ('hauler','rescue') else .24)*w
    hip=.105*legwide
    lo=.93 if kit not in ('medic','scout') else .77
    head=empty('Head',body,(0,0,1.46*h))
    loft(body,'Jacket silhouette',[(lo,.165*w,.111,0,0),(1.07*h,.182*w,.14,0,0),(1.29*h,shoulder,.139 if kit!='rescue' else .185,0,0),(1.37*h,.111,.088,0,0)],jacket)
    loft(body,'Hip articulation',[(.815,.156*legwide,.1,0,0),(1.,.168*legwide,.113,0,0)],pants)
    box(body,'Visible waist seam',(0,-.116,.974),(.28*w,.031,.054),accent,.013)
    loft(head,'Sculpted jaw',[(-.026,.075*w,.071,0,0),(.029,.098*w,.087,0,0),(.129,.114*w,.102,0,0),(.237,.088*w,.093,0,0)],skin)
    loft(head,'Hair',[((.18 if kit!='medic' else .15),.118*w,.107,0,.016),(.255,.109*w,.103,0,.016),(.291,.082*w,.082,0,.027)],'ink')
    for side in (-1,1):
        box(head,'Dark eye',(side*.047*w,-.095,.126),(.059*w,.019,.022),'ink',.006)
    box(head,'Nose',(0,-.108,.086),(.038,.043,.047),skin,.012)
    box(head,'Collar',(0,.008,-.055),(.182*w,.165,.086),accent,.02)
    for side,s in ((-1,'L'),(1,'R')):
        arm=empty('Arm'+s,body,(side*(shoulder+.016),0,1.29*h))
        sleeve=.074*w * (1.18 if kit=='rescue' else 1.)
        loft(arm,'Sleeve',[(-.381,sleeve*.68,sleeve*.81,side*.04,0),(-.222,sleeve*.92,sleeve,side*.018,0),(-.05,sleeve,sleeve*1.05,0,0),(.045,sleeve*.75,sleeve*.79,0,0)],jacket)
        box(arm,'Cuff',(side*.042,0,-.355),(.125,.12,.062),accent,.014)
        box(arm,'Hand',(side*.044,-.016,-.429),(.09,.096,.108),skin,.017)
        if kit=='builder':
            box(arm,'Load-bearing sleeve plate',(side*.054,.025,-.075),(.09,.163,.211),'sand',.021)
        if kit=='mechanic':
            box(arm,'Rubber gauntlet',(side*.032,-.017,-.339),(.15,.132,.161),'ink',.028)
        if kit=='runner':
            box(arm,'Split sleeve strap',(side*.052,-.015,-.155),(.09,.135,.053),accent,.015)
        if s=='R':empty('Grip',arm,(.035,-.068,-.439))
        leg=empty('Leg'+s,body,(side*hip,0,.84))
        loft(leg,'Trouser',[(-.333,.06*legwide,.08,side*.014,0),(-.239,.082*legwide,.09,side*.008,0),(.042,.091*legwide,.102,0,.023)],pants)
        if kit=='scout':box(leg,'Ribbed overtrouser plate',(side*.062,-.035,-.137),(.1,.137,.21),jacket,.018,-side*.17)
        if kit=='hauler':box(leg,'Oversize leather cargo pocket',(side*.091,-.01,-.103),(.11,.158,.20),'dusky',.03)
        shin=empty('Shin' if s=='L' else 'ShinR',leg,(side*.014,-.008,-.355))
        loft(shin,'Gaiter',[(-.37,.06*legwide,.067,0,0),(-.165,.065*legwide,.071,0,0),(.028,.071*legwide,.078,0,0)],pants)
        box(shin,'Sole',(0,-.051,-.455),(.134*legwide,.239,.055),'ink',.012)
        box(shin,'Boot',(0,-.049,-.389),(.137*legwide,.229,.141),'slate',.026)
        if kit in ('runner','rescue','mechanic'):box(shin,'Knee protector',(0,-.083,-.026),(.103*legwide,.042,.097),accent,.016)
    if kit=='scout':
        box(head,'Over-ear mapping sensor',(-.12,.012,.144),(.08,.13,.115),accent,.027)
        loft(head,'High rolled braid',[(.225,.062,.091,0,.10),(.338,.075,.082,0,.11),(.397,.049,.062,0,.115)],'ink')
        box(body,'Slim map folio',(.195,.12,.927),(.085,.24,.31),'ink',.021,-.17)
    elif kit=='hauler':
        box(body,'Mail container',(0,.17,1.136),(.454,.219,.497),'dusky',.055)
        box(body,'Bedroll pod',(0,.257,1.425),(.528,.195,.151),'sand',.038)
        for s in (-1,1): box(body,'Harness',(s*.103,-.15,1.187*h),(.066,.054,.291),'paper',.012)
        box(head,'Knit cap',(0,0,.244),(.249,.23,.141),'spruce',.049)
    elif kit=='surveyor':
        loft(head,'Wide field brim',[(.199,.196,.175,0,0),(.215,.203,.181,0,0),(.233,.177,.158,0,0)],'sand')
        loft(head,'Hat crown',[(.213,.126,.104,0,.008),(.30,.113,.094,0,.013),(.322,.082,.071,0,.015)],'clay')
        box(body,'Survey satchel',(-.181,.106,.934),(.22,.197,.266),'clay',.044,-.23)
        box(head,'Beard',(0,-.08,.015),(.16,.113,.096),'mist',.035)
    elif kit=='runner':
        box(head,'High wrap goggles',(0,-.099,.155),(.233,.047,.082),'foam',.017)
        box(body,'Slanted hip pouch',(.21,.017,.92),(.167,.207,.147),'wisteria',.035,.31)
        box(body,'Cross-body route stripe',(.036,-.146,1.20),(.071,.024,.35),'paper',.007,-.48)
    elif kit=='medic':
        box(body,'Off-center trauma kit',(-.204,.097,1.093),(.201,.239,.361),'teal',.041,.14)
        box(body,'Trauma kit stripe',(-.205,.217,1.096),(.147,.025,.067),'red',.016)
        box(head,'Splash shield brow',(0,-.082,.194),(.235,.1,.035),'foam',.006)
        box(body,'Long utility panel',(.095,-.07,.818),(.13,.061,.28),'mist',.015)
    elif kit=='builder':
        loft(head,'Broad hard shell',[(.165,.163,.128,0,0),(.236,.155,.118,0,.01),(.328,.101,.09,0,.01),(.342,.052,.056,0,.01)],'sulfur')
        box(head,'Work visor brim',(0,-.116,.205),(.265,.143,.036),'clay',.013)
        for s in (-1,1): box(body,'Toolbelt pocket',(s*.2,-.005,.933),(.131,.209,.125),'dusky',.019)
        box(body,'Back stop strap',(0,.145,1.196),(.272,.053,.282),'sulfur',.025)
    elif kit=='mechanic':
        box(head,'Waterproof hood',(0,.028,.18),(.276,.25,.29),'sky',.086)
        box(head,'Splash strip',(0,-.102,.157),(.189,.057,.028),'foam',.007)
        box(body,'Pump tool roll',(-.192,.106,1.021),(.103,.157,.391),'slate',.03,-.36)
        box(body,'Deck stripe',(0,-.139,1.237),(.294,.025,.046),'foam',.008)
    elif kit=='radio':
        box(body,'Radio mast',(-.083,.21,1.313),(.038,.053,.682),'slate',.011,-.22)
        box(body,'Mast beacon',(-.153,.214,1.62),(.06,.054,.062),'amber',.016)
        box(body,'Louvered set',(0,.169,1.142),(.272,.204,.302),'ink',.032)
        for i in range(3):box(body,'Louver',(0,.277,1.179+i*.038),(.187,.026,.018),'amber',.006)
        box(head,'Single earpiece',(.107,.005,.119),(.073,.099,.114),'amber',.016)
    elif kit=='rescue':
        arc(body,'Braided rope coil',(0,.244,1.222),.169,.05,.064,0,math.tau,'paper')
        box(body,'Wind pack',(0,.16,1.2),(.279,.247,.351),'red',.052)
        box(head,'Polar hood',(0,.034,.153),(.269,.253,.25),'red',.068)
        box(head,'Frost goggles',(0,-.1,.141),(.209,.056,.067),'ink',.018)
        box(head,'Goggle glint',(0,-.135,.155),(.155,.012,.015),'foam',.005)
    finish(tag+'.glb')
for spec in survivors:survivor(spec)
def faction(kind):
    begin()
    el={'robot':(.33,1.2,.75,'slate','foam'), 'alien':(.256,1.19,.85,'mussel','acid'), 'zombie':(.24,1.15,.78,'moss','sulfur'), 'monster':(.38,1.19,.74,'mussel','orchid')}
    shoulder,ay,hip,base,accent=el[kind]
    root=empty('Faction'); body=empty('Body',root)
    head=empty('Head',body,(0,-.029,1.29))
    loft(body,'Chest silhouette',[(hip-.05,.16,.11,0,0),(.89,.19,.136,0,0),(1.17,shoulder,.18,0,0),(1.3,shoulder*.56,.12,0,0)],base)
    if kind=='robot':
        box(head,'Horizontal rangefinder',(0,-.014,.118),(.48,.31,.218),'ink',.058)
        box(head,'Sweep aperture',(0,-.181,.121),(.395,.039,.049),accent,.01)
        for s in (-1,1):box(body,'Control fin',(s*.214,.192,1.14),(.11,.184,.372),base,.035)
        box(body,'Diagonal unit indicator',(.044,-.174,1.055),(.195,.048,.066),accent,.01,.4)
    elif kind=='alien':
        loft(head,'Tall curved carapace',[(-.04,.11,.085,0,0),(.108,.161,.136,0,0),(.254,.142,.193,0,.073),(.391,.076,.17,0,.122)],base)
        for s in (-1,1):
            box(head,'Twin bright visual pits',(s*.093,-.122,.141),(.134,.05,.065),accent,.015,s*.33)
            box(body,'Back vane',(s*.116,.19,1.277),(.087,.228,.422),'orchid',.02,s*.26)
    elif kind=='zombie':
        loft(head,'Jaw',[(.021,.081,.088,0,-.034),(.154,.129,.111,0,0),(.278,.102,.09,0,.014)],'acid')
        box(head,'Collapsed scalp',(0,.028,.175),(.22,.207,.212),'moss',.055,.22)
        box(head,'Ragged breathing wrap',(0,-.105,.061),(.213,.077,.086),'mist',.014)
        for s in (-1,1):box(head,'Fever eye',(s*.059,-.108,.137),(.068,.033,.044),accent,.012,s*.28)
        box(body,'Ripped vest panel',(-.061,-.164,1.032),(.149,.057,.376),'dusky',.017,-.21)
    elif kind=='monster':
        loft(head,'Blunt root crown',[(-.054,.158,.151,0,0),(.116,.216,.228,0,0),(.248,.168,.153,0,.008)],base)
        for s in (-1,1):
            box(head,'Crown spike',(s*.158,.024,.254),(.091,.124,.329),'mist',.028,s*.34)
            box(head,'Ember eye',(s*.089,-.208,.095),(.11,.04,.057),'ember',.01,s*.14)
            box(body,'Slab pauldron',(s*.275,.03,1.23),(.272,.351,.209),'mussel',.051,s*.2)
        box(head,'Bony jaw panel',(0,-.215,.003),(.271,.105,.103),'mist',.024)
    for side,s in ((-1,'L'),(1,'R')):
        arm=empty('Arm'+s,body,(side*shoulder,0,ay))
        girth=.16 if kind=='monster' else .081 if kind in ('alien','zombie') else .117
        fore=.15 if kind=='monster' else .091
        drop=.583 if kind=='monster' else .46 if kind=='robot' else .52
        loft(arm,'Articulating arm',[(-drop,fore*.79,fore*.82,side*.042,0),(-drop*.7,fore,fore,side*.065,0),(-.094,girth,girth,0,0),(.045,girth*.79,girth*.85,0,0)],base)
        if kind=='monster':
            for i in (-1,0,1):box(arm,'Chalk fingertip',(side*.042+i*.047,-.05,-drop-.034),(.033,.067,.133),'mist',.012)
        elif kind=='zombie':
            box(arm,'Asymmetric rescue sleeve',(side*.05,0,-.215),(.148,.154,.378),'moss' if s=='R' else 'paper',.035)
            box(arm,'Exposed hand',(side*.04,-.008,-drop),(.103,.104,.13),'acid',.022)
        elif kind=='robot':
            box(arm,'Shaft strip',(side*.079,-.087,-.262),(.092,.044,.2),accent,.014)
        else:box(arm,'Chitin elbow',(side*.063,.022,-.244),(.152,.138,.14),'orchid',.03)
        thigh=.34
        leg=empty('Leg'+s,body,(side*.132,0,hip))
        loft(leg,'Thigh',[(-thigh,.07,.068,0,0),(-.183,.094,.091,0,0),(.046,.103,.111,0,.015)],base)
        shin=empty('Shin' if s=='L' else 'ShinR',leg,(0,0,-thigh)); H=hip-thigh
        loft(shin,'Shin',[(-H+.038,.059,.06,0,0),(-H*.40,.075,.072,0,0),(.025,.097,.10,0,0)],'ink' if kind=='robot' else base)
        box(shin,'Foot',(0,-.058,-H+.061),(.178 if kind=='monster' else .126,.252,.13),'ink',.027)
        if kind=='alien':box(shin,'Knee scale',(0,-.095,-.038),(.153,.055,.139),'mussel',.024)
    finish(kind+'.glb')
for kind in ('robot','alien','zombie','monster'):faction(kind)
