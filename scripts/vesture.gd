extends "res://scripts/mantle.gd"
# Drape reconstructed from the rear view in 01 and the profile in 07.
const silk=Color("185270")
const deep=Color("0e2c40")
const turquoise=Color("206779")
const edge=Color("d5bf87")
const silvery=Color("87b1bf")
const midnight=Color("0c1822")

func head():
 # Loose half-up hair with low bun, horizontal pin and twin silk ties.
 ball(U*.679-Z*.021,Vector3(.108,.152,.112),Color("dda87e"),24)
 tube(U*.423,U*.652,.076,.069,Color("c58b63"),18)
 ball(U*.725+Z*.011,Vector3(.127,.16,.136),black,28)
 ball(U*.722+Z*.144,Vector3(.078,.071,.058),Color("1f1921"),24)
 for s in [-1,1]:
  var k=X*s
  ball(U*.654+k*.107,Vector3(.018,.039,.022),Color("d69f78"))
  strand(k*.019+U*.708-Z*.136,k*.054+U*.716-Z*.13,k*.081+U*.721-Z*.108,k*.089+U*.707-Z*.094,.005,.002,ink)
  tube(k*.019+U*.676-Z*.133,k*.078+U*.684-Z*.109,.006,.003,black)
  strand(k*.022+U*.847-Z*.061,k*.162+U*.755-Z*.145,k*.133+U*.567-Z*.151,k*.119+U*.424-Z*.097,.013,.0005,black)
  for i in 22:
   var h=i*.0061
   var b=Vector3((.102+h*.23)*s,.87-h,-.049)
   var c=Vector3((.148+h*.20)*s,.847-h*1.58,.097)
   var d=Vector3(.017*s,.774-h*.56,.191)
   strand(k*.007+U*(.863-h*.48)-Z*(.04+h*.53),b,c,d,.007,.003,Color("28202a") if i%4==1 else black,12)
  tube(U*.76+Z*.187,U*.764+Z*.204+k*.169,.006,.005,gilt)
  ball(U*.765+Z*.205+k*.169,Vector3(.009,.011,.013),edge)
  strand(U*.74+Z*.201,U*.82+k*.027+Z*.197,U*.735+k*.055+Z*.201,U*.814+k*.09+Z*.162,.007,.002,edge)
 tube(-Z*.135+U*.679,-Z*.154+U*.638,.008,.012,Color("b87954"))
 tube(-Z*.123-X*.024+U*.609,-Z*.123+X*.024+U*.609,.004,.003,Color("8a4342"))
 ball(U*.755+Z*.204,Vector3(.022,.029,.017),gilt)
 ball(U*.755+Z*.214,Vector3(.014,.019,.015),Color("931a2a"))
 section(hero,"PhoenixPin")
 # Continuous curved sheets and finer flyaways share a common sway.
 for r in 4:
  var prev=[]
  for j in 26:
   var t=j/25.
   var row=[]
   for m in 27:
    var u=m/13.-1.
    var width=.103+.044*sin(t*PI)+r*.006
    var x=u*width*(1.-.48*t*t*t)-.069*t*t+.029*sin(5.*t+.38*r)*t
    var z=.124+.158*t+.156*t*t-.089*u*u+.016*r+.007*sin(13*u+5*t)
    var y=.792-t*(1.065-.092*r+.076*cos(m*12.81)+.027*sin(m*43.))+.025*abs(u)*t
    row.append(Vector3(x,y,z))
   if j:
    for m in 26:
     var c=[Color("14111a"),Color("221c22"),Color("171419"),Color("1b171c")][m%4]
     quad(prev[m],prev[m+1],row[m+1],row[m],c)
   prev=row
 for i in 32:
  var s=-1 if i%2 else 1
  var a=Vector3(s*.074,.76,.073)
  var b=Vector3(s*(.154+i*.00082),.49,.147+.034*sin(i))
  var c=Vector3(s*(.17+sin(i)*.04),.019,.32)
  var d=Vector3(s*(.133+.081*sin(i*3.76))-.12,-.178-.26*sin(i*5.17),.46+.054*cos(i))
  strand(a,b,c,d,.005,0,black if i%3 else Color("382b27"),20)
 section(hero,"Locks",Vector3.ZERO,2,true)
 for i in 2:
  var w=X*.018
  var prev=U*.737+Z*.203
  for j in range(1,24):
   var t=j/23.
   var p=curve(U*.738+Z*.204,Vector3(.031,.492,.287),Vector3(-.085,.272,.361),Vector3(-.039+.116*i,.07-i*.176,.495),t)
   quad(prev-w,p-w,p+w,prev+w,silk if i else turquoise)
   tube(prev+w,p+w,.0018,.0015,Color("6e979c"),4)
   prev=p
 section(hero,"BlueRibbons",Vector3.ZERO,2)

func shoulder(s,u,t):
 var outer=sin(t*PI)
 var width=.093+.225*u
 return Vector3(width*s,.345+.158*outer-.135*(1-u)*(1-outer)+.068*u,.174-.36*t+.025*(1.-u))

func torso():
 profile([[-.14,.159,.135,0],[.081,.174,.122,0],[.36,.227,.148,0],[.454,.14,.103,0],[.534,.088,.097,0]],deep,36,.026)
 for s in [-1,1]:
  var k=X*s
  for i in 4:
   strand(U*.014+Z*.147+k*.008,k*.063+Z*.173+U*.063,k*(.168+i*.018)+U*.19+Z*.13,U*.392+k*.18+Z*.147,.01,.006,[armour,edge,deep,bronze][i])
   var a=k*(.087+.011*i)+U*.514
   strand(a,k*.157+U*.464-Z*.112,k*.022+U*.239-Z*.164,-k*.127-U*.034-Z*.094,.016,.009,[night,silvery,silk,gilt][i])
  var last=[]
  for j in 25:
   var t=j/24.
   var row=[]
   for i in 14:
    var u=i/13.
    row.append(shoulder(s,u,t))
   if j:
    for i in 13:
     var c=edge if i in [0,12] else (bronze if i in [1,11] else turquoise)
     quad(last[i],last[i+1],row[i+1],row[i],c)
    tube(last[12],row[12],.006,.005,gilt)
   last=row
  for z in [1,-1]:
   var v=Z*z
   var a=k*.106+U*.218+v*.182
   var top=k*.292+U*.431+v*.156
   for j in 3:
    strand(a+k*j*.022+U*.028*j,k*(.272+j*.005)+U*(.336+j*.013)+v*.193,k*.263+U*(.384-j*.02)+v*.19,top+k*.016*j-U*j*.019,.0065,.003,edge if j!=1 else bronze)
   for j in 3:
    var b=k*(.227-j*.032)+U*(.366-j*.039)+v*.19
    strand(b+U*.066,b-k*.071+U*.018,b+k*.008-U*.034,b+U*.006+k*.021,.005,.002,edge)
   ball(k*.256+U*.417+v*.177,Vector3(.011,.019,.012),gilt)
 for j in 6:
  var v=U*(-.108+j*.017)
  loft(v,v+U*.018,.175,.137,.172,.139,[bronze,black,night,night,black,edge][j],32)
 medallion(-U*.066+Z*.149,.049,1)
 section(hero,"CloudCollar")

func arms(s):
 # Retain the hand rig. The armoured sleeve is replaced by woven bell sleeves.
 super.arms(s)
 var joint=shoulders[-1]
 var fore=elbows[-1]
 joint.get_node("Pauldrons").hide()
 joint.get_node("UpperArm").hide()
 profile([[-.357,.079,.09,.02],[-.282,.093,.109,.024],[-.17,.097,.105,0],[-.09,.115,.123,0],[.021,.105,.108,0]],silk,28,.059)
 for j in 6:
  var o=-U*(.034+j*.014)
  loft(o,o+U*.015,.117,.127,.115,.126,midnight if j%2==0 else armour,36,.039)
  for i in 14:
   var a=i*TAU/14.+.21*(j%2)
   var q=Vector3(.113*cos(a),0.,.126*sin(a))
   ball(o+q,Vector3.ONE*.0047,brass,5)
 section(joint,"WovenShoulder")
 var prev=[]
 for j in 19:
  var t=j/18.
  var pts=[]
  for i in 37:
   var a=i*TAU/36.
   var d=(1.+sin(a))*.5
   var x=.084+.055*t
   var y=.089-t*(.315+.164*pow(d,1.8))
   var z=.088+.091*t
   pts.append(Vector3(cos(a)*x*(1.+.052*sin(5*a+5*t)),y,sin(a)*z+.115*t))
  if j:
   for i in 36:
    var c=silvery if j>16 else (deep if j>14 else silk)
    quad(prev[i],prev[i+1],pts[i+1],pts[i],c)
    if j==18: tube(pts[i],pts[i+1],.003,.003,edge,4)
  prev=pts
 section(fore,"BellSleeve")

func panel(a,t):
 var w=.17+.19*t
 var tail=cos(a)*.46+.54
 var hem=.855+.09*cos(2*a)+.032*sin(7*a)
 var r=w*(1.+.046*sin(13*a+4*t)+.055*cos(6*a-3*t))
 return Vector3(sin(a)*r,-.083-t*hem,cos(a)*r*.781+.19*t*t+tail*.164*t)

func robes():
 for s in [-1,1]:
  var hip=Node3D.new()
  hero.add_child(hip)
  hip.position=X*s*.086-U*.112
  legs.append(hip)
  tube(Vector3.ZERO,-U*.43,.078,.069,midnight)
  tube(-U*.419,-U*.845+Z*.089,.074,.04,black)
  ball(-U*.881+Z*.049,Vector3(.049,.062,.124),ink)
  section(hip,"Boot")
 var old=[]
 for j in 34:
  var row=[]
  for i in 73:
   var angle=(i-36)*PI/36.
   row.append(panel(angle,j/33.))
  if j:
   for i in 72:
    var dist=abs(i-35.5)
    var c=midnight if dist<16 else (deep if dist<28 else silk)
    if dist>33: c=silvery
    if abs(dist-29)<1: c=bronze
    if i%4==1: c=c.lightened(.017)
    quad(old[i],old[i+1],row[i+1],row[i],c)
    if j==33: tube(row[i],row[i+1],.004,.004,bronze)
  old=row
 for s in [-1,1]:
  for j in 17:
   var a=s*(j+.31)*.127
   var h=.046+.112*(.55+.41*cos(j*1.86))
   var p=panel(a,1.0)+Z*.006
   for k in range(1,10):
    var u=k/9.
    var q=panel(a+s*.031*sin(u*PI*2.),1-u*h)+Z*.006
    tube(p,q,.0032*(1.-u*.66),.003*(1-u),gilt if j%4==0 else bronze,4)
    if k==4 or k==6:
     tube(p,q+X*.022*s+U*.023,.004,.0001,bronze)
    p=q
  for j in 2:
   var prev=Vector3(.158*s,-.076,.077)
   for i in range(1,22):
    var t=i/21.
    var q=curve(Vector3(.158*s,-.076,.077),Vector3(.297*s,-.418,.19),Vector3(.202*s,-.662,.559),Vector3((.29+j*.12)*s,-.957,.829+j*.143),t)
    var width=X*(.04+j*.023)+Z*.026*sin(t*6.+s)
    quad(prev-width,q-width,q+width,prev+width,deep if j else night)
    tube(prev+width,q+width,.0028,.0028,edge,5)
    prev=q
 section(hero,"Train",Vector3.ZERO,1)

func move(g,time,dt):
 super.move(g,time,dt)
 hero.rotation.y+=.056
 var moving=clampf(run+.32*salute,0.,1.)
 shoulders[0].rotation.z+=.119-.11*moving
 shoulders[1].rotation.z+=.026+.21*moving
 elbows[0].rotation.x-=.11
 elbows[1].rotation.x-=.013
