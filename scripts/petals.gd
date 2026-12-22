extends Node3D
const B=preload("res://scripts/battle.gd")
const Actor=preload("res://scripts/performer.gd")
const X=Vector3.RIGHT
const Z=Vector3.BACK
const U=Vector3.UP
const gold=Color("ffb435")
const ivory=Color("fff3ad")
const rose=Color("ff3aaf")
const pink=Color("ffb8ef")
const aqua=Color("45ffce")
var combat=preload("res://scripts/swordplay.gd").new()
var magic=preload("res://scripts/mandate.gd").new()
var lens=preload("res://scripts/sky_lens.gd").new()
var sky_swords=preload("res://scripts/sky_blades.gd").new()
var dome_swords
var li=Actor.new()
var yun=Actor.new()
var backdrop=preload("res://scripts/valley.gd").new()
var enemy_pose=B.new()
var old_foe
var fan
var wheels=[]
var block_material=ShaderMaterial.new()
var blocks
var cloud
var count=0
var rings=0
var n=0
var pulses=[]
var cutaway=false
var inspect=0
var orbit=.0
var range_m=2.42
var height=.24
var mode=""
var x
var y
var z
var t=0.
var glow
var panel
var trail

func build(sc):
 dome_swords=sc.cuts
 sky_swords.bind(dome_swords)
 add_child(backdrop)
 backdrop.build(sc)
 li.make(self,preload("res://art/LiHuayuan.glb"),1)
 yun.make(self,preload("res://art/YunLu.glb"),2)
 var m=sc.Forge.new()
 var black=Color("301d30")
 var silver=Color("d4c4ac")
 for i in 18:
  var d=U.rotated(Z,-1.12+i*.125)
  var e=U.rotated(Z,-1.12+(i+1)*.125)
  m.quad(d*.121,e*.121,e*.419,d*.419,Color("ded0b1") if i%2 else Color("9f7b81"))
  m.tube(d*-.061,d*.431,.006,.003,black,4)
  m.tube(d*.413,e*.413,.006,.006,silver,4)
  m.tube(d*.326,e*.326,.007,.007,Color("6a2945"),4)
 m.ball(Vector3.ZERO,Vector3.ONE*.018,gold,9)
 fan=sc.obj(m.upload(),null,Vector3.ZERO,self)
 for j in 6:
  var material=ShaderMaterial.new()
  material.shader=preload("res://art/decree.gdshader")
  material.render_priority=1
  var seal=sc.obj(QuadMesh.new(),material,Vector3.ZERO,self)
  seal.hide()
  wheels.append(seal)
 magic.create(sc,self)
 combat.build(sc,self)
 var box=BoxMesh.new()
 box.size=Vector3(.93,.708,1.598)
 box.subdivide_width=11
 box.subdivide_height=11
 box.subdivide_depth=15
 blocks=backdrop.batch(box,76,self)
 block_material.shader=preload("res://art/brick.gdshader")
 block_material.set_shader_parameter("veins",sc.sky.get_shader_parameter("clouds"))
 block_material.set_shader_parameter("faces",preload("res://art/faces.png"))
 box.material=block_material
 # A cupped petal with a split tip and a brighter outer lip.
 for j in 5:
  var s0=j*.2
  var s1=s0+.2
  var r0=.045*sin(PI*s0)**.72
  var r1=.045*maxf(0.,sin(PI*s1))**.72
  var a=U*(.17*s0-.085)+Z*(.039*s0*s0)
  var b=U*(.17*s1-.085)+Z*(.039*s1*s1)
  for k in [-1,1]:
   m.quad(a,a+X*k*r0+Z*r0*.53,b+X*k*r1+Z*r1*.53,b,rose.lerp(pink,.91*s1))
 cloud=backdrop.batch(m.upload(),420,self)
 old_foe=sc.foe
 hide()

func enter(sc):
 lens.reset()
 sc.cuts=sky_swords
 sc.cuts.reset()
 show()
 magic.reset()
 combat.reset()
 pulses.clear()
 sc.preface=self
 sc.marks.clear()
 sc.zoom_kick=0.
 sc.shake=0.
 sc.slide=0.
 sc.shift_age=3.
 sc.wings.open=0.
 for actor in [li,yun,sc.formal,sc.battle_gear]:
  actor.reset()
  actor.hero.hide()
 sc.firmament.material_override=backdrop.sky
 for dome in sc.domes:dome.hide()
 old_foe.hide()
 sc.foe=yun.hero
 sc.hero=sc.formal.hero
 sc.tailor=sc.formal
 sc.hero.show()
 inspect=0
 yun.hero.scale=Vector3.ONE*1.25

func swap(sc):
 sc.cuts.reset()
 pulses.clear()
 sc.hero.hide()
 sc.tailor=li
 sc.hero=li.hero
 li.reset()
 li.play("Raise")
 sc.hero.show()
 sc.marks=sc.marks.filter(func(f):return f[0]=="ice")
 sc.wings.open=0.
 sc.shift_age=1.
 sc.slide=0.
 sc.shake=.11

func restore_han(sc):
 lens.reset()
 sc.hero.hide()
 sc.tailor=sc.formal
 sc.hero=sc.tailor.hero
 sc.tailor.reset()
 sc.hero.show()
 sc.shake=.07
 sc.shift_age=3.
 magic.reset()
 combat.reset()
 pulses.clear()
 if yun.action=="Ward":yun.play("Reject")
func leave(sc):
 sc.cuts.reset()
 sc.cuts=dome_swords
 sc.wings.open=0.
 for wing in sc.wings.roots:wing.hide()
 sc.firmament.position=Vector3.ZERO
 sc.firmament.scale=Vector3.ONE
 sc.camera.far=250.
 hide()
 li.hero.hide()
 yun.hero.hide()
 sc.preface=null
 sc.foe=old_foe
 sc.firmament.material_override=sc.sky
 for dome in sc.domes:dome.show()
 sc.formal.hero.hide()
 sc.tailor=sc.battle_gear if sc.armored else sc.formal
 sc.hero=sc.tailor.hero
 sc.hero.show()
 sc.shift_age=3.
 sc.slide=0.
 sc.marks.clear()
 magic.reset()
 combat.reset()
 pulses.clear()
 inspect=0

func hide_blades(g):return g.li or mode=="portrait"

func animate(sc,g,dt):
 t=sc.ticks
 enemy_pose.p=g.enemy
 var d=(sc.hero.position-g.enemy).normalized()
 if g.reply>0.:
  d=g.intercept
 elif combat.clash_fx.palm>=0. and combat.clash_fx.palm<.29:
  d=g.intercept.slerp(d,smoothstep(.075,.29,combat.clash_fx.palm)).normalized()
 enemy_pose.angle=atan2(-d.x,-d.z)
 enemy_pose.elevation=asin(d.y)
 yun.move(enemy_pose,t,dt)
 if g.li and magic.compression>0.:
  var reaction=sin(PI*magic.compression/.157)
  yun.hero.rotation.z+=reaction*[.137,-.117,.046][magic.hit_axis]
  yun.hero.rotation.x+=reaction*(.048+.052*magic.hit_axis)
  yun.hero.position+=(-d*.127+U*[-.021,-.19,.04][magic.hit_axis])*reaction
 yun.attach(dt)
 var camera=sc.camera
 if mode=="duel":
  # The opening cut is a solo portrait. At point-blank range the target
  # can otherwise occupy the entire reverse camera, especially on a slope.
  yun.hero.visible=not (g.apex>0. and g.apex<1.03)
  magic.update(sc,g,dt)
  combat.camera(sc,self,g,dt)
 var shoulder=g.p+U*.33
 if mode=="portrait":
  sc.hero.visible=inspect==0
  yun.hero.visible=inspect==1
  yun.hero.scale=Vector3.ONE
  var subject=li.hero if inspect==0 else yun.hero
  var center=subject.position+U*height
  camera.position=center+Z.rotated(U,orbit+subject.rotation.y)*range_m+U*.03
  camera.fov=37.
  camera.look_at(center)
 elif mode=="outcome":
  camera.position=g.p+Z.rotated(U,g.angle)*3.1+U*.45+X.rotated(U,g.angle)*1.01
  camera.look_at(shoulder.lerp(g.enemy,.56))
  camera.fov=45.
 else:
  if camera.position.y< -2.92:
   camera.position.y=-2.92
   camera.look_at(shoulder.lerp(g.target(),.48))
  if g.li and g.form_age<1.:
   camera.fov+=6.*sin(g.form_age*PI)
 backdrop.update(sc,g,dt)
 sc.camera.far=2240. if !g.li else 250.
 sc.firmament.scale=Vector3.ONE*(13. if !g.li else 1.)
 sc.firmament.position=camera.position if !g.li else Vector3.ZERO
 fan.visible=yun.hero.visible and yun.action in ["Fan","Idle"] and (mode=="portrait" or yun.action=="Fan")
 fan.position=yun.joint("D11R")
 fan.basis=yun.hero.basis*Basis(Z,-.64-.64*yun.push)*Basis(U,-.32+yun.push*1.52)*Basis(X,-.34)
 x=camera.global_basis.x
 y=camera.global_basis.y
 z=camera.global_basis.z

func route(sc,ev):
 magic.cue(ev)
 var key=ev[0]
 if key=="dash" and sc.tailor!=li:
  lens.blink(ev,enemy_pose.p)
 if key=="veil_step":
  pulses.append([key,ev[1],ev[2],0.,.64,0])
  yun.play("SlipLeft",.063)
  return true
 if key=="warn":
  yun.play(["Fan","Siphon","Reject","Grip"][ev[3]])
  return true
 if key=="impact":
  if ev[4]==8:return true
  if ev[4] in [4,7] and ev.size()>5:
   lens.kick=[.34,.51,1.][ev[5]]
   pulses.append(["shower",ev[1],ev[2],0.,.42,ev[5]])
   if ev[5]==2 and yun.action!="Ward":yun.play("Thrown",.069)
  if ev[4] in [13,14,11]:
   pulses.append(["press",ev[1],ev[2],0.,.328,[13,14,11].find(ev[4])])
  if ev[4] in [11,13,14,4,7]:pass
  elif ev[4] in [10,12] or yun.action not in ["Grip","Fan","Reject","Siphon","Ward"]:yun.play("Hit",.048)
  if ev[4]<8:return false
  sc.shake=.13 if ev[3]>120 else .034
  sc.zoom_kick=2.1 if ev[3]>120 else .66
  pulses.append(["crack",ev[1],ev[2],0.,.53,ev[4]])
  return true
 if key in ["rage","explode"]:return true
 if key=="dash" and sc.tailor==li:
  sc.shift_from=ev[1]
  sc.shift_age=0.
  li.play("SideSlip" if ev[1].distance_to(ev[2])<5. else "Dash",.093)
  pulses.append(["wind",ev[1],ev[2],0.,.54,0])
  return true
 if key=="ensnare":
  if sc.tailor==li:li.play("DrivenBack",.068)
  yun.play("AdvancingPalm",.077)
  return true
 if key in ["sever","crush"]:
  if key=="crush":
   yun.play("CrushPalm",.045)
   if sc.tailor==li:li.play("Hit",.052)
   sc.shake=.246
  else:
   yun.play("Thrown",.074)
  combat.pressure.release(ev)
  return true
 if key=="wound":sc.shake=.19
 if key=="steel":
  li.play(["Lunge","Backcut","Sunder","Reprise"][ev[4]],.083 if ev[4]!=3 else .104)
  if ev[4]<2 and yun.action in ["Idle","Fly","SlipLeft","SlipRight","Hit","Thrown"]:
   yun.play("SlipRight" if ev[4]==0 else "SlipLeft",.103)
  combat.tips.clear()
  return true
 if key=="catch":
  yun.play("BladeCatch",.068)
  return true
 if key=="miss":
  if yun.action=="BladeCatch":yun.play("Idle",.18)
  return true
 if key in ["parry","edge","rip"]:
  combat.contact(ev)
  if key=="parry":li.play("BindYield",.061)
  if key=="edge" and ev[3]>=2 and yun.action not in ["Grip","Fan","Reject","Siphon","Ward"]:
   yun.play("Thrown",.049)
  return true
 if key=="ascend":
  pulses.clear()
  li.play("Ascend",.05)
  yun.play("Ward",.118)
  return true
 if key=="sunder":return true
 if key=="reject":
  yun.play("Reject",.08)
  return true
 if key=="repulse":
  pulses.append(["petals",ev[1],ev[1],0.,.78,2])
  pulses.append(["petals",ev[1],ev[2],0.,.62,0])
  sc.shake=.19
  return true
 if key=="fist":combat.serpent.summon(ev[1],ev[2],ev[5])
 if key=="prison":yun.play("Ward",.089)
 if key in ["wheel","fist","prison"]:
  li.play({"wheel":"Raise","fist":"Fist","prison":"Seal"}[key],.046)
  pulses.append([key,ev[1],ev[2],0.,ev[5],ev[4]])
  return true
 if key in ["petals","change","wound","guard"]:
  pulses.append([key,ev[1],ev[2],0.,.94 if key=="change" else .68,ev[3]])
  return true
 return false

func wheel(sc,p,r,c,intensity,angle=0.,flat=false):
 if rings>=6 or intensity<.01 or r<.01:return
 var stamp=wheels[rings]
 rings+=1
 stamp.show()
 var basis=Basis(X,-1.45) if flat else sc.camera.global_basis
 stamp.transform=Transform3D(basis*Basis(Z,angle)*Basis.from_scale(Vector3.ONE*2.*r),p)
 stamp.material_override.set_shader_parameter("tone",Vector3(c.r,c.g,c.b))
 stamp.material_override.set_shader_parameter("clock",t)
 stamp.material_override.set_shader_parameter("light",intensity)

func brick(p,d,size,roll):
 if count>=76:return
 var dir=d.normalized()
 if dir.length_squared()<.4:dir=-z
 var b=Basis.looking_at(dir,X if absf(dir.dot(U))>.98 else U)*Basis(Z,roll)
 blocks.set_instance_transform(count,Transform3D(b*Basis.from_scale(Vector3.ONE*size),p))
 count+=1

var eye=Vector3.ZERO
func petal(p,size,a):
 if n>=420 or (p-eye).length_squared()<.96:return
 cloud.set_instance_transform(n,Transform3D((Basis(U,a)*Basis(Z,a*1.7)*Basis(X,a*.72)).scaled(Vector3.ONE*size),p))
 n+=1

func spiral(sc,p,r,h,c,alpha,twist=0.,num=4):
 for j in num:
  var track=PackedVector3Array()
  for k in 17:
   var q=k/16.
   var a=j*TAU/num+twist-q*2.78
   var d=x*cos(a)+z*sin(a)
   var here=p+d*r*(.93+.126*cos(3.*a)) + U*(h*(q-.5)+r*.119*sin(a*3.+t*4.))
   track.append(here)
   if k%3==0 and c==rose:petal(here,.38+.35*sin(q*4.),a+t)
  trail.trail(track,.083+r*.037,c,alpha)

func petals_attack(sc,g,p,q,u,kind,fade):
 var head=p.lerp(q,u)
 for j in (10 if kind==0 else 5):
  var a=TAU*j/(10. if kind==0 else 5.)+t*1.98
  var side=x*cos(a)+y*sin(a)
  var ctrl=p.lerp(q,.51)+side*(1.81+.67*kind)
  var path=PackedVector3Array()
  for i in 14:
   var v=maxf(.0,u-.035*i)
   var at=p.lerp(q,v)+side*(sin(v*PI)*(.75+.34*kind))
   if kind==0:at+=x*((j-4.5)*.63)*v+y*(.27*sin(j*9.))
   if kind==1:at=p.bezier_interpolate(ctrl,ctrl,q,v)+side*.58*v
   if kind==2:at=q+(y*cos(a+v*.67)+x*sin(a+v*.67))*v*3.63-U*(1.-v)*3.14
   if kind==3:at=p.lerp(q,v)+side*(1.-v)*3.6
   path.append(at)
   if i%3==0:petal(at,.71*fade,a+t+i*.43)
  trail.trail(path,.245,rose,fade)
  if j%2==0:sc.glow(path[0],pink,.99,.38*fade)
 sc.glow(head,rose,4.9,.67*fade)

func draw_magic(sc,g,dt):
 eye=sc.camera.position
 trail=sc.cuts.flow
 magic.begin(t)
 count=0
 rings=0
 n=0
 block_material.set_shader_parameter("clock",t)
 for seal in wheels:seal.hide()
 var p=g.p
 var b=yun.hero.position
 if !g.li:
  var reach=smoothstep(24.,162.,eye.distance_to(b))
  var scale_hint=maxf(1.,eye.distance_to(b)*.026)
  if reach>0.:
   sc.glow(b,rose,scale_hint*3.,reach*.39)
   for j in 3:
    sc.circle(b,x,y,scale_hint,.043*scale_hint,Color(pink,.75*reach),t*1.96+TAU*j/3.,.84,12)
  lens.streak(sc)
  if g.speed.length()>18. or sc.shift_age<.35:
   var rush=maxf(smoothstep(18.,115.,g.speed.length()),1.-smoothstep(.03,.35,sc.shift_age))
   for i in 37:
    var ang=i*2.399
    var pos=eye+(x*cos(ang)+y*sin(ang))*(3.+i%5)-z*(1.+fposmod(i*4.17-t*56.,14.))
    sc.line(pos,pos-z*(1.+i%4)*rush,.012,Color(ivory if i%4==0 else Color("9beaff"),.53*rush))
 var a=sc.tailor
 combat.draw(sc,self,g,dt)
 var lamp=yun.joint("D10R")
 var strength=-combat.pressure.focus
 if g.apex>0.:
  var drop=smoothstep(2.93,3.34,g.apex)
  lamp=g.enemy+U*(5.4-4.3*drop)
  strength=smoothstep(1.08,2.4,g.apex)*(1.-smoothstep(3.48,4.11,g.apex))*(1.51+1.32*drop)
 elif combat.serpent.age>=0.:
  lamp=combat.serpent.head.position
  strength=1.46*(1.-smoothstep(.96,1.18,combat.serpent.age/combat.serpent.span))
 for actor in [li,yun]:actor.silk.set_shader_parameter("duel_lamp",Vector4(lamp.x,lamp.y,lamp.z,strength))
 if g.apex>0. and g.apex<1.03:
  blocks.visible_instance_count=0
  cloud.visible_instance_count=0
  return
 if g.li and (mode!="portrait" or inspect==0):magic.hands(sc,self)
 if mode=="portrait":
  if inspect==0:
   var w=smoothstep(.27,.59,li.age)*(1.-smoothstep(.65,.9,li.age)) if li.action=="Raise" else 0.
   wheel(sc,p-z*.73,1.18+.47*w,gold,.23+.61*w,t*.1)
   if w>.01:magic.aura(p-z*.88,sc.camera.global_basis,2.36,gold,.42*w,0)
  else:
   spiral(sc,b-U*.21,.94,1.18,rose,.51,t,3)
   if yun.action=="Ward":resist(sc,g,b)
   if yun.action=="Grip":magic.grip(sc,self,yun.finger,.31)
   if yun.action=="Fan":magic.lotus(sc,self,b-z*.58,.97,.65)
 else:
  spiral(sc,b-U*.68,.82,.53,rose,.64,t*2.17,3)
  sc.glow(b-z*.4,rose,3.72,.28)
  magic.aura(b-U*1.07,sc.camera.global_basis,1.87,rose,.49,1,0.,.21)
  if g.li:
   magic.lock(sc,self,g)
   var disk=p+U*.21-z*.76
   if g.zone>0. and g.cooldown[1]<3.77:wheel(sc,disk,1.74,gold,minf(.22,g.zone*1.2),-.24*t)
   for i in (g.stacks if g.deployed and g.unlocked() and g.grip<=0. and g.apex<=0. and g.dragon<=0. and g.reply<=0. and g.riposte<=0. and p.distance_to(g.enemy)>4.52 and not g.armed and g.pursuit<=0. else 0):
    var dir=X.rotated(U,t*1.56+i*TAU/maxi(1,g.stacks))
    var at=p+dir*1.19+U*(.39+.22*sin(t*3.+i))
    brick(at,dir.cross(U)+U*.45,.239,t+i)
    sc.glow(at,gold,.62,.39)
  if yun.action=="Ward" or g.bound>0. or magic.pending_break or magic.close_time>=0.:resist(sc,g,b)
  if g.shield>0.:
   magic.aura(b-z*.78,sc.camera.global_basis,2.44,Color("9755fa"),.99*minf(1.,g.shield*3.),4)
   magic.lotus(sc,self,b+z*.61,1.95,.76)
   spiral(sc,b,1.42,1.8,rose,.84,-t*2.9,5)
  if g.snared>0. and g.grip<=0.:
   spiral(sc,p,.82,1.84,rose,.92,t*3.,6)
   magic.aura(p,sc.camera.global_basis,1.32,rose,.74,1)
   magic.grip(sc,self,yun.finger,.76)
   tether(sc,yun.joint("D12R"),p,minf(1.,g.snared*2.))
  if g.warning>0. and mode=="duel":
   var v=1.-g.warning/g.windup
   var hand=yun.joint("D12L" if g.attack%4==3 else "D12R")
   magic.grip(sc,self,hand,.38+.67*v)
   if g.attack%4==3:magic.aura(b-z*.72,sc.camera.global_basis,1.33+1.46*v,Color("9e60ff"),v,4)
   if g.attack%4==2:magic.lotus(sc,self,b-z*.27,1.3+v,.68*v)
   var q=g.mark
   var size=g.radius()
   var c=pink if g.warning>.4 else Color("ff535b")
   sc.glow(hand,rose,.89+1.85*v,.48)
   sc.circle(q,X,Z,size,.009 if g.li else .094,Color(c,.55))
   for j in 6:
    sc.circle(q,x,y,size*maxf(.073,1.-v),.006,Color(c,.41),t+j*PI/3.,.71,13)
   trail.arc(hand,q,U*.72,.049,rose,.51)
   if g.attack%4==1:
    spiral(sc,q,1.1+2.3*(1.-v),2.13,rose,.58,t*3.,3)
    tether(sc,hand,q,v)
   if g.attack%4==0:
    var side=(q-b).normalized().cross(U)
    for d in [-1.,1.]:sc.line(b+side*size*.72*d,q+side*size*.72*d,.009,Color(c,.51),.8)
   if g.attack%4==2:wheel(sc,q-U*.71,size,rose,.64,t*.37,true)
   if v>.69:petals_attack(sc,g,hand,q,smoothstep(.69,1.,v),g.attack%4,.64)
   for j in 40:
    var r=X.rotated(U,t*3.+2.4*j)
    var at=hand+r*(1.-v)*2.23+U*(.48*cos(j+t))
    petal(at,.76,t*3+j)
 for i in range(pulses.size()-1,-1,-1):
  var f=pulses[i]
  f[3]+=dt
  if f[3]>=f[4]:pulses.remove_at(i)
  else:draw_event(sc,g,f)
 blocks.visible_instance_count=count
 cloud.visible_instance_count=n

func draw_event(sc,g,f):
 var key=f[0]
 var p=f[1]
 var b=f[2]
 var u=f[3]/f[4]
 var fade=1.-u
 var burst=1.-fade*fade*fade
 var v=sin(u*PI)
 var start=p+U*.37
 var dest=g.enemy
 var normal=(dest-p).normalized()
 if key in ["shower","press"]:
  collision(sc,b,key=="press",f[5],u)
 elif key=="veil_step":
  var span=maxf(1.,p.distance_to(b)*.013)
  for i in 7:
   var dir=(x*cos(i*2.4)+y*sin(i*2.4))*span
   trail.arc(p.lerp(b,burst)+dir*fade,p.lerp(b,u*.58)+dir,dir*(1.7+i*.84),.31*span,rose if i%2 else Color("bd8bff"),fade*.78,12)
  sc.glow(b,rose,span*8.,fade*.65)
  for s in [-1.,1.]:
   sc.circle(b,x,y,span*(.41+burst*2.6),.048*span,Color(pink,fade),t*s*4.,2.5)
 elif key=="petals":
  magic.ripples(sc,self,b,u,f[5])
  if f[5]==1:spiral(sc,b,1.68*(1.-u*.67),2.06,rose,fade,-t*3.,5)
  if f[5]==0:
   for j in 8:
    var side=x*(j-3.5)*.46+U*.47*sin(j)
    trail.arc(b+side+(b-p).normalized()*burst*3.,p+side,side*.72,.237,pink,fade*.72)
 elif key in ["wound","guard","change","crack"]:
  var c=rose if key=="wound" else gold
  var large=key=="change" or (key=="crack" and f[5]>8)
  var s=2.84 if large else 1.36
  if key=="crack" and f[5]==11:return
  if key=="crack" and f[5]!=8:magic.lotus(sc,self,b+z*.51,s*(.55+burst*.27),fade*.89)
  if key=="wound":
   c=Color("bb86ff") if f[5]==3 else rose
   magic.aura(b,sc.camera.global_basis,1.28,c,fade*fade*.76,3)
   sc.glow(b,c,s*2.25,.55*fade*fade)
  else:
   if key!="crack":wheel(sc,b-z*.62,s*(.41+.61*burst),c,.67*fade**.58,t*.27)
   sc.corona(b,c,s*3.4,fade,burst)
   sc.glow(b,c,s*2.61,.78*fade)
  if key=="change":
   spiral(sc,b,.42+1.32*burst,3.26,c,v,t*4.,6)
  for j in (12 if key=="wound" else 31):
   var dir=x*cos(j*2.4)+y*sin(j*2.4)+z*.42*cos(j*5.12)
   var at=b+dir*s*burst*(.67+.25*(j%5))
   sc.line(at,at-dir*.56,.024,Color(c,fade))
 elif key=="wind":
  for j in 9:
   var side=(x*cos(2.4*j)+y*sin(2.4*j))*.73
   trail.arc(b+side,p+side,side*.4,.16,ivory,fade)
  spiral(sc,b,1.+burst,1.1,gold,.73*fade,t*3.)
 elif key=="wheel":
  var grow=smoothstep(.22,.58,u)
  var disk=start-z*.48-U*.17
  wheel(sc,disk,2.01*grow,gold,minf(.94,v*1.4),u*.67)
  magic.aura(disk-z*.08,sc.camera.global_basis,2.68*grow,gold,.54*v,0)
  for j in 16:
   var dir=x*cos(j*PI/8.+u)+y*sin(j*PI/8.+u)
   var a=p+dir*1.84
   var v0=smoothstep(.534+.007*j,1.,u)
   var at=a.lerp(dest,v0)+dir*.67*sin(PI*v0)
   brick(at,normal+dir*.4,.46*grow,t+j*.77)
   trail.arc(at,a,dir*.51,.258,gold,minf(.75,v0*4.))
   if j%4==0:sc.glow(at,gold,1.36,.51*grow)
 elif key=="fist":
  if u>.76:
   sc.glow(dest,ivory,3.24,v*.62)
  if u>.935:sc.shake=.171

func tether(sc,hand,q,v):
 for j in 3:
  var path=PackedVector3Array()
  for i in 24:
   var w=i/23.
   var a=t*7.+w*9.+j*TAU/3.
   var knot=(x*cos(a)+y*sin(a))*(.13+.45*w)
   var p=hand.lerp(q,w)+knot*w
   path.append(p)
   if i%5==0:petal(p,v*.67,a)
  trail.trail(path,.093,Color("d570ff"),v*.78)
func resist(sc,g,b):
 var l=yun.joint("D12L")
 var r=yun.joint("D12R")
 var mid=(l+r)*.5
 var pulse=sin(t*15.)
 var alpha=.46+.09*pulse
 var rad=1.48+.074*pulse-.43*magic.compression/.157
 magic.aura(mid+z*.056,sc.camera.global_basis,rad,rose,alpha,1)
 magic.lotus(sc,self,mid,rad*.86,.35)
 for p in [l,r]:
  sc.glow(p,rose,.46,.27)
  magic.aura(p,sc.camera.global_basis,.202,pink,.56,2)
  for j in 3:
   var a=t*2.16+j*2.1
   var edge=mid+(x*cos(a)+y*sin(a))*.903
   trail.arc(p,edge,y*.16,.041,pink,.68)
 if mode=="portrait":return
 var stressed=magic.pending_break or g.bound>0. or magic.close_time>.84
 if stressed:
  for i in 8:
   var point=b+magic.formation*magic.slots[i][0]
   if magic.contact_points.size()==18:point=magic.contact_points[i]
   var p=l if i%2 else r
   var delta=(point-p)*.91
   trail.arc(p,p+delta,U*.15*sin(t*7.+i),.047,rose,.4)
   if i%2==0:sc.glow(p+delta,pink,.57,.5)
 if g.bound>0. or g.retaliation>0.:
  var danger=1.-g.bound/2.58
  spiral(sc,b,1.21+danger*.29,1.61,rose,.27+danger*.32,t*3.,4)

func collision(sc,at,tiles,beat,u):
 var radius=clampf(eye.distance_to(at)*.031,1.,13.)
 var accent=Color("ffbc37") if tiles or beat==1 else Color("43ffdf")
 var core=Color("fff7bd") if tiles else Color("ddfff8")
 var energy=1.-u
 var fast=1.-pow(energy,4.)
 var cr=energy*energy
 var heavy=beat==2
 var angle=([.08,1.48,2.47][beat] if tiles else [2.23,.69,1.59][beat])
 var along=x*cos(angle)+y*sin(angle)
 var cross=y*cos(angle)-x*sin(angle)
 var center=at+z*(.43 if tiles else .2)*radius
 var size=radius*(3.84 if heavy else 2.23)
 sc.glow(center,accent,size*1.59,.56*cr)
 if heavy:sc.corona(center,core,7.*radius,.63*cr,fast)
 # A compressed ring leaves the contact plane along the direction of force.
 for sign_v in [-1.,1.]:
  var q=center+along*sign_v*size*fast
  var end=center+along*sign_v*size*maxf(.0,fast-.68*energy)
  sc.line(q,end,.091*radius,Color(accent,.63*cr),.31)
  sc.line(q,end,.029*radius,Color(core,.88*cr),.57)
 for j in 4:
  var a=j*PI*.5+u*.76+angle
  sc.circle(center,cross,along*.47+z*.33,size*(.24+fast),.031*radius,Color(accent,energy*.81),a,1.24,14)
  sc.circle(center,cross,along*.47+z*.33,size*(.24+fast)*.96,.012*radius,Color(core,cr),a,.93,11)
 for j in (51 if heavy else 23):
  var a=j*2.399+beat*.36
  var dir=along*cos(a)*(.7 if tiles else .91)+cross*sin(a)+z*.57*sin(j*1.79)
  var scale=size*(.61+.62*fposmod(j*.386,1.))
  var tip=center+dir*scale*fast-U*(radius*u*u*.84)
  var tail=tip-dir*scale*(.046+.19*cr)
  sc.line(tip,tail,.023*radius,Color(core if j%3 else accent,energy),.49)
  if j%7==0:trail.arc(tip,tail,U*.08,.137*radius,accent,cr,4)
