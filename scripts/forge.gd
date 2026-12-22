extends RefCounted
# Elliptic lofts, swept crests and ribbons, batched by animated joint.
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const ink=Color("111521")
const teal=Color("173237")
const hair=Color("161322")
const brass=Color("ac7432")
const gold=Color("f5c36d")
const relic=Color("584127")
const rim=Color("8caa9e")
const coal=Color("1b151e")
const scarlet=Color("7d1826")
const red=Color("e73932")
var verts=PackedVector3Array()
var colors=PackedColorArray()
var norms=PackedVector3Array()
var mat=StandardMaterial3D.new()
func _init():
 mat.vertex_color_use_as_albedo=true
 mat.vertex_color_is_srgb=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.roughness=.49
 mat.metallic=.24
func tri(a,b,c,tint,normal=null):
 var n=normal if normal!=null else (b-a).cross(c-a).normalized()
 for q in [a,b,c]:
  verts.push_back(q)
  colors.push_back(tint)
  norms.push_back(n)
func quad(a,b,c,d,col,n=null):
 tri(a,b,c,col,n)
 tri(a,c,d,col,n)
func loft(a,b,rx,rz,tx,tz,c,n=18,fold=0.0):
 for i in n:
  var f=TAU*i/n
  var g=TAU*(i+1)/n
  var k=1.0-fold*(i%2)
  var h=1.0-fold*((i+1)%2)
  var x=Vector3(cos(f),0,sin(f))*k
  var y=Vector3(cos(g),0,sin(g))*h
  var lower=Vector3(rx,0,rz)
  var upper=Vector3(tx,0,tz)
  var v=a+x*lower
  var w=a+y*lower
  var end=b+x*upper
  var m=(end-v).cross(w-v).normalized()
  if m.is_zero_approx(): m=(x+y).normalized()
  var tint=c.lightened(.032) if i%2 and fold>0 else c
  quad(v,end,b+y*upper,w,tint,m)
func ball(p,scale,c,n=12):
 for i in 7:
  var a=PI*i/7-PI/2
  var b=a+PI/7
  loft(p+U*scale.y*sin(a),p+U*scale.y*sin(b),scale.x*cos(a),scale.z*cos(a),scale.x*cos(b),scale.z*cos(b),c,n)
func tube(a,b,w,r,c,n=6):
 var axis=(b-a).normalized()
 var x=axis.cross(Z if abs(axis.z)<.91 else X).normalized()
 var y=axis.cross(x)
 for i in n:
  var f=TAU*i/n
  var g=TAU*(i+1)/n
  var d=x*cos(f)+y*sin(f)
  var e=x*cos(g)+y*sin(g)
  quad(a+d*w,a+e*w,b+e*r,b+d*r,c,(d+e).normalized())
func cord(path,w,col,taper=false):
 for i in range(1,path.size()):
  tube(path[i-1],path[i],w,0 if taper and i==path.size()-1 else w,col,5)
func upload():
 var a=[]
 a.resize(Mesh.ARRAY_MAX)
 a[Mesh.ARRAY_VERTEX]=verts
 a[Mesh.ARRAY_COLOR]=colors
 a[Mesh.ARRAY_NORMAL]=norms
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 mesh.surface_set_material(0,mat)
 verts=PackedVector3Array()
 colors=PackedColorArray()
 norms=PackedVector3Array()
 return mesh
func part(parent,id,pos=Vector3.ZERO):
 var m=MeshInstance3D.new()
 m.name=id
 m.mesh=upload()
 parent.add_child(m)
 m.position=pos
 return m
func actor(parent,dark=false):
 var obj=Node3D.new()
 parent.add_child(obj)
 var armor=coal if dark else teal
 var trim=scarlet if dark else brass
 loft(-U*.15,U*.39,.17,.128,.258,.155,armor,26,.05)
 loft(U*.39,U*.50,.26,.155,.107,.102,armor)
 loft(U*.48,U*.56,.147,.137,.11,.096,ink)
 for j in 4:
  var y=-.12+j*.038
  loft(U*y,U*(y+.036),.194,.151,.194,.151,relic if j%2 else ink,18)
  loft(U*y,U*(y+.008),.196,.153,.196,.153,trim)
 for s in [-1,1]:
  var side=s*X
  for d in [-1,1]:
   var out=Z*d
   for j in 8:
    var k=j*.041
    cord([U*(.38-k)+out*(.16-k*.069),U*(.435-k)+side*(.16-k*.14)+out*.12,U*(.449-k)+side*(.237-k*.18)+out*.069],.006,trim if j%3==0 else rim.darkened(.48))
   cord([out*.115+U*.525,side*.117+out*.14+U*.427,side*.02+out*.16+U*.22],.011,gold)
  ball(side*.25+U*.382,Vector3(.159,.113,.191),relic if not dark else ink)
  for j in 3:
   var b=side*(.268+j*.018)+U*(.284-j*.043)
   loft(b,b+U*.065,.133,.171,.113,.15,trim if j==0 else armor)
   loft(b,b+U*.012,.137,.176,.134,.173,gold if not dark else brass)
  if not dark:
   for d in [-1,1]:
    var front=Z*d
    var o=side*.265+U*.39+front*.179
    var path=[]
    for i in 19:
     var a=i*.444
     var r=.009+i*.0047
     path.append(o+side*cos(a)*r+U*sin(a)*r)
    cord(path,.012,gold)
    ball(o+side*.021,Vector3(.025,.021,.02),brass)
    cord([o+side*.067,o+side*.125+U*.04,o+side*.192+U*.123],.022,brass,true)
    cord([o-side*.064,o-side*.119+U*.049,o-side*.093+U*.152],.014,gold,true)
   tube(side*.303+U*.44,side*.451+U*.62,.052,0,brass)
  else:
   for j in 3:
    var o=side*(.201+j*.03)+U*(.39-.085*j)-Z*.155
    ball(o,Vector3(.046,.046,.02),brass)
    ball(o-Z*.015,Vector3(.02,.02,.015),red)
   for j in 2:
    var path=[]
    for i in 16:
     var k=i/15.0
     path.append(side*(k*.195)+U*(.132+.075*j+k*k*.17)-Z*(.19-.04*k*k))
    cord(path,.006,gold)
  tube(side*.115-U*.58,side*.113-U*1.048,.098,.056,ink)
  ball(side*.117-U*1.04-Z*.034,Vector3(.069,.061,.143),ink)
  tube(side*.147-U*.129,side*.123-U*.641,.088,.09,ink)
 if dark:
  ball(U*.68,Vector3(.183,.219,.187),coal,19)
  loft(U*.464,U*.68,.249,.217,.184,.188,coal,19,.09)
  ball(U*.647-Z*.112,Vector3(.137,.152,.124),Color("06040a"))
  for s in [-1,1]:
   cord([U*.612-Z*.24+X*.027*s,U*.631-Z*.232+X*.083*s],.009,red)
   cord([U*.726-Z*.182,U*.697-Z*.201+X*.113*s,U*.516-Z*.164+X*.219*s],.015,relic)
 else:
  ball(U*.659-Z*.023,Vector3(.123,.166,.124),Color("e2ad85"),22)
  ball(U*.70+Z*.028,Vector3(.137,.173,.147),hair,22)
  ball(U*.86+Z*.065,Vector3(.074,.081,.078),ink)
  loft(U*.834+Z*.06,U*.891+Z*.06,.088,.076,.07,.07,brass)
  tube(U*.857+Z*.06-X*.16,U*.89+Z*.059+X*.166,.007,.012,gold)
  for i in 13:
   var a=PI*i/12
   cord([U*.84+Z*.086,U*.78+Vector3(cos(a)*.126,0,sin(a)*.14+.024),U*.658+Vector3(cos(a)*.139,0,sin(a)*.146+.027)],.006,Color("2a2230"),true)
  for s in [-1,1]:
   var cheek=Vector3(.023*s,.672,-.149)
   tube(cheek,cheek+Vector3(.064*s,.01,.026),.008,.004,hair)
   tube(cheek+U*.021,cheek+Vector3(.069*s,.04,.026),.008,.004,hair)
   cord([X*.057*s+U*.792-Z*.1,X*.11*s+U*.69-Z*.104,X*.141*s+U*.487-Z*.064],.016,hair,true)
  tube(U*.59-Z*.138,U*.589-Z*.139+X*.031,.005,.003,scarlet)
  tube(U*.671-Z*.128,U*.627-Z*.158,.014,.011,Color("c78b63"))
 part(obj,"Vest")
 loft(U*(-.939)+Z*.145,-U*.103,.405,.337,.188,.146,armor,36,.17)
 loft(U*(-.95)+Z*.145,-U*.922+Z*.141,.412,.344,.399,.341,trim,36,.17)
 for s in [-1,1]:
  for i in 3:
   var x=X*s*(.12+i*.026)
   cord([x-U*.1+Z*.135,x*(1.88-i*.08)-U*.67+Z*.307,x*2.08-U*.933+Z*.292],.006,gold if i==0 else trim)
 part(obj,"Coat")
 for s in [-1,1]:
  tube(Vector3.ZERO,Vector3(s*.105,-.276,.025),.098,.111,armor)
  tube(Vector3(s*.105,-.276,.025),Vector3(s*.161,-.486,-.123),.13,.074,ink)
  for i in 5:
   var a=Vector3(s*(.12+.008*i),-.33-.03*i,-.015-.022*i)
   tube(a,a+Vector3(s*.004,-.013,-.009),.125-i*.009,.12-i*.009,trim)
  ball(Vector3(s*.162,-.506,-.15),Vector3(.057,.086,.068),relic if dark else Color("c89370"))
  part(obj,"HandL" if s<0 else "HandR",U*.313+X*.258*s)
 # Long locks, robe trains and trailing silk strips.
 for j in range(8 if not dark else 12):
  var strand=j<4 and not dark
  var w=.044 if strand else (.165 if dark else .063)
  var h=.79+j*.043 if strand else (1.12+.26*sin(j*7.6))
  var off=(j-1.5)*.039 if strand else ((j-5.5)*(.047 if dark else .083))
  for n in 10:
   var a=n*.1
   var b=a+.1
   var p=Vector3(sin(j)*a*a*.13,-a*h,.29*a+.19*a*a)
   var q=Vector3(sin(j)*b*b*.13,-b*h,.29*b+.19*b*b)
   var ca=w*(1-a*.88)
   var cb=w*(1-b*.88)
   var col=hair.lightened(.018*j) if strand else (coal if dark else (teal if j%2 else ink))
   quad(p-X*ca,p+X*ca,q+X*cb,q-X*cb,col,Z)
   tube(p+X*ca,q+X*cb,.004,.004,Color("342833") if strand else trim,4)
  var o=part(obj,"Silk%d"%j,Vector3(off,.774 if strand else (.36 if dark else -.084),.162))
  o.rotation.z=off*1.25
  if dark:
   o.position.z=-.139 if j%2==0 else .13
   o.rotation.y=PI if j%2==0 else 0.0
 return obj

func animate(actor,time,speed,spell,hurt):
 actor.get_node("HandR").rotation.x=-1.62*spell+.15*sin(time*2)
 actor.get_node("HandL").rotation.z=-.17-.66*spell
 actor.get_node("HandL").rotation.x=-.89*spell
 actor.get_node("Coat").rotation.x=-speed*.042-.038*sin(time*2)
 actor.rotation.x=-.035*speed+.43*hurt
 for ob in actor.get_children():
  if ob.name.begins_with("Silk"):
   var k=ob.get_index()
   ob.rotation.x=-.055*speed-.1*sin(time*3+k*.33)
   ob.rotation.z=ob.position.x*1.52+.12*sin(time*2.5+k*.28)

func ship_mesh():
 var hull=Color("462f2b")
 loft(-U*.72,Vector3.ZERO,1.4,4.1,2,5,hull,12)
 loft(Vector3.ZERO,U*.14,2.03,5.01,2.03,5.01,brass,12)
 loft(U*.14,U*.16,2,5,0,0,hull,12)
 for j in 3:
  var y=.15+j*.84
  var r=1.05-j*.17
  loft(U*y,U*(y+.67),r,r*1.5,r,r*1.5,ink,8)
  loft(U*(y+.33),U*(y+.44),r+.04,r*1.5+.04,r+.04,r*1.5+.04,gold,8)
  loft(U*(y+.65),U*(y+1.1),r*1.46,r*1.95,0,0,teal,8)
 for s in [-1,1]:
  var pole=Z*s*3.5
  tube(pole,pole+U*3.9,.06,.035,brass)
  quad(pole+U*3.81,pole+U*3.26,pole+U*3.06+X*2,pole+U*3.61+X*2,scarlet,Z)
 return upload()
