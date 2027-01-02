"""Blender 4.3 background build. Local region coordinates in metres, Y up, +Z front."""
import bpy, math, random, pathlib
from math import sin,cos,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(18)
skin='949377'; bruise='605b49'; dark='29272a'; cloth='3b565a'; orange='bc592a'; tape='cec799'; pants='35404a'; boots='302e2c'
def begin(name):
    global key,v,f,c
    key=name;v=[];f=[];c=[]
def end():
    m=bpy.data.meshes.new(key)
    m.from_pydata(v,[],f);m.update()
    attr=m.color_attributes.new(name='COLOR_0',type='BYTE_COLOR',domain='POINT')
    for a,b in zip(attr.data,c): a.color=b  # Compatibility preview uses these authored channel values directly.
    for p in m.polygons:p.use_smooth=True
    obj=bpy.data.objects.new(key,m)
    bpy.context.collection.objects.link(obj)
def loft(col,rows,n=20,wrinkle=0):
    base=len(v)
    for j,row in enumerate(rows):
        y,w,d,x,z=(*row,0,0)[:5]
        for i in range(n):
            a=i*2*pi/n
            r=1+wrinkle*(sin(5*a+j)+.5*sin(a*9-j))
            v.append((x+w*sin(a)*r,-z-d*cos(a)*r,y+wrinkle*.075*sin(3*a+j)))
            shade=random.uniform(.89,1.08)*(.82 if j==0 else 1)
            c.append([min(1,b/255*shade) for b in bytes.fromhex(col)]+[1])
            if j:
                k=base+j*n+i;l=base+j*n+(i+1)%n
                f.append((k-n,l-n,l,k))
    f.extend([tuple(reversed(range(base,base+n))),tuple(range(len(v)-n,len(v)))])
def oval(col,x,y,z,w,h,d,n=12):
    loft(col,[(y+h*sin(a),w*cos(a),d*cos(a),x,z) for a in [-1.5,-.85,-.4,0,.4,.85,1.5]],n)
def band(col,y,w,d,h,x=0,z=0):
    loft(col,[(y-h,w,d,x,z),(y+h,w,d,x,z)],16)
begin('head')
loft(skin,[(-.148,.038,.04,0,.055),(-.13,.067,.067,0,.044),(-.09,.082,.09,0,.023),(-.065,.087,.086,0,.014),(-.024,.107,.106,0,.006),(.015,.105,.093),(.048,.108,.11),(.096,.10,.097),(.125,.078,.074),(.146,.04,.04)],28,.019)
for s in [-1,1]:
    oval(bruise,s*.105,-.012,0,.02,.04,.019)
    oval(dark,s*.044,.013,.091,.039,.024,.019)
    oval('e8d89a',s*.044,.012,.11,.021,.009,.007)
    oval(bruise,s*.045,.039,.096,.047,.013,.019)
    oval(bruise,s*.061,-.028,.086,.031,.018,.015)
loft('87816b',[(-.046,.023,.018,0,.118),(-.03,.018,.025,0,.121),(.034,.009,.009,0,.099)],12)
oval('482b29',0,-.083,.108,.048,.024,.009)
for i in range(6):oval('b3a785',.012*i-.031,-.074,.117,.005,.007,.004,6)
loft('343634',[(.082,.105,.109,0,-.009),(.12,.097,.1),(.148,.071,.079),(.16,.042,.053)],22,.075)
end()
begin('neck');band(bruise,0,.072,.072,.108);end()
begin('chest')
loft(cloth,[(-.19,.174,.129),(-.12,.197,.144),(-.025,.222,.152),(.075,.244,.138),(.107,.21,.122),(.14,.094,.091)],28,.029)
for s in [-1,1]:
    x=s*.123
    loft(orange,[(y,w,d,x,z) for y,w,d,z in [(-.185,.062,.023,.103),(-.08,.074,.028,.12),(.03,.075,.025,.118),(.101,.068,.056,.077),(.134,.051,.078,.016)]],16,.025)
    band(tape,-.071,.076,.029,.019,x,.124)
    band(cloth,.124,.061,.064,.036,s*.067,.026)
band(dark,-.018,.009,.014,.158,0,.15)
end()
begin('abdomen')
loft(cloth,[(-.15,.186,.14),(-.115,.192,.15),(-.087,.171,.125),(-.065,.184,.138),(-.026,.168,.134),(.09,.178,.131),(.127,.181,.13)],24,.041)
for s in [-1,1]:band(orange,-.019,.061,.026,.112,s*.116,.111)
end()
begin('pelvis');oval(pants,0,-.014,0,.195,.135,.149,20);band(boots,.048,.196,.15,.028);band('988867',.05,.041,.011,.022,0,.15);end()
for s,side in [(-1,'right_'),(1,'left_')]:
    begin(side+'shoulder');oval(cloth,0,-.018,0,.094,.104,.105,16);end()
    begin(side+'upper_arm');loft(cloth,[(-.131,.079,.082),(-.09,.085,.086),(-.066,.069,.073),(.062,.086,.095),(.114,.085,.093)],18,.05);band(orange,-.077,.085,.089,.02);end()
    begin(side+'forearm');loft(skin,[(-.146,.039,.043),(-.06,.048,.053),(.044,.065,.064),(.11,.058,.061),(.145,.048,.056)],16,.02);band(bruise,-.09,.047,.05,.013);end()
    begin(side+'hand');oval(skin,0,-.012,0,.055,.079,.037)
    for i in range(4):oval(bruise,(i-1.5)*.022,-.085,.009,.011,.051-abs(i-1)*.006,.014,8)
    oval(skin,-s*.049,-.028,.024,.016,.041,.018,8);end()
    begin(side+'thigh');loft(pants,[(-.224,.078,.092),(-.184,.089,.104),(-.146,.08,.097),(.05,.102,.125),(.169,.096,.118)],20,.034);band('47535b',-.036,.028,.073,.069,s*.091,0);end()
    begin(side+'shin');loft(pants,[(-.222,.073,.078),(-.17,.085,.087),(-.14,.069,.08),(-.095,.078,.091),(.076,.089,.109),(.13,.078,.096),(.176,.09,.11),(.216,.074,.086)],18,.048);band(tape,-.112,.082,.092,.014);end()
    begin(side+'foot');loft(boots,[(-.068,.085,.158),(-.033,.089,.164),(.009,.082,.147),(.044,.078,.096,0,-.042),(.099,.076,.082,0,-.05)],18);band('171d20',-.061,.092,.166,.013);end()
print('Triangles',sum(len(p.vertices)-2 for o in bpy.context.scene.objects for p in o.data.polygons))
bpy.ops.export_scene.gltf(filepath=str(pathlib.Path(__file__).with_name('worker.glb')),export_vertex_color='ACTIVE',export_format='GLB')
