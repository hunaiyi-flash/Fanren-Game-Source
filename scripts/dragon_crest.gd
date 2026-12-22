extends RefCounted
# Symmetric sectional armour. Snout points down -Z. The raised lip of each
# scale is a separate facet, so the ridges remain legible when backlit.
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const bronze=Color("74411c")
const under=Color("42241b")
const gilt=Color("c08a41")
const sun=Color("f1c778")
const pale=Color("fff0bd")
const pupil=Color("230e12")

static func lamella(m,center,x,y,lift,shade):
 var p=center+lift
 var prev=center-y
 for uv in [Vector2(.87,-.51),Vector2(1.,.12),Vector2(.74,.69),Vector2(.24,.97),Vector2(-.24,.97),Vector2(-.74,.69),Vector2(-1.,.12),Vector2(-.87,-.51),Vector2(0.,-1.)]:
  var next=center+x*uv.x+y*uv.y
  var norm=(prev-p).cross(next-p).normalized()
  if norm.dot(lift)<0.:norm=-norm
  m.tri(prev,next,p,shade,norm)
  m.quad(prev,next,next.lerp(p,.084),prev.lerp(p,.084),sun,norm)
  prev=next

static func face(m):
 # [fore-aft, width, floor, height]. Continuous bridge and flared muzzle.
 var slices=[[-.972,.122,-.105,.108],[-.897,.239,-.138,.173],[-.749,.266,-.126,.19],[-.574,.267,-.097,.183],[-.406,.337,-.119,.247],[-.201,.406,-.144,.376],[.053,.472,-.19,.421],[.305,.38,-.166,.328],[.474,.196,-.071,.184]]
 var past=[]
 for section in slices:
  var row=[]
  for i in 19:
   var a=i*PI/18.
   var point=Vector3(section[1]*cos(a),lerpf(section[2],section[3],pow(maxf(0.,sin(a)),.72)),section[0])
   row.append(point)
   if i>0 and past.size():
    var n=Vector3(cos(a-.087),sin(a-.087),-.16).normalized()
    m.quad(past[i-1],past[i],point,row[i-1],bronze if i%3 else gilt,n)
  if past.size():m.quad(past[0],past[18],row[18],row[0],under,-U)
  else:
   for i in 18:m.tri(row[i],row[i+1],-Z*.972-U*.102,bronze,-Z)
  past=row
 for j in 7:
  var point=Vector3(0.,[.177,.189,.194,.234,.311,.394,.426][j],-.82+j*.132)
  lamella(m,point,X*(.099+.019*j),Z*.123+U*(.041 if j in [2,3,4] else .017),U*.053,gilt)
 # Tapered upper jaw with flared alae. Recess each slanted nostril
 # in a continuous rim instead of putting two spheres on the nose.
 for s in [-1.,1.]:
  var h=X*s
  var nose=h*.157+U*.063-Z*.944
  var along=h*.063+U*.036+Z*.032
  var across=U*.024-h*.016+Z*.006
  var outward=(h*.47+U*.37-Z).normalized()
  for j in 20:
   var a=TAU*j/20.
   var b=TAU*(j+1)/20.
   var v=along*cos(a)+across*sin(a)
   var w=along*cos(b)+across*sin(b)
   var l=nose+v*1.34+outward*.018
   var r=nose+w*1.34+outward*.018
   m.tri(nose-outward*.011,nose+v,nose+w,pupil)
   m.quad(nose+v,nose+w,r,l,under)
   m.quad(l,r,nose+w*1.65,nose+v*1.65,gilt if j>10 else sun)
   m.quad(nose+v*1.65,nose+w*1.65,nose+w*2.16-outward*.051,nose+v*2.16-outward*.051,bronze)
  m.tube(h*.008-U*.078-Z*.991,h*.234-U*.074-Z*.893,.023,.046,bronze,11)
  m.tube(h*.014-U*.093-Z*1.003,h*.247-U*.092-Z*.899,.007,.014,sun)
  for j in 4:
   var lip=h*(.029+j*.048)-Z*(.973-j*.018)-U*.089
   m.tube(lip,lip-U*(.069+.014*j)+Z*.015,.022,.002,pale)
  m.ball(h*.344+U*.145-Z*.332,Vector3(.124,.092,.138),under,16)
  m.ball(h*.379+U*.144-Z*.377,Vector3(.092,.047,.09),Color("ffb439"),16)
  m.ball(h*.414+U*.146-Z*.425,Vector3(.056,.041,.048),pale,12)
  m.ball(h*.433+U*.152-Z*.453,Vector3(.016,.048,.026),pupil,11)
  m.ball(h*.446+U*.169-Z*.47,Vector3(.009,.013,.009),pale)
  m.tube(h*.31+U*.131-Z*.506,h*.451+U*.22-Z*.361,.028,.038,bronze,11)
  for j in 3:
   var a=h*(.198+.029*j)+U*(.154+.053*j)-Z*(.551-.043*j)
   var b=h*(.489-.04*j)+U*(.315+.054*j)-Z*.218
   m.tube(a,b,.046,.056,gilt if j!=1 else sun,9)
   m.tube(b,b+h*.166+U*.102+Z*.357,.056,.002,sun,9)
  for j in 6:
   var q=h*(.241+.017*j)+U*.006-Z*(.828-j*.098)
   lamella(m,q,h*.035+Z*.076,U*.112,h*.038,bronze)
  for j in 4:
   for k in 3:
    var q=h*(.366+.016*j+.018*k)+U*(-.094+k*.119)+Z*(-.183+j*.131)
    lamella(m,q,h*.026+Z*.116,U*.096+Z*.047,h*.072,gilt if k==1 else bronze)
  for j in 8:
   var anchor=h*(.199+.011*j)-U*.084-Z*(.829-.073*j)
   var tooth=.104 if j%2==0 else .074
   if j in [1,5]:tooth=.227
   var mid=anchor-U*tooth*.73+Z*.016
   m.tube(anchor,mid,.031,.016,pale,8)
   m.tube(mid,anchor-U*tooth+Z*.043,.016,.002,pale)
  m.tube(h*.226-U*.116-Z*.87,h*.36-U*.094-Z*.212,.027,.044,sun,9)

static func chin(m):
 m.ball(-Z*.492-U*.19,Vector3(.261,.095,.44),bronze,18)
 m.ball(-Z*.51-U*.119,Vector3(.228,.059,.378),Color("581d20"),14)
 m.ball(-Z*.415-U*.101,Vector3(.145,.048,.24),Color("98412e"))
 for s in [-1.,1.]:
  var h=X*s
  m.tube(h*.17-Z*.861-U*.16,h*.316-Z*.177-U*.132,.051,.068,gilt,11)
  for j in 7:
   var p=h*(.17+.012*j)-Z*(.815-.086*j)-U*.143
   m.tube(p,p+Z*.029+U*(.125 if j in [0,4] else .076),.023,.001,pale)
  for j in 4:
   var p=h*.117-Z*(.792-.106*j)-U*.23
   m.tube(p,p+h*(.11+.02*j)+Z*.36-U*.174,.043,.003,sun)
 for j in 6:
  lamella(m,-U*.262+Z*(j*.084-.738),X*(.196+.012*j),Z*.102,-U*.041,gilt)

static func coat(m):
 m.tube(-Z*.64,Z*.64,.982,.982,bronze,20)
 for k in 2:
  for j in 16:
   var angle=(j+.5*k)*TAU/16.
   var axis=U.rotated(Z,angle)
   if axis.y<-.73:continue
   var across=X.rotated(Z,angle)
   var q=axis*1.006+Z*(k*.53-.267)
   lamella(m,q,across*.249,Z*.435,axis*.102,bronze if j%2 else gilt)
 # The underside has broad, articulated belly scutes.
 for j in 8:
  var a=-U.rotated(Z,(j-4.)*.211)
  var b=-U.rotated(Z,(j-3.)*.211)
  var normal=(a+b).normalized()
  for i in [-1.,1.]:
   var lip=Z*(.28+.49*i)
   m.quad(a*1.02+lip-Z*.51,b*1.02+lip-Z*.51,b*1.078+lip,a*1.078+lip,gilt if j in [0,7] else sun,normal)
   m.quad(a*1.078+lip-Z*.04,b*1.078+lip-Z*.04,b*1.078+lip,a*1.078+lip,bronze,normal)
 for s in [-1.,1.]:
  var h=X*s
  var peak=U*1.46+Z*1.04
  m.tri(h*.139+U*.94-Z*.29,h*.082+U*1.14+Z*.47,peak,gilt)
  m.tri(h*.139+U*.94-Z*.29,peak,U*1.34+Z*.16,sun)
  m.tube(h*.877-U*.612-Z*.61,h*.877-U*.612+Z*.61,.043,.043,sun,5)
 m.tube(U*1.31+Z*.16,U*1.46+Z*1.04,.057,.002,pale)
