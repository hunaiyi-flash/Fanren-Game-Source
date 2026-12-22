extends RefCounted
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const aqua=Color("65ffdd")
const white=Color("e5fff6")
const amber=Color("ffb452")
const ice=Color("78daff")
const blood=Color("fb2244")
var flow=preload("res://scripts/current.gd").new()
var x
var y
var z
var formation=0.
var swords
var clock=0.
var seen=0
var lock=Vector3.ZERO
var tips=[]
var cache=[]
func configure(scene):
 flow.setup(scene)
 formation=0.
 swords=scene.swords
 for i in 36:
  poses.append([Vector3.ZERO,U,.5])
  cache.append(Vector3.ZERO)
  tips.append(Vector3.ZERO)

func steer(n,pos,axis,scale):
 var up=axis.normalized()
 if up.is_zero_approx():up=U
 var right=up.cross(z)
 if right.length_squared()<.0001:right=up.cross(x)
 right=right.normalized()
 poses[n]=[pos,up,scale]
 var rot=Basis(right,up,right.cross(up))
 swords.set_instance_transform(n,Transform3D(rot.scaled(Vector3.ONE*scale),pos))

func ribbon(sc,a,b,w,tone,fade=1.):
 sc.line(a,b,w*4.7,Color(tone,.103*fade),.7)
 sc.line(a,b,w*1.95,Color(tone,.55*fade),.78)
 sc.line(a,b,w*.66,Color(white,.94*fade),.85)

func begin(sc,g,dt,side,aim):
 x=sc.camera.global_basis.x
 y=sc.camera.global_basis.y
 z=sc.camera.global_basis.z
 clock=sc.ticks
 lock=g.enemy
 var rushing=clampf((g.cooldown[4]-1.53)*1.68,0.,1.)
 if sc.study and sc.study.index==8: return
 if not sc.study or sc.study.fx:hands(sc,g)
 if sc.study and sc.swords.visible_instance_count==0:return
 var back=side.cross(U)
 var viewer=(sc.camera.position-g.p).normalized()
 var center=sc.hero.position+U*.026
 var gallery=sc.study!=null and sc.study.index==7
 var shine=not sc.study or sc.study.fx
 for i in 36:
  var row=floori(i/12.)
  var dir=-1. if row==1 else 1.
  var spin=dir*[.82,1.11,.97][row]
  var angle=TAU*(i%12)/12.+clock*spin+row*.236
  var radial=side*cos(angle)+back*sin(angle)
  var tangent=(back*cos(angle)-side*sin(angle))*dir
  var radius=[1.23,1.57,1.31][row]+.025*sin(angle*3.-clock+row)
  var height=(row-1)*.73+.088*sin(angle*2.+row*1.57)+.044*cos(angle+clock+row)
  var pos=center+radial*radius+U*height
  # Bend the near arcs around the silhouette instead of over the hair.
  var near=smoothstep(.36,.98,radial.dot(viewer))
  var lift=[-.43,-.67,.39][row]
  pos+=U*(near*lift)
  var axis=(tangent*.89+U*(.63-.12*row)+radial*.11).normalized()
  if rushing>0.:
   axis=axis.lerp(aim,rushing*.93).normalized()
   pos-=aim*rushing*.66
  var size=(.49+.032*row)*(1.-.34*near)
  if not gallery and sc.foe.visible:
   var point=(pos+axis*size*.32-sc.camera.position).normalized()
   var focus=(lock-sc.camera.position).normalized()
   size*=lerpf(.18,1.,smoothstep(.077,.186,point.distance_to(focus)))
  cache[i]=pos
  tips[i]=axis
  steer(i,pos,axis,size)
  if flights.has(i) or !shine or g.charge>0 or (sc.study and sc.study.index!=7): continue
  var base=pos-axis*size*.37
  var tail=base-tangent*(.451+.069*row)-U*.048-radial*.099
  flow.arc(base,tail,radial*.045,.047,amber if i%4==0 else aqua,.64*(1.-near*.68),5)
  sc.line(pos+axis*size*.92,pos+axis*size*.11,.021,Color(aqua,.34),.72)
  if i%3==1:
   sc.glow(pos+axis*size*.84,aqua,.37,.30)

 if g.charge>0:pack(sc,g)
 fly_slots(sc,dt)
 ready=true

# Keyed by MultiMesh slot. A slot belongs either to the ring or to a flight,
# never to both. The live slot keeps orbiting as a moving return destination.
var flights={}
var poses=[]
var cursor=0
var ready=false

func reset():
 flights.clear()
 cursor=0
 ready=false

func send(ev):
 var all_blades=ev[0]!="blade"
 var part=ev[4] if ev.size()>4 else 0
 var span=ev[5] if ev.size()>5 else .51
 var home=ev[6] if ev.size()>6 else .5
 var forward=(ev[2]-ev[1]).normalized()
 var right=forward.cross(U).normalized()
 if right.is_zero_approx():right=X
 var top=right.cross(forward)
 var distance=ev[1].distance_to(ev[2])
 var reach=clampf(1.+(distance-15.)*.066,1.,18.)
 for i in (36 if all_blades else 1):
  var id=i
  if !all_blades:
   # Successive strikes draw from different heights and sides.
   cursor=(cursor+13)%36
   for j in 36:
    id=(cursor+j)%36
    if !flights.has(id):break
  var source=poses[id] if ready else [ev[1],U,.5]
  var row=floori(id/12.)
  var a=TAU*(id%12)/12.+.183*row+clock*.48
  var radial=right*cos(a)+top*sin(a)
  var across=top*cos(a)-right*sin(a)
  var arc=radial*(2.7+row*.87)
  var plume=across*1.67
  if !all_blades:
   var side=1. if id%2 else -1.
   arc=right*side*(3.3+part*.64)+top*(2.1+.58*part)
   plume=-right*side*1.83+top*1.47
  elif part!=7:
   # The three rings spread into a canopy, then drop onto one point.
   var lift=clampf((distance+5.)/(reach*24.),.44,1.09)
   arc=right*cos(a)*(3.8+row*1.2)+top*(2.16+row*.67+sin(a)*2.24)*lift
   plume=right*cos(a)*(5.1+row)+top*(6.12+row*1.81+sin(a)*2.7)*lift-forward*(1.43+sin(a)*2.86)
  flights[id]={"age":0.,"span":span,"home":home,"part":part,"group":all_blades,
   "origin":source[0],"tip":source[1],"length":source[2],"arc":arc*reach,
   "plume":plume*reach,"return_arc":(radial*(3.47+.92*row)-across*2.8)*reach,
   "end":ev[2],"offset":radial*(.14+.21*row) if all_blades else Vector3.ZERO,
   "landed":false,"fresh":true,"history":PackedVector3Array([source[0]])}

func hit(ev):
 for id in flights:
  var f=flights[id]
  if f.part==ev[4] and !f.landed:
   f.end=ev[2]
   f.landed=true
   f.age=f.span
   f.fresh=true
   if !f.group:return

func fly_slots(sc,dt):
 for id in flights.keys():
  var f=flights[id]
  if !f.fresh:f.age+=dt
  f.fresh=false
  var returning=f.age>f.span
  var u=clampf((f.age-f.span)/f.home if returning else f.age/f.span,0.,1.)
  if returning and u>=1.:
   flights.erase(id)
   continue
  if !f.landed:
   f.end=lock
   if returning:f.landed=true
  var dest=f.end+f.offset
  var dock=poses[id]
  var a=f.origin
  var b=dest
  var h=a.lerp(b,.31)+f.arc
  var k=a.lerp(b,.81)+f.plume
  var v=u
  if returning:
   a=dest
   b=dock[0]
   h=a.lerp(b,.15)+f.return_arc*1.76
   k=a.lerp(b,.79)+f.return_arc*.83
   v=1.-pow(1.-u,1.45)
  elif f.group:
   v=pow(u,1.+.061*(id%6))
  var pt=a.bezier_interpolate(h,k,b,v)
  var dir=(a.bezier_interpolate(h,k,b,v+.002)-a.bezier_interpolate(h,k,b,v-.002)).normalized()
  var depth=sc.camera.position.distance_to(pt)
  var far_scale=clampf(depth*.049,1.,14.)
  var size=(.94 if f.group else 1.39)*far_scale
  var join=smoothstep(.64,1.,u) if returning else 1.-smoothstep(0.,.23,u)
  var slot_dir=dock[1] if returning else f.tip
  dir=dir.lerp(slot_dir,join).normalized()
  size=lerpf(size,dock[2] if returning else f.length,join)
  steer(id,pt,dir,size)
  var history=f.history
  if history[0].distance_squared_to(pt)>.00001:
   history.insert(0,pt)
   if history.size()>10:history.resize(10)
  f.history=history
  var hue=amber if (f.group and id%5==1) or f.part==3 else aqua
  var fade=1.-join
  var width=(.174 if f.group else .35)*far_scale
  if returning:width*=.72
  flow.trail(history,width,hue,fade*(.68 if f.group else .94))
  sc.line(pt+dir*size*.85,pt-dir*size*.37,.033*size,Color(white,fade*.87),.87)
  if !f.group or id%6==0:sc.glow(pt,hue,size*(.94 if f.group else 1.45),.56*fade)

func sky_lift():
 if flights.size()!=36 or !flights.has(0):return 0.
 var f=flights[0]
 if f.part!=4 or f.age>=f.span:return 0.
 return sin(PI*f.age/f.span)

func impact(sc,f):
 var mode=f[7]
 var p=f[2]
 var t=f[3]/f[4]
 var v=1.-t
 if mode==6: return # Petal impact is drawn once by ice_lotus.
 var strength=1. if f[6]>=36 else .48
 var color=ice if mode==6 else (amber if mode in [0,2,5] else aqua)
 var cut=Vector3.ZERO
 var rad=1.-v*v*v
 if strength>.5:sc.corona(p+z*.54,color,8.8,.85*v,rad)
 sc.glow(p+z*.45,color,(2.62+strength*3.49)*v,.86*v)
 sc.glow(p+z*.71,Color.WHITE,2.46*strength*v,.95*v)
 if mode in [2,3,7]:
  var sweep=x*cos(f[5])+y*sin(f[5])
  for i in 3:
   var center=p+z*.31
   var lead=clock*1.57+i*2.094
   var curve=PackedVector3Array()
   for j in 14:
    var dir=x*cos(lead-j*.147)+y*sin(lead-j*.147)
    curve.append(center+(dir+sweep*.18*(j/13.-.5))*rad*(2.22+i*.25))
   flow.trail(curve,.193,color,v*.83)
 var angle=[.34,2.75,1.16,2.18,1.47,1.21,2.3,.29][mode]
 cut=x*cos(angle)+y*sin(angle)
 if mode<=3:
  var size=(2.55+1.12*strength)*minf(.53+rad,1.)
  for s in [-1,1]:
   sc.line(p+z*.58,p+cut*size*s+z*.45,.22*v,Color(color,.41*v))
   sc.line(p+z*.59,p+cut*size*s+z*.45,.068*v,Color(white,v))
 if strength>.5:
  sc.circle(p,x,y,rad*2.74,.042*v,Color(color,v),angle+2*t,4.67,39)
  sc.circle(p,x,z,(.33+rad)*2.32,.029*v,Color(amber,v),angle-3*t,4.46,30)
 for j in (37 if strength>.5 else 15):
  var d=Vector3(cos(j*2.4+f[5]),sin(j*2.4+f[5]),sin(j*36.18)).normalized()
  var r=(.84+fmod(j*1.415,3.66))*strength
  var head=p+d*(rad*r)+z*.29-U*(t*t*1.3)
  var col=color if j%3 else white
  sc.line(head,head-d*r*v*.23,.019+.014*(j%2),Color(col,v))

func pack(sc,g):
 var fill=clampf(g.charge/.82,0.,1.)
 var alpha=smoothstep(0.,.27,fill)
 var origin=g.p+U*.326+g.forward()*1.86
 var source=sc.tailor.finger
 var forward=(lock-origin).normalized()
 var left=forward.cross(U).normalized()
 var top=left.cross(forward).normalized()
 var size=1.36+.39*fill-.32*smoothstep(.71,1.,fill)
 var pulse=smoothstep(.67,1.,fill)
 var active=clampf(alpha-pulse*.24,0.,1.)
 for i in 36:
  var j=i%12
  var r=floori(i/12.)
  var angle=TAU*j/12.+.241*r+clock*.73+.51*fill*fill
  var radial=left*cos(angle)+top*sin(angle)
  var ortho=left*sin(angle)-top*cos(angle)
  var p=origin+radial*(size+.42*r)-forward*r*.28
  var target=lock+radial*(.14+.181*r)
  var hue=Color("35fbc9") if r>0 else Color("ffc256")
  var c=smoothstep(0.,.48,fill)
  var h=cache[i].lerp(p,c)
  var d=tips[i].lerp((target-p).normalized(),c)
  steer(i,h,d,.65+.46*c)
  if flights.has(i):continue
  flow.arc(h+d*.29,h-d*(.55+.71*fill),ortho*.068,.116,hue,alpha*.73,4)
  if j%5==0: sc.glow(h,hue,1.21,.51*alpha)
  if i%3==0 and pulse>.015:
   # Light converges on the hand before release, then runs down the blade.
   var current=source
   flow.arc(current,p,ortho*(1.-pulse)*.52,.042,Color("ffd684") if i%2==0 else aqua,pulse*.66,7)
 # Break the hard concentric rings into travelling currents.
 for i in 9:
  var points=PackedVector3Array()
  var r=i%3
  for j in 13:
   var t=j/12.
   var ang=TAU*.333333*floori(i/3.)+clock*(.83+.14*r)+.55*r-t*2.12
   var arc=left*cos(ang)+top*sin(ang)
   points.append(origin+arc*(size+.403*r+.117*sin(ang*3.7+clock))-.28*r*forward)
  flow.trail(points,.108,amber if r==0 else aqua,active*.44)


func fork(sc,a,b,seed,w,fade,branch=true):
 var prev=a
 var len_v=(b-a).length()
 var jitter=seed*17.3+floor(clock*25.)*1.47
 var n=17 if branch else 6
 for j in range(1,n+1):
  var t=j/float(n)
  var v=jitter+j*1.2
  var h=sin(t*PI)*len_v
  var p=a.lerp(b,t)+(x*(.049*sin(v*1.1)+.021*cos(v*7.1))+y*.041*sin(v*3.778)+z*.036*cos(v*.56))*h
  var size=w*(1.-t*.58)
  sc.line(prev,p,size*3.87,Color(amber,fade*.18),.85)
  sc.line(prev,p,size,Color("ffe69e",fade),.91)
  if branch:
   sc.line(prev,p,size*.44,Color("fffcf2",fade),.88)
   if j==4 or j==9 or j==14:
    var end=p+((b-a).normalized()*.21+x*cos(v)*.26+y*sin(v)*.28)*len_v
    fork(sc,p,end,seed+j,w*.42,fade*.86,false)
  prev=p

func thunder(sc,f):
 var t=f[3]/f[4]
 var a=sc.tailor.finger if sc.tailor.action=="Thunder" else sc.tailor.joint("D12R")
 var b=f[2] if !sc.foe.visible else lock
 var v=clampf(1.-t*t,0.,1.)
 sc.glow(a,amber,2.12,.57*v)
 if f[3]<.103:
  var dest=a.lerp(b,f[3]/.103)
  fork(sc,a,dest,3,.026,1.)
  sc.glow(dest,amber,2.,1.)
  return
 var flash=sin(77.*f[3])*.24+.76
 sc.corona(b+z*.19,amber,11.,1.02*v,t)
 sc.glow(b,amber,8.,.45*v)
 flow.arc(b,a,(x*.094+y*.061)*sin(clock*31.),.32,amber,v*.87,13)
 sc.glow(b+z*.21,Color("ffffd8"),3.67,.82*v)
 fork(sc,a,b,12,.029,v*flash)
 for i in 10:
  var angle=i*2.4+sin(i*4.5)*.18
  var radial=x*cos(angle)+y*sin(angle)
  var end=b+radial*(4.42+1.71*(i%3))*minf(1.,(t-.19)*6.)+z*(i%4-1)
  if i==1 or i==7: end+=U*3.45
  fork(sc,b,end,i,.05 if i%2 else .031,v*flash)
  if i%2==0:sc.glow(b.lerp(end,.41),amber,3.32,v*.31)
 thunder_cage(sc,b,t,v)
 for i in 22:
  var d=x*cos(i*2.4)+y*sin(i*2.4)
  var p=b+d*(.43+t*(i%7+.6))-U*t*t
  sc.line(p,p-d*.44,.029,Color(white,v))

# Attach a short luminous wake to the fingertip, using pose history rather
# than a canned arc. Actual hit travel and skill costs stay in battle.gd.
func release_wave(sc,a,p,c):
 # Wide pressure waves detach from the palm on the power stroke.
 var key=a.action
 if key not in a.BEATS:return
 var u=(a.age-a.BEATS[key][0]+.036)/.34
 if u<.0 or u>1.:return
 var amp=a.BEATS[key][1]
 var alpha=(1.-u)*(1.-u)*amp
 var center=p+(lock-p).normalized()*u*1.34
 var radius=(.163+u*(1.41-u*.27))*amp
 var v=(lock-p).normalized()
 var right=v.cross(U).normalized()
 var up=right.cross(v)
 for i in 4:
  var curve=PackedVector3Array()
  for j in 12:
   var q=j/11.
   var angle=PI*.5*i+q*2.04+u*3.2
   curve.append(center+(right*cos(angle)+up*sin(angle))*radius*(1.+.082*sin(q*PI*2.))+v*(.038*sin(q*PI)))
  flow.trail(curve,.098*amp,c,alpha*.82)
 if amp>.65:
  sc.corona(center,c,radius*3.7,alpha*.68,u)
  for j in 18:
   var angle=TAU*j*.382
   var d=right*cos(angle)+up*sin(angle)+v*(.37+.35*cos(21.*j))
   var at=center+d*radius*(.98+(j%5)*.153)
   sc.line(at,at-d*.117,.008,Color(amber if j%3 else Color.WHITE,alpha))

func hand_lightning(sc,origin,intensity):
 for i in 7:
  var angle=i*2.399+.47*clock
  var axis=x*cos(angle)+y*sin(angle)
  var root=origin+z*.006
  var length=.27+.29*absf(sin(i*11.53+clock*3.68))
  var path=PackedVector3Array([root])
  var seed=floor(clock*21.)
  for j in range(1,11):
   var q=j/10.
   var offset=(x*cos(j*33.4+seed)+y*sin(j*18.4+seed*1.9))*.044
   var point=root+axis*length*q+offset*sin(q*PI)+z*q*(.07*cos(i*33.))
   path.append(point)
   sc.line(path[j-1],point,.0052*(1.-q*.74),Color(white,intensity*.87),.84)
  flow.trail(path,.029,aqua if i%2 else amber,intensity*.57)

func hands(sc,g):
 var a=sc.tailor
 var power=a.energy
 var p=a.finger
 var c=a.tint
 release_wave(sc,a,p,c)
 if power<.002: return
 var prev=p
 var fade=power
 var offset=z*.013
 for j in range(a.previous.size()-2,-1,-1):
  var q=a.previous[j][0]
  fade=power*clampf(1.-(a.time-a.previous[j][1])/.161,0.,1.)
  if prev.distance_squared_to(q)>.000009:
   ribbon(sc,prev+offset,q+offset,.011*fade,c,fade)
   sc.line(prev+offset+y*.013,q+offset+y*.013,.003,Color(amber,fade*.78))
  prev=q
 sc.glow(p+offset,c,.41,.66*power)
 sc.glow(p+offset,white,.106,.77*power)
 var kind=a.action
 var focus=kind=="Gather"
 var storm=kind=="Thunder"
 if storm or focus or kind=="Release":
  var amps=power*(.52+.48*a.push) if !focus else smoothstep(.34,.828,a.age)
  if amps>.06: hand_lightning(sc,p,amps)
 var axis=(p-a.wrist).normalized()
 var r=axis.cross(z).normalized()
 if r.length_squared()<.02:r=x
 var s=r.cross(axis)
 sc.corona(p+offset,c,.99 if focus or storm else .59,power*(.68 if focus else .44),minf(a.age*2.,1.))
 for i in (4 if focus or storm else 2):
  var start=a.wrist
  for j in range(1,13):
   var q=j/12.
   var angle=clock*(8. if i%2 else -9.)+q*4.8+i*2.4
   var rad=sin(PI*q)*(.067+i*.008)
   var point=a.wrist.lerp(p,q)+(r*cos(angle)+s*sin(angle))*rad
   if storm: point+=r*sin(j*11.+floor(clock*18)+i)*.019
   sc.line(start,point,.0035,Color(c if i%2 else white,power*.73),.91)
   start=point
 if focus or storm or kind=="Frost" or kind=="Rain":
  var spread=.39 if storm else .258
  for i in 21:
   var angle=i*2.399+clock*.96
   var radial=x*cos(angle)+y*sin(angle)+z*.36*cos(i*7.)
   var dist=fposmod(i*.539-clock*1.24,1.)
   var point=p+radial*dist*spread
   sc.line(point,point-radial*.028,.0037,Color(white if i%3 else c,sin(dist*PI)*power))
 if focus:
  sc.glow(a.other+offset,c,.21,power*.54)
  var fill=clampf(g.charge/.82,0.,1.)
  var core=p+axis*.086
  for i in 3:
   var lead=TAU*i/3.-clock*3.
   sc.circle(core,x,y,.093+.063*fill,.0025,Color(amber,.71*power),lead,1.4,11)
   sc.circle(core,x,y,.084+.061*fill,.0016,Color(white,.87*power),lead+.05,1.3,11)
   var path=core
   for j in range(1,14):
    var t=j/13.
    var angle=lead+t*4.
    var pt=core+(x*cos(angle)+y*sin(angle))*t*t*.51+g.forward()*t*.73
    sc.line(path,pt,.006,Color(c,power*(1.-t)),.83)
    path=pt
 if kind=="Rain" and !sc.study and a.age<.39:
  var direction=lock+U*4.02
  var head=p.lerp(direction,smoothstep(0.,.187,a.age))
  ribbon(sc,p,head,.018,aqua,power*(1.-smoothstep(.18,.39,a.age)))

# Three inclined currents close over the target. A bright vein races along
# each arc, crossing the irregular forks generated by thunder().
func thunder_cage(sc,b,t,fade):
 var size=smoothstep(.208,.44,t)*(1.-smoothstep(.72,1.,t))*2.26
 if size<.1: return
 var phase=clock*4.6
 for i in 3:
  var u=x*cos(i*2.094+phase)+y*sin(i*2.094+phase)
  var v=z*.84+u.cross(z)*.54
  var last=b+u*size
  var curve=PackedVector3Array([last])
  for j in range(1,36):
   var theta=j*TAU/35.
   var dir=u*cos(theta)+v*sin(theta)
   var now=b+size*dir*(1.+.052*sin(theta*7.+clock*43.))
   var strength=.68+.29*sin(theta*3.-phase*7.)
   curve.append(now)
   sc.line(last,now,.19*strength,Color(amber,.27*fade),.98)
   sc.line(last,now,.043*strength,Color(amber,fade),.97)
   sc.line(last,now,.018*strength,Color("fffbd2",fade),.97)
   if j%9==3:
    sc.glow(now,amber,1.35,.46*fade)
   last=now
  flow.trail(curve,.282,Color("ff992f"),fade*.83)

func pressure(sc,g):
 var target=g.enemy
 var fraction=1.-g.warning/g.windup
 for j in 5:
  var a=j*TAU/5.+clock*2.9
  var pos=target+(x*cos(a)+y*sin(a))*1.37
  var p=pos
  for i in range(1,10):
   var u=i/9.
   var angle=a-u*2.88
   var q=target+(x*cos(angle)+y*sin(angle))*(1.37+u*1.14)+z*.59*u
   sc.line(p,q,.051*(1-u*.78),Color(blood,.63*(1-u*.55)),.71)
   p=q
 if fraction>.23:
  sc.corona(target,blood,5.1,fraction*.62,fraction)
 var dest=g.mark
 var head=target.lerp(dest,pow(fraction,3.6)*.87)
 if g.attack%3==1:
  sc.glow(head,blood,3.6,.74)
  sc.line(target,head,.079,Color(blood,.68))
 elif g.attack%3==2:
  for j in 8:
   sc.glow(head+(x*cos(j*2.4)+y*sin(j*2.4))*1.07,blood,2.76,.67)
 else:
  var v=(x+y*.54)*1.99
  flow.arc(head+v,head-v,x*.147,.39,blood,1.)
  sc.line(head-v,head+v,.026,white,.98)
  sc.line(target-v,dest-v,.019,Color(blood,.7),.5)
  sc.line(target+v,dest+v,.019,Color(blood,.7),.5)
