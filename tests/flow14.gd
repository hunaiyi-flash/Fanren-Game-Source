extends SceneTree
const D=preload("res://scripts/duet.gd")
var failed=0
var total=0
var app
func expect(ok,msg):
 total+=1
 if not ok:
  failed+=1
  push_error(msg)
func _initialize():run.call_deferred()
func run():
 app=preload("res://passage.tscn").instantiate()
 root.add_child(app)
 app.set_process(false)
 app.set_process_input(false)
 app.audit=false
 app.guided=false
 for route in ["step","guard","hit","escape"]:
  measure(route,60)
 for hz in [20,30,120]:
  measure("step",hz)
  measure("escape",hz)
 effects()
 app.breeze.stop()
 for node in app.pool:node.stop()
 app.queue_free()
 await create_timer(.36).timeout
 print("Flow checks ",total," failed ",failed)
 quit(1 if failed else 0)

func measure(route,hz):
 app.start_route(true)
 var c=app.court
 var g=app.g
 g.delay=90.
 var old=[]
 var accel=[]
 var peak=[0.,0.,0.,0.,0.,0.]
 var state=["","","","","",""]
 var opening=false
 var contact=0
 var catch_error=0.
 var count=0
 for i in 6*hz:
  app.hold=false
  app.tap=D.SWORD if i>hz and g.sword_hits<3 else 0
  if g.reply>0. and g.reply<.5:
   if route=="step" and g.cooldown[4]<=0.:app.tap=D.DASH
   if route=="guard" and g.scores[1]==0:app.tap=D.RAIN
  if route=="escape" and g.grip>0. and g.grip<.32:app.tap=D.DASH
  if g.riposte>0.:app.tap=D.SWORD
  app._process(1./hz)
  var a=c.li
  var b=c.yun
  if g.reply>0. and !opening:
   opening=true
   contact=i
  if g.reply>0. and i-contact<hz*.073:
   var sword=c.combat.blade.transform
   var palm=b.joint("D10R")
   catch_error=maxf(catch_error,Geometry3D.get_closest_point_to_segment(palm,sword.origin,sword*(Vector3.FORWARD*1.528)).distance_to(palm))
   count+=1
  var pose=[a.joint("WristR")-a.hero.position,b.joint("WristR")-b.hero.position,c.combat.hilt_facing,a.joint("Hair5")-a.hero.position,b.joint("Hair5")-b.hero.position,a.continuity.previous_drive]
  if i>hz and old.size()>0:
   var moves=[]
   for j in pose.size():
    var delta=pose[j]-old[j]
    if j==2 and (pose[j].length_squared()<.7 or old[j].length_squared()<.7):delta=Vector3.ZERO
    moves.append(delta)
    if !accel.is_empty():
     var jump=delta.distance_to(accel[j])
     if jump>peak[j]:
      peak[j]=jump
      state[j]=str(i,"/",a.action,"/",b.action)
   accel=moves
  old=pose
  if g.escapes+g.slams+g.returns>0 and g.t>4.86:break
 print(route," ",hz," peaks ",peak," at ",state," catch ",catch_error," n ",count)
 expect(g.parries==1 and opening,"one bind")
 expect(g.slams==int(route=="hit") and g.returns==int(route in ["step","guard"]) and g.escapes==int(route=="escape"),"outcome "+route)
 expect(count>0 and catch_error<.127,"blade stays at the guard")
 if hz==60:
  expect(peak[0]<.155 and peak[1]<.183,"wrist acceleration at handoff")
  expect(peak[2]<.283,"blade has no sudden reset")
  expect(peak[3]<.14 and peak[4]<.125,"no sudden hair swing")
  expect(peak[5]<.116,"drive crosses action boundary")
 for actor in [c.li,c.yun]:
  var s=actor.silk
  var chest=s.get_shader_parameter("thorax")
  var up=s.get_shader_parameter("cloth_up")
  var back=s.get_shader_parameter("cloth_back")
  expect(absf(chest.w-actor.hero.global_basis.x.length())<.0001,"garment collision units")
  expect(up.is_normalized() and back.is_normalized() and absf(up.dot(back))<.0001,"garment reference frame")
  for arm in ["R","L"]:
   var p=s.get_shader_parameter("wrist_"+arm.to_lower())
   var q=actor.joint("Wrist"+arm)-actor.joint("Chest")
   expect((p*chest.w).distance_to(q)<.0001,"cuff follows wrist")
 app.menu()

func effects():
 app.start_route(true)
 app.hold=false
 var g=app.g
 var c=app.court.combat
 var fx=c.tempest
 g.edge=3
 g.delay=28.
 app.tap=D.VOLT
 var view=app.realm.camera
 var peak=0.
 var snout_in_frame=0
 for i in 128:
  app._process(1./60.)
  var snake=c.serpent
  if snake.age>0.:
   peak=maxf(peak,snake.head.basis.x.length())
   if snake.age>.44 and snake.age<.74:
    var eye=view.unproject_position(snake.head.position)
    if !view.is_position_behind(snake.head.position) and Rect2(112,69,1056,552).has_point(eye):snout_in_frame+=1
   if i==34:
    expect(fx.motes.visible_instance_count==586 and fx.samples.size()==32,"jiao trail budget")
    expect(fx.samples[0].is_equal_approx(snake.head.position) and fx.samples[31].is_equal_approx(snake.spine[61]),"trail endpoints")
 print("Dragon scale ",peak," framed ",snout_in_frame)
 expect(peak>1.49 and snout_in_frame>=15,"head remains in view")
 expect(fx.motes.visible_instance_count==0,"no residual trail")
 g.will=100.
 app.tap=D.APEX
 var touched=false
 var prev=g.life
 var last
 var peak_turn=0.
 for i in 290:
  app._process(1./60.)
  if i==102:expect(fx.motes.visible_instance_count==1856 and c.swarm.visible_instance_count==72,"motes and blades")
  if g.life<prev:
   expect(not touched and g.apex>=3.33 and g.apex<3.35,"one strike at the luminous impact")
   touched=true
   prev=g.life
  if i>242 and last!=null:peak_turn=maxf(peak_turn,last.angle_to(view.basis.z))
  last=view.basis.z
 expect(touched and c.recovery<=.001 and peak_turn<.29,"return camera continuity")
 expect(fx.motes.visible_instance_count==0 and !c.skyblade.pillar.visible,"end of eruption")
 app.menu()
 expect(!c.serpent.root.visible and fx.motes.visible_instance_count==0,"scene resets effects")
