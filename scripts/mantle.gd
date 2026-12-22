extends "res://scripts/forge.gd"
# Geometry in metres. Shoulder and elbow joints have independent pivots.
const jade=Color("38ceb0")
const bronze=Color("8e6235")
const gilt=Color("dda953")
const glint=Color("ffe2a0")
const tarnish=Color("4a351e")
const armour=Color("192e35")
const cloth=Color("135159")
const night=Color("10232e")
const black=Color("10121b")
var hero
var paints=[]
var shoulders=[]
var elbows=[]
var legs=[]
var bank=0.
var run=0.
var arc=0.
var salute=0.
var pose=0
var side_motion=0.
func section(parent,id,offset=Vector3.ZERO,flex=0,mane=false):
 var item=part(parent,id,offset)
 var slot=flex*2+int(mane)
 while paints.size()<=slot: paints.append(null)
 if paints[slot]==null:
  var shader=ShaderMaterial.new()
  shader.shader=preload("res://art/brocade.gdshader")
  shader.set_shader_parameter("flex",float(flex))
  shader.set_shader_parameter("art",float(mane))
  paints[slot]=shader
 item.material_override=paints[slot]
 item.extra_cull_margin=1.5
 return item

func curve(a,b,c,d,t):
 var u=1.-t
 return a*u*u*u+3.*b*t*u*u+3.*c*t*t*u+d*t*t*t

func strand(a,b,c,d,r1,r2,col,n=13):
 var p=a
 for i in range(1,n+1):
  var t=i/float(n)
  var q=curve(a,b,c,d,t)
  tube(p,q,lerpf(r1,r2,t-1./n),lerpf(r1,r2,t),col,6)
  p=q

func profile(rows,col,count=32,fold=.0):
 for i in range(1,rows.size()):
  var a=rows[i-1]
  var b=rows[i]
  loft(U*a[0]+Z*a[3],U*b[0]+Z*b[3],a[1],a[2],b[1],b[2],col,count,fold)

func medallion(o,w,s):
 var k=X*s
 for i in 4:
  var a=k.rotated(Z,PI*.5*i)
  var b=Z.cross(a)
  strand(o+a*w*.17,o+(a*1.16+b*.91)*w,o+(a*1.16-b*.78)*w,o+a*w*.29+Z*.006,w*.066,w*.033,gilt,10)
  tube(o+a*w*.3+Z*.006,o+(a+b)*.61*w,w*.052,0,bronze)
 ball(o+Z*.004,Vector3(.36,.43,.24)*w,gilt)
 ball(o+Z*w*.19,Vector3(.235,.32,.21)*w,jade)

func hairpin():
 ball(U*.681-Z*.027,Vector3(.108,.154,.111),Color("d39f74"),24)
 tube(U*.43,U*.633,.079,.063,Color("bf8d69"),16)
 for s in [-1,1]:
  var k=X*s
  ball(U*.663+X*.108*s,Vector3(.019,.037,.021),Color("e5ac83"))
  strand(k*.014+U*.705-Z*.14,k*.054+U*.716-Z*.134,k*.071+U*.725-Z*.122,k*.088+U*.71-Z*.112,.005,.002,ink)
  tube(k*.025+U*.678-Z*.137,k*.073+U*.687-Z*.118,.006,.004,black)
  strand(k*.111+U*.818,k*.122+U*.688-Z*.114,k*.127+U*.57-Z*.053,k*.096+U*.461-Z*.035,.018,.002,black)
 tube(-Z*.137+U*.676,-Z*.156+U*.64,.009,.011,Color("b77c5c"))
 tube(-Z*.123-X*.026+U*.609,-Z*.123+X*.025+U*.609,.004,.003,Color("8d4d44"))
 ball(U*.733+Z*.022,Vector3(.127,.166,.135),black,32)
 ball(U*.921+Z*.058,Vector3(.074,.092,.066),black,24)
 for i in 33:
  var a=(i-16)*.13
  var j=Vector3(sin(a),0,cos(a))
  var v=j*.126+U*(.609+.14*abs(a)*.36)+Z*.013
  strand(v,j*.149+U*.774,j*.139+U*.846+Z*.04,U*.916+Z*.062,.005,.002,Color("262130") if i%4==0 else black,9)
 for i in 4:
  var y=U*(.865+i*.019)+Z*.058
  loft(y,y+U*.018,.083,.077,.078,.074,bronze if i%2==0 else gilt,22)
 for s in [-1,1]:
  var k=X*s
  var o=U*.919+Z*.063
  tube(o,o+k*.158+U*.018,.009,.005,gilt)
  ball(o+k*.156+U*.018,Vector3(.013,.013,.013),jade)
  strand(o+k*.073,o+k*.107+U*.059,o+k*.027+U*.055,o+U*.122,.008,.003,gilt)
 medallion(U*.937+Z*.133,.043,1)
 section(hero,"Hairpin")
func head():
 hairpin()
 # Tapered locks leave the mantle visible, independently from the floating tails.
 for i in 38:
  var f=i/37.
  var j=2.4*i
  var h=.91+.31*sin(j*.37)+.09*cos(j)
  var a=Vector3(cos(j)*.049,.908,sin(j)*.037+.097)
  var b=Vector3(cos(j)*.079,.816,.232+sin(j)*.047)
  var c=Vector3(-.072+cos(j)*.14,.417,.24+sin(j)*.059)
  var d=Vector3(-.19+.21*sin(i*2.154),.827-h,.319+.183*f)
  var col=[Color("13131d"),Color("1a1724"),Color("211d2a"),Color("0b0d16")][i%4]
  strand(a,b,c,d,.037 if i<22 else .016,.001,col,22)
  if i%3==1:
   strand(a+Z*.024,b+Z*.042,c+Z*.035,d,.0023,0,Color("584844"),21)
 for s in [-1,1]:
  for j in 4:
   var k=X*s
   strand(U*.789+Z*.05+k*.076,U*.619+Z*.19+k*.106,U*.21+Z*.181+k*(.17+j*.009),U*(-.09-j*.049)+Z*.327+k*(.178+j*.033),.01,0,Color("211c27"),20)
 section(hero,"LongHair",Vector3.ZERO,2,true)

func torso():
 profile([[-.165,.153,.109,0],[-.059,.137,.107,0],[.08,.154,.122,0],[.255,.208,.138,0],[.389,.229,.135,0],[.447,.157,.114,0],[.492,.103,.095,0]],armour,40,.038)
 profile([[.405,.178,.117,0],[.498,.109,.109,0],[.555,.091,.094,0]],night,34)
 for j in 4:
  var v=U*(.461+j*.026)
  loft(v,v+U*.006,.147-j*.016,.115-j*.005,.14-j*.016,.114-j*.005,gilt if j%2==0 else bronze)
 for i in 9:
  var t=i*.036
  var z=.109+.093*t
  for s in [-1,1]:
   var a=U*(.008+t)+Z*z
   var b=X*s*(.106+t*.239)+U*(.071+t)+Z*(z-.011)
   var c=X*s*(.161+t*.19)+U*(.105+t)+Z*.039
   var k=U*.041
   quad(a,b,b+k,a+k,cloth if i%3==0 else armour)
   quad(b,c,c+k,b+k,armour)
   cord([a+Z*.005,b+Z*.005,c+Z*.005],.0042,bronze if i%2 else Color("678e85"))
   for j in 4: ball(b.lerp(c,j*.22)+Z*.009+U*.008,Vector3.ONE*.0047,gilt)
 for s in [-1,1]:
  var k=X*s
  for j in 3:
   strand(k*.009+U*.148+Z*.156,k*(.148+j*.011)+U*.294+Z*.153,k*.117+U*.371+Z*.116,k*(.204+j*.012)+U*.452+Z*.079,.006,.004,gilt if j==0 else bronze)
  strand(U*.217+Z*.152,k*.094+U*.26+Z*.178,k*.053+U*.399+Z*.152,k*.184+U*.41+Z*.124,.011,.005,bronze)
  strand(U*.198+Z*.166,k*.142+U*.176+Z*.147,k*.125+U*.32+Z*.17,k*.083+U*.274+Z*.176,.005,.001,gilt)
 medallion(U*.204+Z*.174,.074,1)
 for i in 6:
  var v=U*(-.128+i*.021)
  loft(v,v+U*.022,.172,.135,.169,.135,[bronze,night,cloth,night,brass,gilt][i],36)
 for i in 17:
  var a=(i-8)*.182
  var o=Vector3(.173*sin(a),-.076,.139*cos(a))
  ball(o,Vector3(.014,.027,.012),gilt if i%2 else tarnish)
 medallion(-U*.07+Z*.153,.056,-1)
 section(hero,"Mantle")
func arms(s):
 var side=X*s
 var joint=Node3D.new()
 hero.add_child(joint)
 joint.position=side*.202+U*.344
 shoulders.append(joint)
 # Thumb-side flare, three overlapping vanes, repoussé ridges and a curled horn.
 ball(side*.047+U*.036,Vector3(.133,.10,.154),tarnish,26)
 for j in 3:
  var o=side*(.046+.012*j)+U*(.021-j*.047)
  for i in 18:
   var a=i*PI/18.
   var b=(i+1)*PI/18.
   var p=side*(sin(a)*.132)+Z*(cos(a)*.159)
   var q=side*(sin(b)*.132)+Z*(cos(b)*.159)
   var v=o+p+U*(.021*sin(a))
   var w=o+q+U*(.021*sin(b))
   var h=o+p*.87+U*.069
   var k=o+q*.87+U*.069
   quad(v,w,k,h,armour if j>0 else tarnish)
   tube(v,w,.009,.009,bronze)
   tube(v+U*.009,w+U*.009,.003,.003,glint)
   if i%3==0: ball(v.lerp(h,.32),Vector3.ONE*.007,gilt)
  var root=o+Z*.151
  cord([root+side*.084+U*.015,root+side*.033-U*.049,root-side*.073+U*.012],.009,bronze)
  cord([root+side*.081+U*.019+Z*.008,root+side*.033-U*.04+Z*.008,root-side*.073+U*.013+Z*.008],.003,gilt)
 var center=side*.053+U*.048+Z*.149
 for j in 5:
  var y=j*.012
  strand(center-side*.09-U*.051+U*y,center-side*.028+U*(.154-y),center+side*.094-U*y,center+side*.139+U*(.126-y),.011,.004,gilt if j%2==0 else tarnish)
 var root=center+side*.036-U*.023+Z*.017
 var prev=root
 for j in 38:
  var a=j*.278
  var q=root+(side*cos(a)+U*sin(a))*(.008+.00126*j)
  tube(prev,q,.006,.005,gilt if j%6 else glint)
  prev=q
 ball(root+Z*.005,Vector3(.012,.013,.013),jade)
 strand(side*.036+U*.038,side*.078+U*.155,side*.137+U*.128,side*.166+U*.187,.041,.001,bronze)
 for i in 9:
  var r=U*(.098-i*.011)+side*(.051+i*.01)
  cord([r+Z*.129,r+Z*.052+U*.043,r-Z*.081+U*.042,r-Z*.142],.005,gilt if i%2 else tarnish)
 section(joint,"Pauldrons")
 profile([[-.31,.066,.067,0],[-.276,.085,.083,0],[-.223,.067,.071,0],[-.17,.082,.087,0],[-.081,.081,.087,0],[.019,.081,.082,0]],night,28,.05)
 for i in 8:
  var v=-U*(.144+i*.017)
  loft(v,v+U*.007,.082,.086,.08,.084,brass if i==0 else cloth,22)
 section(joint,"UpperArm")
 var elbow=Node3D.new()
 joint.add_child(elbow)
 elbows.append(elbow)
 elbow.position=-U*.278
 profile([[-.271,.039,.036,0],[-.21,.05,.051,0],[-.106,.067,.065,0],[-.08,.082,.086,0],[0,.076,.081,0]],armour,24,.07)
 for i in 6:
  var v=-U*(.239-i*.031)
  var r=.049+i*.0052
  loft(v,v+U*.01,r,r,r*.96,r*.96,bronze if i%2 else gilt)
 strand(-U*.22+Z*.046,side*.092-U*.146+Z*.051,-side*.045-U*.122+Z*.083,side*.026-U*.072+Z*.087,.005,.002,glint)
 var palm=-U*.295
 ball(palm,Vector3(.03,.054,.044),Color("cc9370"),14)
 for i in 4:
  var a=palm-U*.034+Z*((i-1.5)*.018)
  var b=a-U*(.076 if i<2 else .038)-side*(.012 if i<2 else .03)
  tube(a,b,.011,.008,Color("e7b38e"))
 tube(palm-Z*.028,palm-Z*.059-U*.039-side*.016,.017,.009,Color("d09977"))
 section(elbow,"Glove")

func robes():
 # Multiple asymmetric panels and a central brocade train, with separate flutter weights.
 for s in [-1,1]:
  var hip=Node3D.new()
  hero.add_child(hip)
  hip.position=X*s*.086-U*.112
  legs.append(hip)
  tube(Vector3.ZERO,-U*.431,.084,.073,night)
  tube(-U*.414,-U*.843+Z*.105,.074,.044,black)
  for i in 7:
   var t=.59+.05*i
   var v=(-U*.414).lerp(-U*.843+Z*.105,t)
   loft(v,v+U*.007,.061,.058,.06,.057,bronze if i%3==0 else armour)
  ball(-U*.868+Z*.065,Vector3(.052,.068,.119),ink)
  tube(-U*.887+Z*.071,-U*.916+Z*.068,.073,.074,bronze)
  section(hip,"Boot")
 for i in 24:
  var a=(i-12)*TAU/24.
  var pts=[]
  var length=.693+.163*cos(2*a)+.037*sin(7*a)
  for j in 14:
   var t=j/13.
   var r=.159+.162*t
   var ring=[]
   for k in 5:
    var b=a+(k-2)*.082+sin(t*3.+a)*t*.091
    var w=r*(1.+.052*sin(k*1.8+t*3.))
    ring.append(Vector3(sin(b)*w,-.103-length*t+.035*abs(k-2)*t*t,cos(b)*w*.79+t*t*.238))
   if j>0:
    for k in 4:
     var tint=cloth if i%5==0 else (armour if i%2 else night)
     quad(pts[k],pts[k+1],ring[k+1],ring[k],tint)
     if j==13: tube(ring[k],ring[k+1],.006,.006,gilt)
    if i%3==0:
     tube(pts[1],ring[1],.003,.003,bronze)
   pts=ring
 for side in [-1,0,1]:
  var old=[]
  for i in 23:
   var t=i/22.
   var pts=[]
   for k in 9:
    var u=(k-4)*.25
    var width=.083+.059*t if side==0 else .051+.064*t
    var x=side*(.125+.182*t+.014*sin(t*9))+width*u
    var y=-.112-t*(.95-.089*abs(side))+.123*abs(u)*t*t
    var z=.148+.209*t+.247*t*t-abs(side)*.056+.019*cos(u*5.+t*6.)-.023*u*u
    pts.append(Vector3(x,y,z))
   if i>0:
    for k in 8:
     quad(old[k],old[k+1],pts[k+1],pts[k],night if side else cloth)
     if i==22 or i==21: tube(pts[k],pts[k+1],.004,.004,gilt)
    for k in [0,1,7,8]:
     tube(old[k]+Z*.004,pts[k]+Z*.004,.004,.004,gilt if k%8==0 else bronze)
    if i>3 and i<21:
     var k=[1,2,3,4,3,2][i%6]
     tube(old[k]+Z*.012,pts[k+1]+Z*.012,.003,.003,bronze)
     tube(old[8-k]+Z*.012,pts[7-k]+Z*.012,.003,.003,bronze)
   old=pts
 for s in [-1,1]:
  for j in 3:
   var prev=Vector3(.15*s,-.107,.072)
   for i in range(1,28):
    var t=i/27.
    var p=curve(Vector3(.15*s,-.107,.072),Vector3(.33*s,-.37,.13),Vector3(.18*s,-.57,.441),Vector3(s*(.37+.116*j),-.87-j*.075,.77+.19*j),t)
    var w=X*(.026-j*.005)+Z*sin(t*8.)*.013
    quad(prev-w,prev+w,p+w,p-w,cloth if j==0 else night)
    tube(prev+w,p+w,.003,.003,gilt)
    prev=p
   ball(prev,Vector3(.015,.021,.016),gilt)
 section(hero,"Brocade",Vector3.ZERO,1)

func make(world):
 hero=Node3D.new()
 world.add_child(hero)
 head()
 torso()
 arms(-1)
 arms(1)
 robes()
 return hero

func move(g,time,dt):
 var lateral=g.speed.dot(X.rotated(U,g.angle))
 var k=minf(1,dt*10)
 run=lerpf(run,minf(1,g.speed.length()*.104),k)
 bank=lerpf(bank,lateral*.024,k)
 side_motion=lerpf(side_motion,lateral/9.,k*.48)
 var impulse=clampf((g.cooldown[4]-1.69)*2,0,1)
 var pulse=sin(PI*clampf(g.cast/.34,0.,1.))
 var swing=sin(g.chain*PI*.5)
 var sway=sin(time*1.91)
 salute=lerpf(salute,1.0 if g.vision or g.cast>0 else .0,k*.74)
 arc=lerpf(arc,swing*pulse,k)
 hero.position=g.p+U*(.043*sin(time*2.7))
 hero.rotation=Vector3(-run*.27+g.hit*.51-.32*impulse-.07*pulse,g.angle-.186-salute*.37+arc*.31,-bank+.029*sway+arc*.119)
 shoulders[0].rotation=Vector3(-.118+.28*run-.3*pulse,0,-.316-.139*sway-.42*salute-.38*impulse)
 shoulders[1].rotation=Vector3(.082+.34*run+.94*salute+.46*pulse,.11,.22+.065*sway+.29*salute+.23*arc)
 elbows[0].rotation=Vector3(.28+.44*salute,-.17,-.045)
 elbows[1].rotation=Vector3(.43+.33*pulse+.25*salute,-.37-.31*arc,-.12)
 var focus=clampf(g.charge*3.+g.volley*1.9,0.,1.)
 if focus>0:
  var thrust=smoothstep(.0,.12,g.volley)
  shoulders[1].rotation.x=lerpf(shoulders[1].rotation.x,.62+1.04*thrust,focus)
  elbows[1].rotation.x=lerpf(elbows[1].rotation.x,1.51-1.33*thrust,focus)
  shoulders[0].rotation.z-=focus*.41
  hero.rotation.y-=focus*.35
 legs[0].rotation=Vector3(-.29-.32*run-.061*sway,.05,-.07)
 legs[1].rotation=Vector3(.104-.28*run+.04*sway,-.133,.046)
 for m in paints:
  if m:
   m.set_shader_parameter("time_s",time)
   m.set_shader_parameter("flight",run+impulse*.62)
   m.set_shader_parameter("drift",side_motion)
   m.set_shader_parameter("hurt",g.hit)
   m.set_shader_parameter("spark",maxf(pulse*.49,g.pulse*3.))
   m.set_shader_parameter("light",float(g.vision))
