extends RefCounted
# World-space lock. Pairs of mortised bricks alternate across the three axes.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const gold=Color("ffc853")
const pale=Color("ffefae")
const plum=Color("ea3699")
var planes=[]
var used=0
var age=0.
var formation=Basis.IDENTITY
var close_time=-1.
var shatter=-1.
var orbit_age=0.
var start=Vector3.ZERO
var slots=[]
var pending_break=false
var contact=0.
var compression=0.
var hit_axis=-1
var contact_points=PackedVector3Array()

func create(sc,court):
 for j in 11:
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://art/aura.gdshader")
  mat.set_shader_parameter("smoke",sc.sky.get_shader_parameter("clouds"))
  mat.render_priority=2
  var obj=sc.obj(QuadMesh.new(),mat,Vector3.ZERO,court)
  obj.hide()
  planes.append(obj)
 # Four beams in each direction and six engraved keystones.
 for k in 3:
  var b=[Basis.IDENTITY,Basis(U,PI*.5)*Basis(Z,PI*.5),Basis(X,-PI*.5)*Basis(Z,-PI*.5)][k]
  for sx in [-1,1]:
   for sy in [-1,1]:
    var offset=b*Vector3(1.27*sx,1.31*sy,.24*sx*sy)
    var axis=b*Basis(Z,PI*.5 if sx*sy<0 else 0.)
    slots.append([offset,axis,Vector3(1.,1.07,1.24)])
 for sign_x in [-1,1]:
  slots.append([X*sign_x*1.39,Basis(Z,PI*.5),Vector3(1.44,.95,.94)])
  slots.append([U*sign_x*1.39,Basis.IDENTITY,Vector3(1.52,.95,.98)])
  slots.append([Z*sign_x*1.38+U*1.248*sign_x,Basis(X,PI*.5)*Basis(U,PI*.5),Vector3(.73,.85,1.04)])

func reset():
 compression=0.
 hit_axis=-1
 contact_points.clear()
 shatter=-1.
 close_time=-1.
 orbit_age=0.
 contact=0.
 pending_break=false
 for sprite in planes:sprite.hide()

func begin(t):
 used=0
 age=t
 for sprite in planes:sprite.hide()

func aura(at,basis,r,tint,power,style,offset=0.,aspect=1.):
 if power<.008 or r<.005 or used>=planes.size():return
 var item=planes[used]
 used+=1
 item.visible=true
 item.transform=Transform3D(basis*Basis.from_scale(Vector3(2.*r,2.*r*aspect,1.)),at)
 var mat=item.material_override
 mat.set_shader_parameter("phase",age*1.37+offset)
 mat.set_shader_parameter("hue",Vector3(tint.r,tint.g,tint.b))
 mat.set_shader_parameter("energy",power)
 mat.set_shader_parameter("kind",float(style))

func thrown(origin,enemy):
 start=origin+U*.33
 var d=enemy-origin
 d.y=0.
 formation=Basis.looking_at(d.normalized() if d.length()>.01 else -Z,U)
 close_time=0.
 shatter=-1.
 pending_break=false
 orbit_age=0.

func cue(ev):
 if ev[0]=="reject":
  shatter=0.
  contact=.38
  pending_break=false
 if ev[0]=="prison":thrown(ev[1],ev[2])
 if ev[0]=="fist" and ev[3]>200:pending_break=true
 if ev[0]=="impact":
  if ev[4] in [13,14,11]:
   hit_axis=[13,14,11].find(ev[4])
   compression=.157
  if ev[4]==11:
   close_time=-1.
   contact=.48
   orbit_age=.001
  if ev[4]==10 and pending_break:
   shatter=0.
   pending_break=false
   contact=.32

func update(sc,g,delta):
 compression=maxf(0.,compression-delta)
 if compression>.109:sc.shake=maxf(sc.shake,.152+.044*hit_axis)
 if close_time>=0.:
  # Combat owns the contact clock, including hit-stop at low frame rates.
  for item in g.pending:
   if item[3]==11:close_time=g.LOCK_SPAN-item[0]
 if shatter>=0.:
  shatter+=delta
  if shatter>.58:shatter=-1.
 if orbit_age>0.:orbit_age+=delta
 contact=maxf(0.,contact-delta)
 if contact>.35:sc.shake=maxf(sc.shake,.108)
 if not g.li or not g.locked or g.phase!=g.DUEL:return
 var zoom=smoothstep(.78,1.292,close_time) if close_time>=0. else 0.
 if g.bound>0. or pending_break or shatter>=0.:
  zoom=maxf(zoom,1.-.69*smoothstep(.18,1.23,orbit_age))
  if shatter>=0.:zoom*=1.-smoothstep(.0,.46,shatter)
 zoom*=1.-smoothstep(4.,11.,g.speed.length())
 if zoom<.01:return
 var cam=sc.camera
 var d=cam.position.distance_to(g.enemy)
 var w=zoom*smoothstep(7.,15.,d)
 var dest=Basis.looking_at((g.enemy-cam.position).normalized(),U)
 cam.basis=cam.basis.slerp(dest,w*.72)
 cam.fov=lerpf(cam.fov,clampf(535./maxf(8.,d),23.,43.),w)
 if compression>0.:
  var force=pow(compression/.157,2.)*(.58+hit_axis*.26)
  cam.fov-=force*2.47
  cam.position+=cam.basis*Vector3([.109,0.,-.07][hit_axis],[-.032,.098,.01][hit_axis],-.21)*force

func place(court,p,b,size):
 if court.count>=court.blocks.instance_count:return
 court.blocks.set_instance_transform(court.count,Transform3D(b*Basis.from_scale(size),p))
 court.count+=1

func lock(sc,court,g):
 var flying=close_time>=0.
 var breaking=shatter>=0.
 if !flying and !breaking and !pending_break and g.bound<=0.:return
 var u=clampf(close_time/g.LOCK_SPAN,0.,1.) if flying else 1.
 var release=smoothstep(.0,.56,shatter) if breaking else .0
 var strength=1.-release
 var center=g.enemy
 var camera=sc.camera.global_basis
 var z=camera.z
 var turn=smoothstep(.05,.86,u)
 var settle=sin(orbit_age*17.)*exp(-orbit_age*5.)
 var rot=formation*Basis(U,-.46+turn*.63+.093*sin(orbit_age*1.79)+.04*settle)*Basis(X,-.052+.076*settle)
 var stretch=1.+.12*settle+.032*cos(age*3.)
 var deploy=smoothstep(.13,.59,u)
 var shock=smoothstep(.73,.994,u)
 var hue=Color("ffd462")
 contact_points.resize(slots.size())
 for i in slots.size():
  var slot=slots[i]
  var ray=(rot*slot[0]).normalized()
  var a=TAU*i/slots.size()
  var delta=float((i*7)%6)
  var go=smoothstep(.14+delta*.023,.54+.018*delta,u)
  if go<.001:continue
  # Three pairs of opposite faces strike, rebound against Yun's ward,
  # then settle into their original interlocking positions for the dragon.
  var pack=int(i/4) if i<12 else (i-12)%3
  var beat=g.CLAMPS[pack]
  var clock=close_time if flying else g.LOCK_SPAN+orbit_age
  var crush=pow(smoothstep(beat-.151,beat,clock),1.46)
  var spring=clampf((clock-beat)/.223,0.,1.)
  var contact_scale=1.-.394*crush*(1.-smoothstep(.0,.67,spring))+.24*sin(spring*PI)
  var strike=clampf(compression/.157,0.,1.) if pack==hit_axis else 0.
  if strike>.7:contact_scale=minf(contact_scale,.618)
  var f=1.-crush
  var plane=formation*Vector3(cos(a+.44),sin(a+.44),0.)
  var dock=rot*slot[0]*stretch
  if dock.dot(z)>0.16:
   var y_margin=absf(dock.y)
   if y_margin>1.05:dock.y+=.375 if dock.y>0. else -.15
   if absf(dock.dot(camera.x))>.88:dock+=camera.x*.13*signf(dock.dot(camera.x))
  var scatter=ray*(2.87+.34*sin(i*4.3))+.58*plane
  var src=start+plane*(.42+.22*(i%3))
  var dst=center+dock*contact_scale+scatter*f
  var p=src.lerp(dst,go)+plane*1.57*sin(go*PI)
  var tumble=f*(1.27+sin(i*.65)*1.17)+release*3.1
  var axis=rot*slot[1]*Basis(X,tumble*sin(i*7.3))*Basis(U,tumble*cos(i*2.7))
  if flying:
   var vis=1.-smoothstep(.48,.636,u)
   # Reveal faces as the tiles fan out, then tumble onto the three mortises.
   var front=camera*Basis(Z,.066*sin(i*7.))*Basis(X,PI*.5)
   axis=axis.slerp(front,vis)
   var band=int(i/6)
   var lane=i%6-2.5
   var fan_pos=Vector3(lane*1.31+signf(lane)*1.17,(1-band)*1.95+.088*cos(i),.12*lane*lane)
   var display=center+camera*fan_pos
   p=p.lerp(display,smoothstep(.19,.41,u)*vis)
  if (rot*slot[0]).dot(z)>.28 and !breaking:
   # Present one engraved face on the near edge, preserving the long axis.
   var view=axis.inverse()*z
   var turn_face=atan2(-view.x,view.y)
   var nt=roundf(turn_face/(PI*.5))*PI*.5
   axis=axis*Basis(Z,nt*smoothstep(.767,1.,u))
  if breaking:p+=ray*release*4.41+U*(.54*sin(release*PI)-release*release*1.69)
  var scale=slot[2]*(.35+.65*smoothstep(.0,.28,go))*strength
  place(court,p,axis,scale)
  contact_points[i]=p
  if strike>0. and !breaking:
   var at=p-ray*.45
   sc.glow(at,pale,1.67,strike*.63)
   var hot=Color("ffcf62")
   var root=at+ray*.2
   for j in 6:
    var shard=ray.rotated(z,(j-2.5)*.145)
    var path=root+shard*(.5+(1.-strike)*(1.31+.5*sin(j+i)))
    sc.line(path,path+shard*(.21+.17*strike),.022,Color(hot,strike))
   if i>=12:
    var basis=rot*slot[1]
    sc.circle(root,basis.x,basis.z,.23+1.39*(1.-strike),.035,Color(pale,strike*.86))
   var cross_axis=ray.cross(z).normalized()
   for j in 6:
    var v=cross_axis.rotated(ray,j*1.047)+ray*(.24+.19*sin(i+j))
    var end=at+v*(.22+(1.-strike)*1.86)
    sc.line(end,end-v*(.14+.32*strike),.027,Color(gold if j%2 else pale,strike))
  if go<.978:
   court.trail.arc(p,src.lerp(p,.62),plane*.21,.16,hue,minf(.74,go*3.))
  elif crush>.015 and crush<.995:
   court.trail.arc(p,p+scatter*.83,U*.053,.24,pale,.91)
   sc.line(p,p+ray*1.91,.039,Color(pale,.83))
  elif breaking:court.trail.arc(p,center+dock,U*.44,.18,gold,strength)
  elif !flying and i%3==0:
   var other=center+rot*slots[(i+5)%slots.size()][0]
   sc.bolt(p,other,Color(pale,.85),.014,i+1)
  if i%4==0:sc.glow(p,hue,2.4,.23*strength)
 if deploy>.001:
  aura(center-z*1.82,camera,4.31+1.25*flying_strength(u),gold,(.51+.63*shock)*deploy*strength,0)
  aura(center+z*.18,camera,1.66,plum,.32*deploy*strength,1,.5)
  sc.glow(center+z*.71,plum,2.27,.096*deploy*strength)
  for j in 24:
   var a=j*2.4+age*1.6
   var v=Vector3(cos(a),sin(a),.46*sin(17.*a))
   var q=center+camera*v*(.61+fmod(age*2.3+j*.75,1.19))+z*.71
   court.petal(q,.47*strength*deploy,a*.45)
  if shock>.1:
   for j in 44:
    var a=j*2.4
    var d=camera*Vector3(cos(a),sin(a),sin(j*2.516))
    var h=fposmod(age*1.27+j*.24,1.)
    var q=center+d*(1.41+h*2.09)+U*h*.85
    sc.line(q,q-d*(.055+.23*h),.012,Color(pale,sin(PI*h)*.89*strength))
 if contact>0.:
  var v=contact/.48
  aura(center+z*.73,camera,3.+(1.-v)*4.,pale,v*.88,3)
  sc.glow(center+z*.81,pale,7.4,v*.36)
  for j in 7:
   var a=j*TAU/7.+age*.39
   var ray=camera*Vector3(cos(a),sin(a),0.)
   sc.bolt(center+ray*1.31,center+ray*(2.9+.88*(j%3)),Color(pale,v),.023,j)
func flying_strength(u):
 return 1.-smoothstep(.69,.97,u)

func hands(sc,court):
 var actor=court.li
 if actor.action not in ["Raise","Seal","Fist","Crush","SweepLeft"] or actor.energy<.01:return
 var basis=sc.camera.global_basis
 var center=(actor.finger+actor.other)*.5
 var time=actor.age
 var paired=actor.action in ["Raise","Seal"]
 var k=actor.energy*smoothstep(.0,.15,time)
 var r=.079 if paired else .085
 for j in (2 if paired else 1):
  var q=actor.finger if j==0 else actor.other
  if actor.action=="Fist":q=actor.joint("D10R")
  aura(q-basis.z*.039,basis,r*1.88,gold,k*.49,2,float(j))
  sc.glow(q,pale,r*1.72,k*.43)
  for i in 14:
   var a=i*2.4+age*3.2
   var f=fposmod(age*1.61+i*.354,1.)
   var ray=basis*Vector3(cos(a),sin(a),.69*sin(i*3.44))
   var at=q+ray*r*(.48+1.1*f)+U*.09*f
   sc.line(at,at-ray*.027,.003,Color(pale,sin(f*PI)*k))
 if paired:
  var close=1.-smoothstep(.22,.495,actor.finger.distance_to(actor.other))
  if close>.012:
   aura(center-basis.z*.047,basis,.179,gold,k*close*.57,2,1.2)
   sc.glow(center,pale,.153,k*close*.56)
   sc.bolt(actor.finger,actor.other,Color(gold,close),.004,1)
   for j in 3:
    var ray=(basis.x*cos(age*6.+j*2.1)+basis.y*sin(age*6.+j*2.1))*.106
    court.trail.arc(actor.finger,actor.other,ray,.018,pale,k*.53*close)

func lotus(sc,court,center,scale,gain):
 var basis=sc.camera.global_basis
 var z=basis.z
 aura(center-z*.18,basis,scale*1.18,plum,gain,1)
 for j in 9:
  var arc=PackedVector3Array()
  var a=j*TAU/9.+age*.47
  for i in 19:
   var u=i/18.
   var v=a+.31*sin(u*TAU)+.17*(u-.5)
   var ray=basis*Vector3(cos(v),sin(v),0.)
   var q=center+ray*scale*(.24+.73*sin(u*PI)**.79)-z*scale*.22*cos(u*TAU)
   arc.append(q)
   if i in [6,9,12]:court.petal(q,gain*.69,age*4.+i+j)
  court.trail.trail(arc,scale*.043,Color("fd60b3"),gain*.64)
func grip(sc,court,pos,gain):
 var basis=sc.camera.global_basis
 var r=.093+gain*.391
 var violet=Color("b141ef")
 aura(pos,basis,r*1.28,violet,.64,2)
 sc.glow(pos,plum,r*1.57,.46)
 for i in 4:
  var arc=PackedVector3Array()
  for j in 14:
   var u=float(j)/13.
   var a=age*6.+PI*.5*i-u*3.6
   var v=basis*Vector3(cos(a),sin(a),.34*cos(i*2.7))
   var p=pos+v*(r*(.12+u*1.2))
   arc.append(p)
   if j%4==0:court.petal(p,.47,a)
  court.trail.trail(arc,.091,violet,.74)
func looking_glass(sc,court,center,u):
 var cam=sc.camera.global_basis
 var gain=1.-smoothstep(.42,1.,u)
 var r=1.+1.08*sqrt(u)
 var violet=Color("9556ff")
 var side=cam.x
 var up=cam.y
 var at=center-cam.z*.84
 # The two halves open in opposite directions. The next mirror appears behind Yun.
 for h in [-1.,1.]:
  var rot=cam*Basis(U,-h*(.31+u*.68))*Basis(Z,h*.13)
  var offset=side*h*(.79+1.67*sqrt(u))
  aura(at+offset,rot,r*.87,violet,gain*.96,4,h*2.,1.34)
  sc.glow(at+offset,violet,r*2.4,gain*.35)
 for j in 36:
  var a=j*2.4+u*.24
  var ray=side*cos(a)+up*sin(a)
  var p=at+ray*(.53+sqrt(u)*(1.4+.39*(j%6)))+cam.z*sin(j*7.)*u
  var tilt=cam.x*cos(a+j+u*4.)+cam.y*sin(a+j+u*4.)
  var edge=tilt*(.083+.086*(j%4))
  sc.line(p,p-edge,.071,Color(violet,gain*.88))
  sc.line(p,p+edge*.54,.071,Color("edceff",gain*.74))
  sc.line(p,p-ray*.66,.014,Color(violet,gain))
  if j%4==0:court.petal(p,gain,a)

func ripples(sc,court,center,u,style):
 if style==3:
  looking_glass(sc,court,center,u)
  return
 if style==0:
  var cam=sc.camera.global_basis
  var fade=1.-smoothstep(.12,.86,u)
  for j in 3:
   var spin=cam*Basis(Z,-.55+.48*j)
   var origin=center-cam.z*.46+cam.y*(j-1)*.46
   var blade=PackedVector3Array()
   for i in 25:
    var a=(i-12.)/12.
    var q=origin+spin.x*(a*(2.43+2.66*u))+spin.y*(.64*a*a-.43+u*.82)
    blade.append(q)
    if i%2==0:court.petal(q,fade,age+i)
   court.trail.trail(blade,.23,plum,fade)
   aura(origin,spin,4.01,plum,fade*.81,2,j,.082)
  return
 if style==1:
  var cage=Basis(X,-PI*.5)
  var fade=1.-smoothstep(.55,1.,u)
  for j in 3:
   var q=center+U*(.61*j-.97+.39*u)
   aura(q,cage,2.92-1.72*sqrt(u),Color("d04bae"),fade*.84,1,j*.52)
  return
 var g=1.-smoothstep(.39,1.,u)
 var r=.62+5.74*(1.-(1.-u)**3.)
 var basis=sc.camera.global_basis
 var plane=Basis(X,-PI*.5)
 var pink=Color("ff52a5")
 var low=center-U*.39
 aura(low,plane,r*1.3,pink,g*.91,3,0.)
 aura(low,basis,r*1.55,pink,g*.7,1,1.18,.176)
 for j in 4:
  var arc=PackedVector3Array()
  for i in 27:
   var t=i/26.
   var a=(j*.5+t*.676)*PI+age*(1.47 if style==1 else 2.7)
   var ray=X*cos(a)+Z*sin(a)
   var v=low+ray*(r*(.97-.253*t)+.25*cos(a*3.))+U*(.26*sin(a*4.+j)+.213*j+.53*t)
   arc.append(v)
   if i%2==0:court.petal(v,.82*g,a)
  court.trail.trail(arc,.43,pink,g*.65)
 lotus(sc,court,center,r*.55,g*.92)
