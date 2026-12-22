extends SceneTree
const D=preload("res://scripts/duet.gd")
const B=preload("res://scripts/battle.gd")
var checks=0
var errors=0
var a
func ok(value,tag):
 checks+=1
 if !value:
  errors+=1
  push_error(tag)
func key(code,pressed):
 var e=InputEventKey.new()
 e.keycode=code
 e.physical_keycode=code
 e.pressed=pressed
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(code):
 key(code,true)
 key(code,false)
func frame(keys=0,axis=Vector3.ZERO,dt=1./60.):
 a.g.duel(dt,keys,axis)
 a.dispatch(dt)
 a.realm.refresh(a.g,dt)
func _initialize():run.call_deferred()
func run():
 a=preload("res://passage.tscn").instantiate()
 root.add_child(a)
 a.set_process(false)
 await process_frame
 var sc=a.realm
 var base=sc.cuts
 a.start_route()
 var g=a.g
 ok(sc.cuts!=base and sc.wings.roots[0].visible and g.deployed,"initial wing and separate sky renderer")
 key(KEY_SHIFT,true)
 var controls=a.human()
 ok(controls[1].y==-1. and !(controls[0]&B.SPRINT),"shift down")
 key(KEY_SHIFT,false)
 key(KEY_C,true)
 ok(!g.deployed and a.human()[1].y==0.,"C toggles instead of descending")
 key(KEY_C,false)
 for i in 24:frame()
 ok(!sc.wings.roots[0].visible and sc.swords.visible_instance_count==0,"C hides idle gear")
 ok(g.fly_speed(false)==48.,"reduced speed")
 var slow=g.input_axis(Vector3.RIGHT,0).length()*g.fly_speed(false)
 g.toggle_flight()
 ok(slow<g.input_axis(Vector3.RIGHT,0).length()*g.fly_speed(false)*.8,"slower close strafe as well as cruise")
 g.toggle_flight()
 frame(D.SWORD)
 ok(sc.cuts.flights.size()==1 and sc.swords.visible_instance_count==36,"hidden mode can launch")
 for j in 60:frame()
 ok(sc.swords.visible_instance_count==0 and g.life==D.MAX_HP-14.,"return stowed")
 tap(KEY_C)
 for i in 21:frame()
 ok(sc.wings.open>.97 and sc.swords.visible_instance_count==36 and g.fly_speed(false)==128.,"C restores flight")
 tap(KEY_O)
 g.edge=3
 g.stacks=4
 for j in 10:frame()
 ok(a.court.count==4,"Li orbit")
 tap(KEY_C)
 frame()
 ok(a.court.count==0 and g.stacks==4 and !g.deployed,"stow seals without losing stacks")
 frame(D.FROST)
 for i in 95:frame()
 ok(g.bound>0. and a.court.count==18,"enclosure still visible")
 tap(KEY_O)
 frame()
 ok(!g.deployed and !g.li,"shared C preference")
 a.menu()
 ok(sc.cuts==base and sc.wings.open==0.,"restore original dome renderer")
 key(KEY_SHIFT,true)
 controls=a.human()
 ok(controls[1].y==0. and controls[0]&B.SPRINT,"original Shift outside prelude")
 key(KEY_SHIFT,false)
 key(KEY_C,true)
 ok(a.human()[1].y==-1.,"original C outside prelude")
 key(KEY_C,false)
 for late in [false,true]:
  var max_jump=0.
  var min_jump=INF
  for i in 30:
   g=D.new()
   g.life=D.MAX_HP*.5+(0. if late else 1.)
   g.p=Vector3(0.,20.,0.)
   g.enemy=g.p+Vector3.FORWARD.rotated(Vector3.UP,i*.073)*(8.+i*3.5)
   g.crossings=i
   var old=g.enemy
   g.veil_step()
   var jump=old.distance_to(g.enemy)
   min_jump=minf(min_jump,jump)
   max_jump=maxf(max_jump,jump)
   var site=g.enemy
   for j in 14:g.duel(.05,0,Vector3.ZERO)
   ok(site.is_equal_approx(g.enemy) and g.locked,"landing window and tracking")
  print("Shift length ",late," ",min_jump,"..",max_jump)
  ok(min_jump>=(35.9 if late else 8.9) and max_jump<=(48.1 if late else 12.1),"half HP threshold")
 for hz in [20,60,120]:
  for dir in [Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.UP]:
   a.start_route()
   g=a.g
   g.delay=8.
   var limit=0.
   var distance=0.
   var locked=true
   var previous=sc.camera.basis.z
   var closest=999.
   for i in range(roundi(hz*.84)):
    frame(D.DASH if !i else 0,dir if !i else Vector3.ZERO,1./hz)
    locked=locked and g.locked and !sc.camera.is_position_behind(g.enemy)
    var ray=sc.camera.position.direction_to(g.enemy)
    distance=maxf(distance,ray.angle_to(-sc.camera.basis.z))
    limit=maxf(limit,previous.angle_to(sc.camera.basis.z)*hz)
    previous=sc.camera.basis.z
    closest=minf(closest,sc.camera.position.distance_to(sc.hero.position))
   print("Sweep ",hz," ",dir," offset ",rad_to_deg(distance)," deg, peak ",limit," rad/s")
   ok(locked and distance<.433,"visible across blink")
   ok(limit<15. and closest>2.9,"no single-frame turn or boom collapse")
   ok(sc.hero.position.distance_to(g.p)<1. and sc.camera.position.distance_to(g.p)<12.,"catch up")
 a.start_route()
 g=a.g
 g.delay=18.
 var motion=InputEventMouseMotion.new()
 motion.relative=Vector2(2.,-3.)
 a._input(motion)
 ok(!g.auto_aim,"mouse motion releases lock for free look")
 g.auto_aim=false
 g.angle+=2.7
 tap(KEY_F)
 for j in 35:frame()
 ok(g.auto_aim and g.locked and !sc.camera.is_position_behind(g.enemy),"reacquire")
 frame(D.RAIN)
 var waves=[]
 var turns=[]
 var lost=false
 var previous_life=g.life
 var wing_folded=false
 for tick in 138:
  if tick==8:g.veil_step()
  if tick==52:
   tap(KEY_C)
   wing_folded=true
  frame(D.DASH if tick==56 else 0,Vector3.RIGHT if tick==56 else Vector3.ZERO)
  if previous_life!=g.life:
   waves.append(previous_life-g.life)
   previous_life=g.life
   var landed=0
   for f in sc.cuts.flights.values():
    if f.landed:landed+=1
   turns.append(landed)
  for id in sc.cuts.flights:
   if !sc.cuts.poses[id][0].is_finite():lost=true
 ok(waves==[20.,29.,47.] and turns==[12,24,36],"actual rain batches")
 ok(!lost and wing_folded and sc.cuts.flights.is_empty() and sc.swords.visible_instance_count==0,"catch moving hidden dock")
 tap(KEY_C)
 for j in 35:frame()
 g.cooldown[1]=0.
 for j in 225:frame(D.GATHER)
 ok(g.discharge==1 and g.life==D.MAX_HP-270. and g.stun==0. and sc.cuts.flights.is_empty(),"charged wave completes")
 a.menu()
 print("Pursuit checks ",checks," failed ",errors)
 a.breeze.stop()
 for player in a.pool:player.stop()
 await create_timer(.18).timeout
 a.queue_free()
 await create_timer(.19).timeout
 quit(1 if errors else 0)
