extends RefCounted
# Presentation follows the two combat endpoints. The simulation resolves E
# immediately, while this boom sweeps around Yun without crossing his body.
const U=Vector3.UP
const Z=Vector3.BACK
const X=Vector3.RIGHT
var pose=preload("res://scripts/battle.gd").new()
var fresh=true
var yaw=0.
var pitch=0.
var cast_yaw=0.
var spin=0.
var time=0.
var span=0.
var start=Vector3.ZERO
var old_target=Vector3.ZERO
var weight=0.
var speed_blend=0.
var tracking=Vector3.ZERO
var volume=1.
var first_frame=true
var zoom=0.
var kick=.0
var wake=PackedVector3Array()

func reset():
 fresh=true
 first_frame=true
 span=0.
 speed_blend=0.
 kick=0.
 weight=0.
 wake.clear()

func blink(ev,dest):
 start=ev[1]
 old_target=dest
 var from=start-dest
 var to=ev[2]-dest
 cast_yaw=atan2(from.x,from.z) if Vector2(from.x,from.z).length()>.01 else yaw
 spin=angle_difference(cast_yaw,atan2(to.x,to.z))
 if absf(spin)>3.12:spin=absf(spin)
 span=.205+absf(spin)*.084
 var rise=Vector3.UP.angle_to(to)-Vector3.UP.angle_to(from)
 span=maxf(span,.184+absf(rise)*.154)
 time=0.
 wake=PackedVector3Array([start])

func center(g,dt):
 if fresh:
  yaw=g.angle
  pitch=g.elevation
  tracking=g.enemy
  volume=1. if g.deployed else 0.
  fresh=false
 volume=move_toward(volume,1. if g.deployed else 0.,dt*4.6)
 speed_blend=lerpf(speed_blend,smoothstep(12.,114.,g.speed.length()),1.-exp(-dt*7.5))
 tracking=tracking.lerp(g.enemy,1.-exp(-dt*14.))
 var here=g.p
 weight=0.
 if time<span:
  time=minf(span,time+dt)
  var t=time/span
  var u=smoothstep(0.,1.,t)
  weight=sin(t*PI)
  var from=start-old_target
  var to=g.p-g.enemy
  var a=from.length()
  var b=to.length()
  var delta=angle_difference(cast_yaw+spin,atan2(to.x,to.z))
  var bearing=cast_yaw+(spin+delta)*u
  var radius=lerpf(a,b,u)
  # Cut the inside of wide turns. Preserve clearance at the crossover.
  radius-=minf(maxf(0.,radius-12.),minf(a,b)*.68*weight*smoothstep(1.,PI,absf(spin)))
  var tilt=lerpf(atan2(from.y,Vector2(from.x,from.z).length()),atan2(to.y,Vector2(to.x,to.z).length()),u)
  var radial=Z.rotated(U,bearing)*cos(tilt)+U*sin(tilt)
  here=old_target.lerp(g.enemy,u)+radial*radius
  here.y=clampf(here.y+weight*minf(1.9,a*.081),-1.58,g.SKY_HEIGHT)
  wake.append(here)
  if wake.size()>12:wake.remove_at(0)
 var target_yaw=g.angle
 var target_pitch=g.elevation
 if g.auto_aim:
  var v=g.enemy-here
  var aim=tracking.lerp(g.enemy,weight*.88)-here
  var full=atan2(-v.x,-v.z)
  var faded=atan2(-aim.x,-aim.z)
  target_yaw=full+clampf(angle_difference(full,faded),-.29,.29)
  target_pitch=clampf(atan2(aim.y,Vector2(aim.x,aim.z).length()),-1.49,1.49)
  if time<span:
   target_yaw=full
   target_pitch=atan2(v.y,Vector2(v.x,v.z).length())
 # Rate limit the take-up of a manual F lock, even at 20 fps.
 var follow=lerpf(1.-exp(-dt*24.),1.,smoothstep(.0,.32,weight))
 var turn=angle_difference(yaw,target_yaw)
 yaw+=clampf(turn*follow,-dt*11.,dt*11.)
 pitch+=clampf((target_pitch-pitch)*follow,-dt*6.6,dt*6.6)
 return here

func set_boom(sc,g,dt):
 var c=sc.camera
 var right=X.rotated(U,yaw)
 var aim=Vector3(-sin(yaw)*cos(pitch),sin(pitch),-cos(yaw)*cos(pitch))
 var top=right.cross(aim)
 var at=sc.hero.position
 var lift=sc.cuts.sky_lift()
 var distance=at.distance_to(g.enemy)
 var move=weight+.33*speed_blend
 var shoulder=(1.27+1.24*volume)*smoothstep(.5,8.,distance)
 var arm=sc.zoom+.78*volume+move*1.52+.69*lift
 var height=1.01+.78*volume+.34*move
 var pos=at-aim*arm+right*shoulder+top*height
 pos.y=maxf(-2.67,pos.y)
 var tremor=sc.shake*Vector3(sin(sc.ticks*146.),cos(sc.ticks*94.),0.)*.19
 c.position=pos+tremor+aim*kick*.27
 var view=aim
 if g.auto_aim:
  # Match the framing at 10 m and 800 m without losing a flying target.
  view=(aim*(distance+arm)-right*shoulder-top*height).normalized()
  if pos.y<=-2.669:view=(at+aim*distance-pos).normalized()
  view=(view-right*.078-top*(.051-.116*lift)).normalized()
 c.basis=Basis.looking_at(view,top)
 var fov=52.6+move*10.3+lift*7.5-g.charge*4.1
 zoom=fov if first_frame else lerpf(zoom,fov,1.-exp(-dt*17.))
 c.fov=clampf(zoom-sc.zoom_kick-kick*2.1,44.,72.)
 kick=move_toward(kick,0.,dt*6.1)
 first_frame=false

func wings(sc,g,dt):
 pose.angle=yaw
 pose.previous=128
 pose.speed=Vector3.RIGHT*12.
 pose.cooldown[4]=g.cooldown[4]
 sc.wings.open=1.
 sc.wings.apply(sc,pose,dt,sc.hero.position)
 var power=smoothstep(0.,1.,volume)
 sc.wings.open=power
 for i in 2:
  var n=sc.wings.roots[i]
  n.visible=power>.025
  var room=smoothstep(11.,54.,sc.hero.position.distance_to(g.enemy))
  n.scale=Vector3.ONE*power*(.586+.073*room+.081*speed_blend+.1*weight)
  n.rotation.z-=(i*2.-1.)*((1.-power)*.91+.548-.072*room-.042*speed_blend)

func streak(sc):
 if wake.size()<2:return
 var f=1.-smoothstep(span,span+.205,sc.shift_age)
 if f<=0.:
  wake.clear()
  return
 var axis=sc.camera.basis.x
 for j in [-1.,1.]:
  var path=PackedVector3Array()
  for i in range(wake.size()-1,-1,-1):
   path.append(wake[i]+axis*j*(.66+.13*cos(sc.ticks*21.+i))+.14*U)
  sc.cuts.flow.trail(path,.42,Color("79ccff"),f*.84)
