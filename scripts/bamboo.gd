extends RefCounted
# Double-edged blade, ridged jade fuller, bamboo ferrules and a cloud guard.
# Built once into a single mesh. The gallery uses that same mesh.
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const gold=Color("d89a3f")
const pale=Color("ffeab2")
const bronze=Color("784422")
const green=Color("0f6150")
const jade=Color("20ca99")
const dark=Color("072e30")
const edge=Color("defff1")
var fine=true
var f=preload("res://scripts/forge.gd").new()

func profiles(y,w,h):
 return [Vector3(0,y,h),Vector3(.28*w,y,h*.86),Vector3(.72*w,y,h*.54),Vector3(.908*w,y,h*.33),Vector3(w,y,0)]

func stalk(y,w,span,tint):
 f.loft(Y*y,Y*(y+span),w,w*.81,w*.96,w*.8,tint,10 if fine else 5)

func leaf(origin,tip,arch,width,tint):
 var side=(tip-origin).cross(Z).normalized()
 var a=origin
 var b=origin
 var c=origin
 var steps=8 if fine else 3
 for j in range(1,steps+1):
  var t=j/float(steps)
  var swell=sin(t*PI)
  var p=origin.lerp(tip,t)+arch*swell
  var l=p+side*swell*width
  var r=p-side*swell*width
  var vein=p+Z*signf(origin.z)*.008*swell
  f.quad(a,b,vein,l,tint)
  f.quad(b,c,r,vein,tint.darkened(.36))
  if fine and j>1 and j<8:f.tube(b,vein,.0018,.0011,pale,3)
  a=l
  b=vein
  c=r

func build(detailed=true):
 fine=detailed
 var sections=[profiles(.0,.043,.021),profiles(.126,.055,.021),profiles(.644,.042,.016),profiles(.816,.032,.012),profiles(.958,.0004,.0004)]
 for sign_x in [-1.,1.]:
  for sign_z in [-1.,1.]:
   var basis=Vector3(sign_x,1.,sign_z)
   var cols=[Color("135b57"),Color("259980") if sign_x==sign_z else Color("137163"),Color("73ebbc"),edge]
   for i in range(1,sections.size()):
    var last=sections[i-1]
    var ring=sections[i]
    for k in 4:
     f.quad(last[k]*basis,last[k+1]*basis,ring[k+1]*basis,ring[k]*basis,cols[k])
   # Thin inner edge, alternating bamboo leaves and bract at the guard.
   f.tri(Vector3(.013,.09,.021)*basis,Vector3(.011,.09,.021)*basis,Vector3(.007,.76,.0149)*basis,pale)
   for j in 5:
    var start=.119+.067*j+(0.024 if sign_x<0 else 0.)
    var z0=(.022-(start-.1)*.009)*sign_z
    var p=Vector3(0,start,z0)
    f.tri(p,p+Vector3(.018*sign_x,.027,0),p+Vector3(.023*sign_x,.053,-.00041*sign_z),gold)
    f.tri(p,p+Vector3(.009*sign_x,.026,0),p+Vector3(.018*sign_x,.027,0),pale)
   var a=Vector3(sign_x*.019,.022,.014*sign_z)
   leaf(a,Vector3(sign_x*.146,.084,.006*sign_z),Y*.012,.027,gold)
   leaf(a+Z*sign_z*.009,Vector3(sign_x*.083,.142,.018*sign_z),X*sign_x*.009,.017,green)
   if not fine:continue
   leaf(a+Z*sign_z*.017,Vector3(sign_x*.112,.023,.019*sign_z),-Y*.019,.011,pale)
   leaf(a+Z*sign_z*.022,Vector3(sign_x*.038,.113,.025*sign_z),-X*sign_x*.008,.012,gold)
   var last=Vector3(.035*sign_x,.004,.017*sign_z)
   for i in 13:
    var t=i/12.
    var r=(1.-.82*t)*.043
    var ang=-2.39+t*TAU
    var p=Vector3((.074+r*cos(ang))*sign_x,.025+r*.62*sin(ang),.018*sign_z)
    f.tube(last,p,.0055-.003*t,.0053-.003*t,gold,5)
    last=p
 for s in [-1.,1.]:
  var c=Z*.035*s+Y*.026
  if fine:f.tube(Y*.102+Z*.023*s,Y*.68+Z*.016*s,.0028,.0008,pale,4)
  for j in 4:
   var a=Vector3(cos(j*PI*.5)*.036,sin(j*PI*.5)*.058,0)
   var b=Vector3(cos((j+1)*PI*.5)*.036,sin((j+1)*PI*.5)*.058,0)
   f.tri(c+a,c+b,c+Z*s*.012,gold if j%2 else pale)
   f.tri(c+a*.65+Z*s*.013,c+b*.65+Z*s*.013,c+Z*s*.023,jade if j%2 else green)
 stalk(-.243,.022,.253,dark if fine else green)
 for i in range(3):
  var y=-.232+i*.071
  if not fine:
   stalk(y,.024,.013,gold)
   continue
  stalk(y,.023,.009,bronze)
  stalk(y+.008,.024,.006,pale)
  stalk(y+.014,.0215,.048,green)
  stalk(y+.063,.023,.006,gold)
 stalk(-.042,.029,.032,gold)
 stalk(-.257,.031,.028,gold)
 f.loft(Y*-.281,Y*-.257,.014,.014,.03,.025,green,8)
 for j in (12 if fine else 0):
  var a=PI*2*j/12.
  f.tube(Vector3(.021*cos(a),-.295+.021*sin(a),0),Vector3(.021*cos(a+PI/6),-.295+.021*sin(a+PI/6),0),.0036,.0036,gold,4)
 for i in (6 if fine else 2):
  var angle=TAU*i/6
  var d=X*cos(angle)+Z*sin(angle)
  f.tube(Y*(-.311 if fine else -.277)+d*.002,Y*(-.445+.032*cos(i*7.))+d*.018,.004,.001,jade if i%2 else gold,4)
 var raw=f.upload()
 if fine:return raw
 var indexed=SurfaceTool.new()
 indexed.create_from(raw,0)
 indexed.index()
 return indexed.commit()
