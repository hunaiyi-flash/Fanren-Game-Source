extends RefCounted
const F=preload("res://scripts/forge.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const ivory=Color("fff9cc")
const gold=Color("efb53d")
const grip=Color("5a301e")
var blade
var skyblade=preload("res://scripts/zenith.gd").new()
var great
var swarm
var blade_mat=ShaderMaterial.new()
var sun=ShaderMaterial.new()
var tips=[]
var serpent=preload("res://scripts/jiao.gd").new()
var tempest=preload("res://scripts/tempest.gd").new()
var pressure=preload("res://scripts/pressure13.gd").new()
var hilt_facing=Vector3.ZERO
var lens_arm=Vector3.ZERO
var stage_axis=Vector3.ZERO
var previous_action=""
var steel_roll=.0
var wrist_turn=Quaternion.IDENTITY
var pole=Vector3.ZERO
var recovery=0.
var last_shot=Transform3D.IDENTITY
var last_fov=55.
var blend_from=Vector3.ZERO
var clash_fx=preload("res://scripts/blade_clash.gd").new()
func contact(ev):clash_fx.cue(ev)
var director=0.
var cut_to=.0
const angles=[[-1.6,-1.2,.29,1.44],[1.43,.84,-.31,-1.32],[-.87,-.21,.23,.6]]
func jian(parts):
 var m=F.new()
 var edge=Color("ffeab1") if parts else Color("ffe69a")
 var plane=Color("a96a25") if parts else Color("eb9423")
 m.tube(Z*.179,-Z*.168,.024,.023,grip,9)
 if parts:
  for i in 9:
   m.tube(Z*(.145-i*.033),Z*(.131-i*.033),.026,.026,gold,9)
 m.ball(Z*.177,Vector3(.037,.037,.044),gold,9)
 m.tube(-Z*.157,-Z*.225,.052,.046,gold)
 for s in [-1.,1.]:
  var h=X*s
  m.tube(-Z*.19,h*.114-Z*.166,.045,.025,gold)
  m.tube(h*.114-Z*.166,h*.21-Z*.244,.031,.002,edge)
  if parts:
   m.tube(h*.057-Z*.181,h*.092-Z*.264,.018,.005,edge)
   m.ball(U*s*.044-Z*.188,Vector3(.019,.012,.027),Color("16977e"))
  for j in [-1.,1.]:
   var a=-Z*.207
   var b=-Z*1.28
   var l=a+h*.051
   var r=b+h*.033
   var top=a+U*j*.018
   var end=b+U*j*.011
   m.quad(top,l,r,end,edge if j*s>0 else plane)
   m.tri(end,r,-Z*1.528,edge)
   m.quad(l,l+h*.008,r+h*.006,r,ivory)
   m.tube(top,end,.003,.001,ivory,4)
 return m.upload()
func build(sc,c):
 for mat in [blade_mat,sun]:mat.shader=preload("res://art/sunmetal.gdshader")
 blade=sc.obj(jian(true),blade_mat,Vector3.ZERO,c)
 var mesh=jian(false)
 mesh.surface_set_material(0,sun)
 swarm=c.backdrop.batch(mesh,72,c)
 skyblade.build(sc,c)
 great=skyblade.sword
 pressure.make(sc,c)
 serpent.make(sc,c)
 tempest.init(c)
 reset()
func reset():
 tempest.clear()
 pressure.reset()
 lens_arm=Vector3.ZERO
 stage_axis=Vector3.ZERO
 hilt_facing=Vector3.ZERO
 previous_action=""
 pole=Vector3.ZERO
 steel_roll=0.
 wrist_turn=Quaternion.IDENTITY
 recovery=0.
 serpent.reset()
 clash_fx.reset()
 tips.clear()
 blade.hide()
 skyblade.reset()
 swarm.visible_instance_count=0
 director=0.
 cut_to=0.
func aim(v):
 var d=v.normalized()
 if d.is_zero_approx():return Basis.IDENTITY
 return Basis.looking_at(d,X if absf(d.y)>.956 else U)
func camera(sc,c,g,dt):
 var lens=sc.camera
 var at=g.p
 var b=g.enemy
 var d=(b-at).normalized()
 var right=X.rotated(U,g.angle)
 var w=g.apex
 if w>0.:
  lens_arm=Vector3.ZERO
  stage_axis=Vector3.ZERO
  var center=b-d*.38
  if w<1.03:
   var push=smoothstep(.037,.89,w)
   var hands=c.li.joint("D10R").lerp(c.li.joint("D10L"),.5)
   lens.position=at+(-Z).rotated(U,g.angle)*(2.28-push*.83)+right*(.45-push*.39)+U*(.68-push*.116)
   lens.look_at((at+U*.442).lerp(hands,.71*push))
   lens.fov=44.+3.*smoothstep(.79,1.02,w)
  elif w<2.86:
   var a=(w-1.03)/1.83
   var flat=-Z.rotated(U,g.angle)
   var spacing=at.distance_to(b)
   var sweep=smoothstep(.0,.97,a)
   var reach=minf(spacing*.355,5.31)
   var look=b-flat*reach+U*(4.51+sweep*2.17)
   var arm=(right*.91-flat*.41).rotated(U,-.66+sweep*.735)
   lens.position=look+arm*(15.9+maxf(0.,spacing-8.)*.72)+U*(-5.9+4.72*sweep)
   lens.look_at(look)
   lens.fov=64.-sweep*6.
   lens.rotate_object_local(Z,-.027*sin(a*PI))
  else:
   var u=smoothstep(2.86,3.37,w)
   var recoil=smoothstep(3.337,4.12,w)
   var slam=exp(-absf(w-3.34)*11.)
   lens.position=center+right*(11.65-u*4.61+recoil*6.9)+Z.rotated(U,g.angle)*(7.21+u*.66)+U*(.51+recoil*6.71)
   lens.position+=U*sin(w*130.)*.15*slam+right*.109*slam*cos(w*81.)
   lens.look_at(center+U*(5.17-u*4.32+.41*recoil))
   lens.fov=65.-u*17.+15.*recoil+6.2*slam
   lens.rotate_object_local(Z,-.039*sin(w*48.)*slam)
   last_shot=lens.transform
   last_fov=lens.fov
   recovery=.443
  return
 if not g.li:return
 var close=c.magic.close_time
 var clash=(g.bound>0. or c.magic.pending_break or close>.66)
 var flying=serpent.age>=0. and serpent.age<serpent.span*1.12
 var near=1.-smoothstep(3.54,8.12,at.distance_to(b))
 if g.reply>0. or g.riposte>0. or g.grip>0.:near=1.
 if g.pursuit>0.:near=maxf(near,smoothstep(.07,.82,1.-g.pursuit/g.CONTACT[g.slash]))
 # Track the animated body through the lateral step rather than the instantaneous
 # gameplay displacement. This also keeps both performers in the same screen order.
 if near>.01 and g.auto_aim:
  at=at.lerp(c.li.hero.position,.86*(1.-smoothstep(.052,.196,sc.shift_age)))
  var horizontal=Vector3(b.x-at.x,0.,b.z-at.z).normalized()
  if horizontal.length_squared()<.1:horizontal=-Z.rotated(U,g.angle)
  if stage_axis.is_zero_approx() or horizontal.dot(stage_axis)<-.9:stage_axis=horizontal
  stage_axis=stage_axis.slerp(horizontal,1.-exp(-dt*10.3)).normalized()
  right=stage_axis.cross(U).normalized()
  d=stage_axis
 else:
  stage_axis=Vector3.ZERO
  lens_arm=Vector3.ZERO
 director=move_toward(director,1. if flying else 0.,dt*4.)
 cut_to=move_toward(cut_to,1. if clash else 0.,dt*4.4)
 var pos=lens.position
 var focus=b
 var amount=0.
 var fov=lens.fov
 if g.apex<=0. and close>=0. and close<.81:
  lens.fov=maxf(lens.fov,50.)
 if near>.01:
  var q=at.lerp(b,.54)
  var extra=maxf(0.,at.distance_to(b)-2.6)
  var reach=1.-smoothstep(0.,.38,clash_fx.life) if clash_fx.life>=0. else 0.
  var intent=pressure.focus
  var orbit=.084*sin(c.t*2.03)+intent*.22
  var arm=(right*(3.89+.69*extra)-d*(1.87+.37*extra)).rotated(U,orbit)+U*(.38-.53*intent)
  if lens_arm.is_zero_approx():lens_arm=arm
  lens_arm=lens_arm.lerp(arm,1.-exp(-dt*13.2))
  pos=pos.lerp(q+lens_arm,near)
  focus=q+U*(.072+.126*intent)+d*(.078*reach+.122*intent)
  amount=near
  fov=lerpf(fov,42.9+minf(7.,extra*3.8)-intent*1.91,near)
 if cut_to>.0:
  var zoom=cut_to*(.43+.57*smoothstep(.01,.69,c.magic.orbit_age))
  # Li retreats onto the line of the old shot. Stay on the duel side of
  # the axis and arc past his sleeve at nearly constant distance to the seal.
  var offset=(right-d*right.dot(d)).normalized()
  pos=pos.lerp(b-d*8.76+offset*3.94+U*.55,zoom)
  focus=focus.lerp(b-U*.39,zoom)
  amount=maxf(amount,zoom)
  fov=lerpf(fov,46.,zoom)
 if director>0.:
  var clock=serpent.age/serpent.span
  var mid=at.lerp(b,.5)
  var size=clampf(at.distance_to(b)*.81,8.41,16.)
  var pursuit=smoothstep(.43,1.05,clock)
  var turn=sin(PI*smoothstep(.12,.89,clock))
  var shoulder=mid+right*size-d*(4.28-6.2*pursuit)+U*(1.6-.46*turn)
  var snout=serpent.path(clampf(clock+.02,0.,1.),b)
  var portrait=smoothstep(.149,.31,clock)*(1.-smoothstep(.438,.695,clock))
  shoulder=shoulder.lerp(serpent.origin+serpent.width_axis*7.51+serpent.horizon_axis*3.06+U*4.86,portrait)
  pos=pos.lerp(shoulder,director)
  var framing=at.lerp(b,.326+pursuit*.461)+U*(2.57-pursuit*1.83)
  focus=focus.lerp(framing.lerp(snout,.301+.66*portrait)+U*.51*portrait,director)
  amount=maxf(amount,director)
  fov=lerpf(fov,57.-9.*portrait+3.*pursuit,director)
 if amount>.01 and g.auto_aim:
  lens.position=pos
  lens.position.y=maxf(-2.46,pos.y)
  lens.basis=lens.basis.slerp(aim(focus-lens.position),amount)
  lens.fov=fov
 if near>.16:clash_fx.view(lens,right)
 if recovery>0.:
  var react=not g.auto_aim or g.pursuit>0.
  recovery=maxf(0.,recovery-dt*(2.75 if react else 1.))
  var blend=smoothstep(0.,.443,recovery)
  lens.transform=lens.transform.interpolate_with(last_shot,blend)
  lens.fov=lerpf(lens.fov,last_fov,blend)

func weapon(sc,c,g,dt):
 var actor=c.li
 var k=actor.action
 var age=actor.age
 var j=["Lunge","Backcut","Sunder","Reprise"].find(k)
 blade.visible=(g.apex<=.0 or g.apex>=.972) and g.li and actor.hero.visible and k not in ["Fist","Raise","Seal","Crush","SweepLeft"] and g.bound<=0. and not c.magic.pending_break
 if !blade.visible:
  tips.clear()
  pole=Vector3.ZERO
  wrist_turn=Quaternion.IDENTITY
  hilt_facing=Vector3.ZERO
  previous_action=""
  return
 var hand=actor.joint("WristR",Vector3(-.024,-.079,.004))
 var facing=actor.hero.basis
 var v=Vector3(.47,-.48,-.68)
 var energy=.19
 if j>=0:
  # The blade must physically cross the contact point on the damage frame.
  # Interpolate in world space, so the hand can be displaced by the spine.
  var delta=age-dt-g.CONTACT[j]
  var along=(clash_fx.point(c,g)-hand).normalized()
  var tangent=facing*[Vector3(-1.,-.53,0),Vector3(1.,.56,0),Vector3(-.245,-1.,0),Vector3(.22,.1,0)][j]
  tangent=(tangent-along*tangent.dot(along)).normalized()
  var wind=smoothstep(-.193 if j==2 else -.168,-.022,delta)
  var follow=smoothstep(.008,.164,delta)
  var ang=-(1.-wind)*[1.64,1.44,1.82,.26][j]+follow*[1.65,1.58,1.34,.32][j]
  if j==2 and g.reply>0.:ang=-.55*smoothstep(.055,.223,delta)
  v=facing.inverse()*(along*cos(ang)+tangent*sin(ang))
  energy=wind*(1.-smoothstep(.073,.18,delta))
  if j==1:
   var lift=smoothstep(.096,.248,delta)
   v=v.normalized().slerp(Vector3(.47,.85,-.234).normalized(),lift)
 elif k=="BindYield":
  var line=(clash_fx.point(c,g)-hand).normalized()
  v=(facing.inverse()*line).slerp(Vector3(.64,.43,-.69).normalized(),smoothstep(.086,.331,age))
  v=v.slerp(Vector3(.88,-.16,-.28).normalized(),smoothstep(.28,.62,age))
  energy=.79-.59*smoothstep(.0,.44,age)
 elif k=="SideSlip":
  v=Vector3(.88,-.29,-.24).normalized().slerp(Vector3(.166,.076,-.98).normalized(),smoothstep(.1,.443,age))
 elif k=="DrivenBack":
  v=Vector3(.69,-.61,.38)
 elif k=="Ascend":
  var up=smoothstep(.58,1.23,age)
  var down=smoothstep(2.95,3.28,age)
  v=v.lerp(U,up).lerp(Vector3(.18,-.5,-1.),down)
  energy=.89
 var desired=(facing*v).normalized()
 if previous_action!=k:
  previous_action=k
  blend_from=hilt_facing
 # At the catch, the contact constraint takes precedence over the free swing.
 var limit=.0 if k=="BindYield" else (.088 if j==3 else (.118 if j>=0 else .153))
 if !blend_from.is_zero_approx() and age<limit:
  desired=blend_from.slerp(desired,smoothstep(0.,limit,age)).normalized()
 wrist_turn=actor.seat_hilt(desired,wrist_turn,1.-exp(-dt*21.))
 hand=actor.joint("WristR",Vector3(-.024,-.079,.004))
 if k=="BindYield" and age<.16:
  var contact_dir=(clash_fx.point(c,g)-hand).normalized()
  desired=contact_dir.slerp(desired,smoothstep(.076,.16,age)).normalized()
 hilt_facing=desired
 # Carry the blade's flat through overhead cuts. Switching to an arbitrary
 # perpendicular axis near the vertical makes the guard flip in the hand.
 var roll=.62*sin(age*6.28) if j>=0 else .15
 steel_roll=lerpf(steel_roll,roll,1.-exp(-dt*24.))
 pole-=desired*pole.dot(desired)
 if pole.length_squared()<.001:pole=aim(desired).y
 pole=pole.normalized()
 var horizon=U-desired*desired.y
 if horizon.length_squared()>.085:
  pole=pole.rotated(desired,clampf(pole.signed_angle_to(horizon.normalized(),desired),-1.,1.)*minf(.32,dt*6.))
 blade.transform=Transform3D(Basis.looking_at(desired,pole)*Basis(Z,steel_roll),hand)
 blade_mat.set_shader_parameter("time",c.t)
 blade_mat.set_shader_parameter("force",energy*.53)
 var tip=blade.transform*(-Z*1.52)
 if dt>0.:
  if j>=0 and energy>.067:
   if tips.size() and tips[0][1].distance_to(hand)>1.36:tips.clear()
   tips.push_front([tip,hand,c.t])
  while tips.size() and c.t-tips[-1][2]>.153:tips.pop_back()
 if j>=0 and tips.size()>1:
  for i in 8:
   var path=PackedVector3Array()
   for n in tips.size():
    var q=tips[n]
    var start=q[0].lerp(q[1],.094*i)
    if n>0:
     var prev=tips[n-1]
     for sub in [1./3.,2./3.]:
      var pivot=prev[1].lerp(q[1],sub)
      var vector=(prev[0]-prev[1]).slerp(q[0]-q[1],sub)
      path.append(pivot+vector*(1.-.094*i))
    path.append(start)
   c.trail.trail(path,.139 if i else .087,ivory if i==0 else gold,.86 if i==0 else .48-.058*i)
  sc.glow(tip,gold,.67,.41)

func ritual(sc,c,g):
 swarm.visible_instance_count=0
 skyblade.reset()
 var age=g.apex
 if age<=0.:return
 sun.set_shader_parameter("time",age)
 sun.set_shader_parameter("force",1.12)
 var base=g.enemy
 var d=(base-g.p).normalized()
 var side=X.rotated(U,g.angle)
 var rot=Basis(X,-PI*.5)
 var u=smoothstep(.76,2.53,age)
 var fading=1.-smoothstep(3.61,4.11,age)
 var r=5.7*sqrt(u)
 var cam=sc.camera.global_basis
 if age<1.04:
  skyblade.charge(sc,c,g,age)
  c.magic.aura(c.li.finger,cam,.13,gold,.476,2)
  c.wheel(sc,g.p+Z.rotated(U,g.angle)*.83,1.95*minf(1.,age*3.7),gold,.51,age*.7)
  sc.glow(c.li.finger,gold,.91,.38)
  for i in 45:
   var f=fposmod(i*.372+age*1.52,1.)
   var ray=cam*Vector3(cos(i*2.4),sin(i*2.4),sin(4.*i))
   var at=c.li.finger+ray*(1.-f)*1.26
   sc.line(at,at+ray*.148,.008,Color(ivory,f))
  return
 for j in 2:
  var y=base+U*(8.87+j*.974)
  var intensity=fading*(1.-smoothstep(2.85,3.52,age))
  c.wheel(sc,y,r*(1.+.32*j),gold,.63*intensity,age*(.43-j),true)
  c.magic.aura(y,rot,8.95*intensity,gold,.35,3,j)
 # Three tiers lift point first, bank into a spiral and feed the guard
 # in a staggered sequence. No sword vanishes until it reaches the axis.
 var num=0
 for i in 72:
  var k=i%3
  var shift=(i/3.0)*.008
  var step=smoothstep(1.23+.251*k+shift,2.27+.204*k+shift,age)
  if step>=.999:continue
  var a=TAU*floori(i/3.)/24.+age*(.53+.192*k)+k*2.37+step*1.011
  var ray=side.rotated(U,a)
  var radius=(4.51+k*1.45)*(1.-step*step)
  var pos=base+ray*radius+U*lerpf(2.14+2.49*k+sin(i+age*3.8)*.54,10.92-.87*k,step)
  var size=1.21*(1.-smoothstep(.78,1.,step))*smoothstep(.919,1.46+shift,age)
  var dir=(U*(.96-.57*step)-ray*(.16+step*2.24)-ray.cross(U)*.394).normalized()
  var tail=pos-dir*(.19+1.88*size)
  var streak=PackedVector3Array()
  for j in 7:
   var u0=j/6.
   var past=ray.rotated(U,-u0*(.157+step*.46))
   var gap=pos-U*(.078+u0*2.04*size)
   streak.append(gap+(past-ray)*(radius+step*2.)+past*u0*step*1.23)
  c.trail.trail(streak,.053,gold,.69*size)
  swarm.set_instance_transform(num,Transform3D(aim(dir)*Basis.from_scale(Vector3(size*1.44,size,size)),pos))
  num+=1
  var arc=-ray.cross(U)*(.163+step*.5)
  c.trail.arc(pos,tail,arc,.068,gold,.534*size,7)
  sc.line(pos,tail,.014,Color(ivory,.67*size))
  if i%5==0:sc.glow(pos,gold,.83,.47*size)
 swarm.visible_instance_count=num
 skyblade.blade(sc,c,g,age)
func draw(sc,c,g,dt):
 weapon(sc,c,g,dt)
 pressure.draw(sc,c,g,dt)
 clash_fx.draw(sc,c,g,dt)
 serpent.update(sc,c,g,dt)
 ritual(sc,c,g)
 tempest.update(g,serpent)
