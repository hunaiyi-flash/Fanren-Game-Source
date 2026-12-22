extends SceneTree
const B=preload("res://scripts/battle.gd")
var count=0
var failed=0
func check(ok,tag):
 count+=1
 if not ok:
  failed+=1
  push_error(tag)
func close(a,b):return absf(a-b)<.0001
func _initialize(): verify.call_deferred()

func simulate(hz):
 var g=B.new()
 g.angle=PI
 g.auto_aim=false
 g.delay=100.
 g.step(1./hz,B.FROST,Vector3.ZERO)
 check(not g.locked and g.frost_time>0. and g.frost_casts==1,"cast from behind, no lock")
 check(g.hp==90. and g.qi==70. and g.cooldown[3]==7. and g.frost_penalty==30.,"instant payment")
 var start=g.enemy
 var origin=g.flower
 var ticks=0
 while g.frost_time>0 and ticks<hz*2:
  g.step(1./hz,B.FROST,Vector3.ZERO)
  ticks+=1
  if g.frost_time>0 and g.life!=3050.:check(false,"damage before contact")
 check(start.distance_to(g.enemy)>.2 and g.flower.distance_to(g.enemy)<.0001 and g.flower.distance_to(origin)>5.,"homing and impact")
 check(absf(ticks/float(hz)-g.frost_span)<1./hz+.0001 and g.chilled==2.3,"flight length and freeze")
 check(g.life==1525. and g.chain==1 and g.best==1,"exactly half once")
 for i in range(ticks,hz*8):g.step(1./hz,B.FROST,Vector3.ZERO)
 check(g.frost_casts==1 and close(g.qi,74.4) and close(g.frost_penalty,22.),"no auto-repeat, reduced regen")
 g.step(1./hz,0,Vector3.ZERO)
 # The boss can land attacks between casts. Measure this cast in isolation.
 var before=g.hp
 g.inv=.1
 g.step(1./hz,B.FROST,Vector3.ZERO)
 check(g.hp==before-10. and g.frost_penalty==30. and g.frost_casts==2,"refresh, no stacking")
 for i in hz*2:g.step(1./hz,0,Vector3.ZERO)
 check(g.phase==B.BURST and g.life==0. and g.flower.distance_to(g.enemy)<.0001,"second cast kills")
 var pulses=g.events.filter(func(e):return e[0]=="impact" and e[3]==1525. and e[4]==6)
 check(pulses.size()==2,"two exact damage events")
 print("Homing ",hz," Hz, first hit at ",ticks/float(hz),"s, ",pulses.size()," x 1525")

func verify():
 for hz in [20,30,60,120]:simulate(hz)
 var g=B.new()
 g.hp=10.
 g.frost()
 check(g.frost_casts==0 and g.hp==10. and g.qi==100. and g.cooldown[3]==0.,"blood gate")
 g.hp=11.
 g.qi=29.
 g.frost()
 check(g.frost_casts==0 and g.qi==29. and g.hp==11. and g.frost_penalty==0.,"spirit gate")
 g.qi=30.
 g.charge=.46
 g.frost()
 check(g.hp==1. and g.qi==0. and g.charge==0. and g.held_lock,"minimum and cancel charge")
 g.pursue(1.1)
 g.hp=100.
 g.qi=40.
 g.frost()
 check(g.frost_casts==1 and g.hp==100. and g.qi==40.,"cooldown")
 g.locked=true
 g.skill(0)
 check(close(g.qi,40.2),"sword recovery")
 g.restore(18.)
 check(close(g.qi,42.),"counter recovery")
 g.recover(29.99)
 check(close(g.qi,58.4945) and g.frost_penalty>0.,"30s penalty")
 g.recover(.02)
 check(close(g.qi,58.555) and g.frost_penalty==0.,"boundary split")
 g.recover(1.)
 g.restore(2.)
 check(close(g.qi,66.055),"full speed restored")
 g.begin_search(true)
 g.frost()
 check(g.frost_time==0 and g.hp==100. and g.qi==100. and not g.frost_penalty,"no opponent and reset")
 var game=preload("res://trial.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.gallery()
 var sc=game.realm
 var gallery=sc.study
 gallery.choose(game,7)
 gallery.slow=1.
 gallery.update(game,.01)
 check(sc.swords.instance_count==36 and sc.swords.visible_instance_count==36 and sc.hero.visible,"36 swords")
 var mesh=sc.close_blade
 var verts=mesh.surface_get_array_len(0)
 print("Blade vertices ",verts,"; ice vertices ",sc.lotus.node.mesh.surface_get_array_len(0))
 check(sc.swords.mesh==sc.flight_blade and sc.flight_blade.surface_get_array_len(0)<verts*.22 and sc.flight_blade.get_aabb().size.y>1.36,"indexed flight silhouette")
 print("Flight vertices ",sc.flight_blade.surface_get_array_len(0))
 check(verts>1800 and mesh.get_aabb().size.y>1.36,"bamboo weapon mesh")
 var angles=[]
 var swept=[]
 var coverage=true
 for i in 36:
  var rel=sc.cuts.cache[i]-sc.hero.position
  angles.append(atan2(rel.z,rel.x))
  swept.append(0.)
 for k in 162:
  gallery.update(game,.05)
  var quadrants=[0,0,0,0]
  for i in 36:
   var rel=sc.cuts.cache[i]-sc.hero.position
   var angle=atan2(rel.z,rel.x)
   var delta=angle_difference(angles[i],angle)
   swept[i]+=delta
   angles[i]=angle
   quadrants[(1 if rel.x>=0 else 0)+(2 if rel.z>=0 else 0)]+=1
   if Vector2(rel.x,rel.z).length()<1.1:coverage=false
  if quadrants.min()<7:coverage=false
 check(coverage,"all quadrants on every sampled frame")
 var circles=true
 for i in 36:
  if swept[i]*(-1 if i>=12 and i<24 else 1)<TAU:circles=false
 check(circles,"every blade completes a revolution in its own direction")
 gallery.choose(game,8)
 gallery.update(game,.04)
 check(not sc.hero.visible and sc.swords.visible_instance_count==1 and sc.swords.mesh==mesh,"single blade gallery")
 gallery.choose(game,3)
 for i in 15:gallery.update(game,.04)
 check(sc.hero.visible and sc.lotus.node.visible and sc.lotus.petals==25,"gallery ice blossom")
 game.menu()
 game.mode="fight"
 sc.show()
 g=game.g
 g.frost()
 sc.event(g.events.pop_front())
 sc.refresh(g,.01)
 check(sc.lotus.node.visible and sc.lotus.node.position.is_equal_approx(g.flower),"live flower anchor")
 game.hold=true
 game._process(.05)
 check(g.frost_time==g.frost_span and g.frost_penalty==30.,"pause")
 game.hold=false
 var rear=true
 for j in 48:
  g.angle=j*PI/12.
  g.elevation=sin(g.angle)*1.1
  g.p=Vector3.BACK.rotated(Vector3.UP,g.angle)*23.72
  g.auto_aim=false
  game.fight(.05)
  var v=sc.camera.position-sc.hero.position
  if v.dot(Vector3.BACK.rotated(Vector3.UP,g.angle))<.01 or sc.camera.position.length()>24.83:rear=false
 check(rear,"rear view at shield with high pitch")
 check(not sc.lotus.node.visible and sc.swords.visible_instance_count==36,"cleanup")
 print("Ice, orbit & camera checks ",count," failed ",failed)
 game.queue_free()
 await create_timer(.35).timeout
 quit(1 if failed else 0)
