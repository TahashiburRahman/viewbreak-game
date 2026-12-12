"""Build original Viewbreak couriers as eight rigid, vertex-painted meshes.
Run from tools/assets with Python 3. No Blender, network or textures required.
The Y-up rig points down -Z. Each stroke on the equipment is actual geometry.
"""
import math
import json
import struct
from pathlib import Path
from collections import defaultdict

OUT = Path(__file__).resolve().parents[2] / 'assets/viewbreak/models'
ink, carbon, navy, denim, steel = '213245','334557','405769','576d83','849ba7'
ice, amber, gold, flame, bone = '83fcf2','ff9939','ffce64','ec5d35','ffeed1'
# id, shoulder, leg width, torso length, coat, lining, trim, complexion, hair
cast = [
 ('courier', .232,1.,1.,'21bfc0','197489',amber,'c27a4a','34202b'),
 ('aiko',.2162,.93,1.,'9874c6','574792',gold,'ffbe86','302a40'),
 ('mateo',.3016,1.11,1.06,'bc5d41','703a31','ffbe83','bb7959','47393c'),
 ('nabil',.2272,.95,1.03,'d7b16d','876445',bone,'c88856','77736b'),
 ('luna',.2184,.89,1.,'eb497f','854168','ffc3cd','bf7f54','431e4a'),
 ('amara',.2096,.91,1.,'f5efe6','308684','ff6767','9a5b43','312634'),
 ('arjun',.2646,.96,1.03,'eb9939','9f5041',gold,'bd7350','312635'),
 ('imani',.2514,1.04,1.,'4484d7','2b5583',ice,'955439','322439'),
 ('ines',.2052,.89,1.02,'ba6649','753b4c','ffd475','d69168','502f3c'),
 ('solveig',.2656,1.10,1.10,'dc4a45','873144','ffb389','f8ba87','edb76a'),
]
def diff(a,b):
    return tuple(x-y for x,y in zip(a,b))
def norm(v):
    l=math.sqrt(sum(x*x for x in v))
    return tuple(x/l for x in v)
def cross(a,b):
    return a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0]

class Rig:
    def __init__(self):
        self.data=bytearray()
        self.g={'asset':{'version':'2.0','generator':'Viewbreak • Dispatch'},'scene':0,
                'scenes':[{'nodes':[0]}],'nodes':[],'meshes':[],'accessors':[],'bufferViews':[],
                'materials':[{'name':'Dispatch matte','pbrMetallicRoughness':{'metallicFactor':0,'roughnessFactor':.82}}]}
        self.groups=defaultdict(list)
        self.root=self.joint('Courier')
        self.body=self.joint('Body',self.root)
    def joint(self,name,p=None,pos=(0,0,0)):
        nodes=self.g['nodes']; i=len(nodes)
        nodes.append({'name':name,'translation':pos})
        if p is not None: nodes[p].setdefault('children',[]).append(i)
        return i
    def face(self,p,c,points,smooth=None,shade=1):
        a,b,d=points[:3]
        n=norm(cross(diff(b,a),diff(d,a)))
        verts=[]
        for i,xyz in enumerate(points):
            v=norm(tuple(j*.28+q*.72 for j,q in zip(n,smooth[i]))) if smooth else n
            # Broad painted value shifts keep dark fabrics legible at mobile scale.
            tint=shade*(1.+.12*v[1]-.042*v[0])
            color=tuple(min(255,round(255*(x/255)**1.65*tint)) for x in bytes.fromhex(c))+(255,)
            verts.append((*[round(x,6) for x in xyz],*[round(x,4) for x in v],*color))
        for i in range(2,len(points)):
            self.groups[p].extend([verts[0],verts[i-1],verts[i]])
    def cut(self,p,color,rows,N=8,power=.84,lean=0,theta=0,silk=False):
        """Each row is (height, x-radius, z-radius, center-x, center-z)."""
        rings=[]; normals=[]
        for y,rx,rz,x,z in rows:
            ring=[]; smooth=[]
            for k in range(N):
                a=(k+.5)*math.tau/N
                def f(t):return math.copysign(abs(t)**power,t)
                xx=rx*f(math.cos(a)); zz=rz*f(math.sin(a))
                dx=math.cos(theta)*xx-math.sin(theta)*zz
                dz=math.sin(theta)*xx+math.cos(theta)*zz
                ring.append((x+dx,y+lean*dx,z+dz))
                smooth.append(norm((dx/rx,0,dz/rz)))
            rings.append(ring); normals.append(smooth)
        if isinstance(color,str): color=[color]*(len(rows)-1)
        self.face(p,color[0],rings[0],shade=.78)
        for j,(a,b) in enumerate(zip(rings,rings[1:])):
            for i in range(N):
                self.face(p,color[j],[a[i-1],b[i-1],b[i],a[i]],
                          [normals[j][i-1],normals[j+1][i-1],normals[j+1][i],normals[j][i]] if silk else None)
        self.face(p,color[-1],rings[-1][::-1],shade=1.08)
    def slat(self,p,c,a,b,width,depth=.014):
        # Mitered diagonal straps, trim, and stitching.
        x,y,z=diff(b,a)
        ux,uy,_=norm((-y,x,0))
        def corner(o,d,h):return (o[0]+ux*d*width/2,o[1]+uy*d*width/2,o[2]+h*depth/2)
        r=[corner(o,d,h) for h in (-1,1) for o,d in [(a,-1),(b,-1),(b,1),(a,1)]]
        for q in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
            self.face(p,c,[r[k] for k in q])
    def accessor(self,seq,fmt,typ):
        data=self.data; off=len(data)
        for row in seq:data.extend(struct.pack('<'+fmt,*row))
        n=len(self.g['bufferViews'])
        self.g['bufferViews'].append({'buffer':0,'byteLength':len(data)-off,'byteOffset':off})
        data.extend(bytes(-len(data)%4))
        obj={'bufferView':n,'componentType':{'f':5126,'B':5121,'H':5123}[fmt[-1]],'count':len(seq),'type':typ}
        if fmt[-1]=='B':obj['normalized']=True
        if typ=='VEC3':obj.update(min=list(map(min,zip(*seq))),max=list(map(max,zip(*seq))))
        self.g['accessors'].append(obj)
        return n
    def save(self,tag):
        for p,tris in self.groups.items():
            uniq={}; idx=[(uniq.setdefault(t,len(uniq)),) for t in tris]
            attrs={key:self.accessor([t[a:b] for t in uniq],fmt,typ) for key,a,b,fmt,typ in [
                ('POSITION',0,3,'3f','VEC3'),('NORMAL',3,6,'3f','VEC3'),('COLOR_0',6,10,'4B','VEC4')]}
            name=self.g['nodes'][p]['name']+'_Surface'
            self.g['nodes'][self.joint(name,p)]['mesh']=len(self.g['meshes'])
            self.g['meshes'].append({'name':name,'primitives':[{'material':0,'attributes':attrs,'indices':self.accessor(idx,'H','SCALAR')}]})
        self.g['buffers']=[{'byteLength':len(self.data)}]
        js=json.dumps(self.g,separators=(',',':')).encode()
        js+=b' '*(-len(js)%4)
        raw=struct.pack('<4sIII4s',b'glTF',2,28+len(js)+len(self.data),len(js),b'JSON')+js+struct.pack('<I4s',len(self.data),b'BIN\0')+self.data
        (OUT/(tag+'.glb')).write_bytes(raw)
        print(tag,len(raw),'bytes',len(self.groups),'surfaces',sum(map(len,self.groups.values()))//3,'triangles')

def build(tag,shoulder,l,h,coat,shade,trim,skin,hair):
    r=Rig()
    c,s,b=r.cut,r.slat,r.body
    w=shoulder/.232
    hat=r.joint('Head',b,(0,1.46*h,0))
    # Technical shell: flared hem, waist tuck, deep armholes, continuous padded collar.
    c(b,[navy,ink,shade,coat,coat,shade],[
        (.798,.166*l,.108,0,.018),(.915,.184*l,.126,0,0),(.958,.186*l,.131,0,0),
        (.978,.195*w,.144,0,0),(1.088*h,.177*w,.132,0,-.004),
        (1.284*h,.254*w,.164,0,-.019),(1.367*h,.139,.116,0,-.03)],10,silk=True)
    c(b,[ink,shade,trim,ink],[(1.294*h,.133,.113,0,-.012),(1.351*h,.167,.158,0,0),
        (1.392*h,.177,.158,0,0),(1.415*h,.144,.136,0,-.003),(1.478*h,.092,.091,0,-.022)],10,lean=-.10)
    # Helmet liner or shaped face, brow, and hairline.
    c(hat,[skin,skin,skin,hair], [(-.028,.054,.077,0,-.044),(.016,.09,.094,0,-.033),
        (.113,.112,.114,0,-.021),(.195,.108,.112,0,-.012),(.239,.076,.09,0,-.012)],10,silk=True)
    if tag=='courier':
        c(hat,[ink,navy,ink,'e85c24',amber,'ffad41'],[(.005,.099,.104,0,-.022),(.05,.128,.129,0,-.016),
            (.093,.138,.142,0,-.014),(.118,.146,.144,0,-.014),(.146,.148,.15,0,-.014),
            (.224,.134,.146,0,-.018),(.272,.086,.107,0,-.022)],12,silk=True)
        # Visor, retroreflective tape, rear stripe and ceramic ear cups.
        s(hat,navy,(-.039,.127,.137),(-.039,.222,.135),.052,.018)
        s(hat,navy,(-.039,.221,.135),(-.039,.274,.085),.052,.019)
        s(hat,ice,(-.039,.13,.152),(-.039,.18,.15),.026,.01)
        s(hat,navy,(-.065,.273,-.022),(-.012,.273,-.022),.006,.212)
        c(hat,[ink,'21979d',ice,ink],[(.057,.116,.078,0,-.097),(.081,.125,.087,0,-.097),
            (.134,.134,.094,0,-.097),(.15,.131,.093,0,-.097),(.168,.117,.081,0,-.097)],10)
        for i in (-1,1):
            c(hat,[ink,navy,ink],[(.043,.021,.038,i*.12,-.009),(.07,.035,.064,i*.124,-.009),
               (.15,.036,.061,i*.124,-.009),(.179,.020,.022,i*.117,-.01)],6)
    else:
        c(hat,hair,[(.036,.084,.07,0,.044),(.139,.118,.098,0,.026),
            (.215,.13,.134,0,-.012),(.294,.088,.082,.014,-.008)],10,silk=True)
        for i in (-1,1):
            s(hat,ink,(i*.021,.116,-.135),(i*.074,.13,-.116),.014)
            s(hat,hair,(i*.018,.142,-.137),(i*.074,.161,-.12),.012)
        c(hat,skin,[(.062,.019,.022,0,-.14),(.119,.011,.01,0,-.134)],5)
        s(hat,'8f463c',(-.026,.036,-.13),(.021,.036,-.13),.009)
    # The courier's diagonal shoulder strap crosses under the dispatch bag.
    for i in (-1,1):
        s(b,ink,(i*.157*w,1.317*h,-.145),(i*.074*w,1.045,-.137),.047,.025)
        s(b,steel,(i*.125*w,1.241*h,-.163),(i*.141*w,1.29*h,-.163),.033)
        s(b,carbon,(i*.163*w,1.313*h,.112),(i*.081*w,1.037,.136),.046,.035)
    s(b,trim,(0,.988,-.149),(0,1.331*h,-.18),.015)
    s(b,bone,(-.086*w,1.244*h,-.184),(-.056*w,1.28*h,-.184),.018)
    s(b,bone,(-.056*w,1.28*h,-.184),(-.026*w,1.244*h,-.184),.018)
    for i,side in [(-1,'L'),(1,'R')]:
        arm=r.joint('Arm'+side,b,(i*shoulder,(1.30 if tag=='courier' else 1.29)*h,0))
        if i==1:r.joint('Grip',arm,(.035,-.439,-.068))
        # Natural elbow break; nest gauntlet, curled glove and opposing thumb.
        cap=trim if i<0 and tag in ('courier','aiko','arjun','solveig') else coat
        c(arm,[navy,steel,ink,shade,coat,shade,coat,cap],[
           (-.381,.063,.066,i*.041,-.027),(-.347,.072,.076,i*.048,-.01),
           (-.331,.073,.077,i*.052,.002),(-.258,.079,.088,i*.055,.044),
           (-.215,.084,.094,i*.049,.041),(-.181,.073,.077,i*.034,.026),
           (-.153,.09,.102,i*.028,.007),(-.029,.104*w,.112,i*.003,-.011),
           (.052,.066*w,.078,-i*.012,-.014)],8,lean=-.14*i,silk=True)
        c(arm,trim,[(-.157,.089,.099,i*.024,.006),(-.129,.096,.108,i*.024,.002)],8,lean=i*.16)
        c(arm,[ink,carbon,ink],[(-.49,.034,.041,i*.042,-.071),(-.453,.055,.063,i*.045,-.06),
          (-.404,.06,.055,i*.046,-.046),(-.361,.049,.05,i*.046,-.027)],7)
        c(arm,skin,[(-.469,.021,.023,i*.006,-.107),(-.426,.025,.03,i*.001,-.084),
                    (-.409,.016,.017,i*.009,-.06)],5)
        # Trouser pleats contour the knee; offset feet give a boxer stance.
        leg=r.joint('Leg'+side,b,(i*(.104 if tag=='courier' else .105*l),.84,0))
        shin=r.joint('Shin' if (i<0 or tag=='courier') else 'ShinR',leg,(i*.014,-.355,-.008))
        c(leg,[ink,navy,denim,navy,navy],[(-.373,.075*l,.079,i*.021,-.053),
          (-.301,.094*l,.098,i*.019,-.053),(-.253,.087*l,.101,i*.017,-.019),
          (-.227,.104*l,.118,i*.014,-.015),(-.08,.113*l,.124,i*.004,.004),
          (.054,.099*l,.106,0,.018)],8,silk=True)
        c(leg,[ink,carbon,trim if i==-1 else steel],[(-.215,.044,.082,i*.095*l,.005),
            (-.195,.057,.084,i*.104*l,.008),(-.103,.061,.088,i*.097*l,.018),
            (-.077,.048,.072,i*.093*l,.012)],6,lean=.16*i)
        fz=i*.077
        c(shin,[ink,navy,ink,denim,navy,ink],[(-.4,.076*l,.085,i*.048,fz),
           (-.28,.081*l,.088,i*.045,.78*fz),(-.238,.078*l,.095,i*.042,.62*fz),
           (-.216,.08*l,.085,i*.041,.62*fz),(-.14,.088*l,.09,i*.031,.36*fz),
           (-.053,.076*l,.09,i*.014,-.034),(.044,.078*l,.083,i*.003,-.048)],8,silk=True)
        c(shin,shade,[(-.098,.046,.025,i*.012,-.12),(-.018,.076,.043,i*.008,-.122),(.038,.044,.035,0,-.107)],6)
        c(shin,[ink,steel,carbon,ink,navy],[(-.485,.091*l,.154,i*.059,fz-.051),
          (-.456,.095*l,.16,i*.059,fz-.051),(-.44,.094*l,.159,i*.059,fz-.051),
          (-.403,.09*l,.155,i*.059,fz-.051),(-.366,.084*l,.112,i*.052,fz-.024),
          (-.296,.079*l,.092,i*.046,fz)],8,.65,theta=i*.154)
        s(shin,trim,(i*.015,-.348,fz+.084),(i*.081,-.343,fz+.085),.019,.017)
    gear(r,tag,hat,w,h,coat,shade,trim,hair)
    r.save(tag)

def gear(r,tag,hat,w,h,coat,shade,trim,hair):
    b,c,s=r.body,r.cut,r.slat
    if tag=='courier':
        # Slung messenger pod, aqua zipper, rolled case on the outside.
        c(b,[ink,navy,carbon,shade],[(.986,.129,.065,-.05,.166),(1.021,.187,.083,-.056,.179),
            (1.213,.194,.092,-.011,.178),(1.258,.183,.089,-.005,.176),
            (1.286,.133,.071,.003,.165)],8,.48,lean=-.168)
        s(b,trim,(-.196,1.258,.256),(.165,1.198,.267),.049,.026)
        s(b,bone,(-.174,1.222,.275),(.145,1.169,.277),.01)
        s(b,ink,(-.165,1.083,.267),(.138,1.033,.259),.045,.017)
        s(b,ice,(-.169,1.085,.279),(-.067,1.069,.28),.013)
        # Route arrow is the same personal mark as his chest.
        s(b,bone,(-.104,1.123,.279),(-.025,1.184,.28),.034)
        s(b,bone,(-.039,1.185,.28),(.031,1.103,.28),.034)
        s(b,bone,(-.043,1.088,.28),(-.027,1.169,.28),.033)
        c(b,[ink,amber,navy,ice,carbon],[(.882,.032,.041,.177,.095),(.919,.05,.053,.184,.101),
         (1.058,.047,.054,.207,.113),(1.093,.05,.056,.207,.116),
         (1.116,.044,.05,.204,.113),(1.146,.032,.035,.201,.112)],8)
        s(b,trim,(-.164,1.315,.113),(-.266,1.11,.176),.045,.022)
        s(b,flame,(-.266,1.11,.176),(-.25,.923,.202),.035,.022)

        return
    # Distinct workwear silhouettes. Keep all accessories in existing rigid groups.
    def satchel(x,y,rx,ry,base,lid,lean):
        c(b,[ink,base,lid,shade],[(y-ry,rx*.84,.059,x,.148),(y-.81*ry,rx,.087,x,.158),
          (y+.36*ry,rx,.087,x,.16),(y+.79*ry,rx,.088,x,.16),(y+ry,rx*.86,.074,x,.149)],
          8,.51,lean=lean)
        s(b,steel,(x-.033,y+.28*ry-.033*lean,.248),(x+.033,y+.28*ry+.033*lean,.248),.033,.014)
    def scarf_tail(p,x,y,z,length,col):
        s(p,col,(x,y,z),(x-.073,y-length*.54,z+.048),.069,.028)
        s(p,col,(x-.073,y-length*.54,z+.048),(x-.03,y-length,z+.101),.054,.027)
    def goggles(col):
        c(hat,[ink,col,ink],[(.072,.117,.073,0,-.081),(.083,.126,.081,0,-.082),
             (.144,.132,.083,0,-.082),(.164,.117,.071,0,-.084)],8,.65)
        s(hat,ice,(-.079,.131,-.168),(-.024,.131,-.168),.009)
    if tag=='aiko':
        c(hat,hair,[(.198,.061,.081,0,.069),(.279,.063,.078,0,.121),
            (.353,.073,.071,0,.132),(.393,.049,.064,0,.131)],8,silk=True)
        c(hat,gold,[(.268,.069,.079,0,.112),(.288,.071,.08,0,.121)],8)
        scarf_tail(hat,-.016,.293,.16,.374,hair)
        s(b,gold,(-.173,1.279,.131),(.171,1.031,.169),.058,.025)
        satchel(.147,.936,.091,.134,shade,trim,.17)
        c(b,[shade,coat,gold],[(.716,.235,.152,0,.017),(.779,.228,.154,0,.018),
            (.918,.181,.139,0,.008),(.967,.176,.137,0,.009)],10,lean=.12)
    elif tag=='mateo':
        c(hat,[shade,'608466','547256'],[(.176,.128,.137,0,-.013),(.211,.136,.146,0,-.013),
            (.296,.118,.129,0,0),(.328,.083,.088,.005,.003)],10,silk=True)
        satchel(.016,1.132,.21,.214,shade,'996647',-.045)
        # Canvas bedroll lashed just below the collar.
        s(b,trim,(-.224,1.372,.192),(.241,1.372,.192),.126,.134)
        for i in (-1,1):
            s(b,navy,(i*.137,1.302,.194),(i*.137,1.444,.194),.034,.151)
            s(b,ink,(i*.124,1.022,.244),(i*.124,1.279,.244),.028,.014)
            s(b,steel,(i*.094,1.132,.261),(i*.155,1.132,.261),.021,.015)
    elif tag=='nabil':
        c(hat,[shade,coat],[(.178,.175,.18,0,-.018),(.195,.203,.2,0,-.018),(.214,.19,.184,0,-.021)],12,lean=-.058)
        c(hat,[shade,'905840',coat],[(.205,.138,.144,0,-.012),(.237,.132,.142,0,-.012),
           (.309,.108,.119,0,-.012),(.329,.084,.098,0,-.012)],10)
        c(hat,hair,[(-.028,.037,.04,0,-.097),(.026,.081,.054,0,-.086),(.063,.09,.028,0,-.085)],8)
        satchel(-.134,.958,.124,.126,'844532','cf884c',-.19)
        s(b,shade,(-.126,1.02,.189),(.169,1.324,.133),.058,.03)
        c(b,[trim,shade,trim],[(.954,.041,.045,.104,.127),(1.151,.042,.047,.16,.134),
            (1.215,.043,.047,.173,.137),(1.463,.04,.041,.212,.143)],8)
    elif tag=='luna':
        goggles('963d79')
        c(hat,hair,[(.069,.067,.077,.117,.103),(.19,.082,.102,.09,.117),
           (.28,.085,.091,.069,.08),(.33,.046,.059,.045,.082)],8,silk=True)
        satchel(.159,.946,.111,.074,coat,trim,.203)
        for i in (-1,1):
            s(b,trim,(i*.163,1.295,.12),(.006,1.084,.152),.049,.024)
            s(b,shade,(i*.152,1.195,.131),(.006,1.03,.15),.035,.021)
        scarf_tail(b,-.103,1.393,.119,.434,trim)
    elif tag=='amara':
        c(hat,[hair,trim,hair,hair],[(.179,.137,.122,0,.016),(.23,.137,.137,0,.012),
          (.255,.14,.137,0,.014),(.303,.12,.121,.017,.026),(.337,.068,.074,.028,.021)],10,silk=True)
        c(b,[shade,coat],[(.739,.219,.154,0,.016),(.765,.218,.155,0,.015),
                             (.932,.174,.137,0,.004)],10,lean=-.12)
        satchel(-.09,1.083,.142,.148,shade,'58b5ab',-.17)
        for i in (-1,1):s(b,trim,(-.09,1.001,.252),(-.09+i*.055,1.094,.252),.03)
        s(b,trim,(-.032,1.096,.25),(.112,1.333,.13),.041,.022)
    elif tag=='arjun':
        c(hat,[shade,gold,trim],[(.149,.15,.154,0,0),(.196,.153,.168,0,-.01),
         (.287,.126,.136,0,-.01),(.338,.068,.088,0,.005)],10,silk=True)
        s(hat,gold,(-.135,.178,-.13),(.135,.178,-.13),.029,.15)
        s(hat,amber,(0,.339,.051),(0,.25,.145),.049,.032)
        for i in (-1,1):
            s(b,gold,(i*.162,1.319,.13),(-i*.115,.981,.146),.069,.021)
            satchel(i*.147,.944,.097,.083,shade,'844d3c',.071*i)
    elif tag=='imani':
        c(hat,[shade,coat,coat],[(.014,.11,.086,0,.041),(.117,.145,.129,0,.057),
              (.249,.142,.145,0,.023),(.327,.088,.089,0,.021)],10,silk=True)
        goggles('457c94')
        s(b,ice,(-.189,1.245,.135),(.177,1.245,.135),.036,.022)
        satchel(.012,1.073,.148,.104,navy,'448699',.184)
        for i in range(3):
            x=(i-1)*.075
            s(b,trim,(x,1.016+x*.184,.247),(x,1.09+x*.184,.247),.025)
    elif tag=='ines':
        c(hat,hair,[(-.019,.097,.073,0,.077),(.162,.129,.099,0,.04),(.275,.077,.078,0,.047)],9,silk=True)
        c(hat,[ink,trim,ink],[(.048,.038,.044,.113,.002),(.08,.043,.06,.113,.002),
            (.159,.041,.063,.113,.002),(.186,.022,.035,.113,.002)],6)
        satchel(.015,1.106,.14,.158,navy,ink,.026)
        s(b,carbon,(-.093,1.224,.177),(-.184,1.62,.191),.019,.023)
        s(b,trim,(-.18,1.601,.191),(-.187,1.636,.191),.029,.032)
        for k in range(3):
            y=1.046+.034*k
            s(b,trim,(-.079,y,.247),(.058,y+.003,.247),.014)
        s(b,ice,(.094,1.04,.244),(.094,1.11,.244),.022)
    elif tag=='solveig':
        c(hat,[shade,coat,coat,bone],[(0,.119,.101,0,.032),(.079,.141,.13,0,.025),
          (.192,.149,.146,0,.029),(.284,.129,.153,0,.007),(.323,.082,.091,0,.009)],10,silk=True)
        goggles('5c4c5f')
        satchel(.015,1.169,.136,.146,shade,coat,.034)
        for k in range(12):
            def point(j): return (.144*math.cos(j*math.pi/6),1.185+.158*math.sin(j*math.pi/6),.261)
            s(b,bone,point(k),point(k+1),.042,.037)
        s(b,amber,(-.071,1.294,.277),(-.09,1.364,.277),.039,.028)

if __name__=='__main__':
    for spec in cast:build(*spec)
