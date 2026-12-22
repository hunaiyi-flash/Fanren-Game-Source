extends SceneTree
const D=preload("res://scripts/duet.gd")
var cases=0
var failed=0
func check(ok,msg):
 cases+=1
 if not ok:
  failed+=1
  push_error(msg)
func _initialize():run.call_deferred()
func run():
 for hz in [20,30,60,120]:
  var dt=1./hz
  for way in ["hit","late","guard","change","exhaust","fatal","early","frost"]:
   var g=D.new()
   g.transform_form()
   g.delay=20.
   for i in 4*hz:
    g.duel(dt,D.SWORD if g.sword_hits<3 else 0,Vector3.ZERO)
    if g.grip>0.:break
   check(g.counter_hits==1 and g.hp==89. and g.grip>0. and g.returns==0,"strike before grip")
   check(g.enemy.distance_to(g.parry_origin)>.53,"Yun advances")
   var q=g.qi
   var maximum=g.p.y
   if way=="change":g.transform_form()
   if way=="exhaust":g.qi=0.
   if way=="fatal":g.hp=8.
   if way=="frost":g.hurt(3,1.,6)
   for i in range(2*hz):
    var key=0
    if (way=="late" and g.grip<=dt) or way=="early":key=D.DASH
    if way in ["guard","exhaust"]:key=D.RAIN
    g.duel(dt,key,Vector3.ZERO)
    maximum=maxf(g.p.y,maximum)
    if g.grip<=0.:break
   check(g.grip<=0. and g.snared<=0.,"end grip")
   check(g.counter_hits==1,"no repeated initial hit")
   if way in ["early","late","guard"]:
    check(g.hp==89. and g.escapes==1 and !g.slams,"defense pays off")
    check(g.riposte==0.,"breaking the bind does not grant an early counter")
    if way=="guard":
     check(g.qi<q-17. and g.zone==0. and g.scores[1]==1,"consume Q and spirit")
    else:check(g.cooldown[4]>2. and g.p.distance_to(g.enemy)>3.,"short step and cooldown")
   elif way=="frost":check(g.hp==89. and g.slams==0,"in-flight ice interrupts")
   else:
    check(g.slams==1 and !g.escapes,"one follow-up")
    check(maximum>g.grasp_from.y+.31,"captured player lifts before fall")
    if way=="fatal":check(g.hp==0. and g.phase==D.LOST,"lethal follow-up")
    else:check(g.hp==81.,"both hits count once")
    if way=="change":check(!g.li and g.scores[1]==0,"O cannot release grip")
    if way=="exhaust":check(g.scores[1]==0,"unaffordable guard")
  var combo=D.new()
  combo.delay=9.
  combo.transform_form()
  combo.duel(dt,D.SWORD,Vector3.ZERO)
  while combo.cooldown[0]>.135:combo.duel(dt,0,Vector3.ZERO)
  combo.duel(dt,D.SWORD,Vector3.ZERO)
  for i in roundi(.55*hz):combo.duel(dt,0,Vector3.ZERO)
  check(combo.scores[0]==2 and combo.sword_hits==2 and combo.blade_queue==0.,"single buffered tap chains once")
 var app=preload("res://passage.tscn").instantiate()
 root.add_child(app)
 app.set_process(false)
 app.set_process_input(false)
 app.start_route(true)
 var c=app.court
 var g=app.g
 g.delay=90.
 var palm_seen=false
 var closest=100.
 var last=Vector3.ZERO
 var swing=0.
 for i in 310:
  app.hold=false
  app.tap=D.SWORD if i>=65 and g.sword_hits<3 else 0
  app._process(1./60.)
  if g.reply>0. and !palm_seen:
   palm_seen=true
   var sword=c.combat.blade.transform
   var palm=c.yun.joint("D10R")
   print("Hilt distance ",palm.distance_to(sword.origin)," aim angle ",rad_to_deg((-sword.basis.z).angle_to(palm-sword.origin))," action ",c.li.action," actor dist ",c.li.hero.position.distance_to(c.yun.hero.position))
   closest=Geometry3D.get_closest_point_to_segment(palm,sword.origin,sword*(Vector3.FORWARD*1.528)).distance_to(palm)
  if i>=68 and i<140:
   var v=c.combat.hilt_facing
   if last.length()>.9 and v.length()>.9:swing=maxf(swing,last.angle_to(v))
   last=v
  if g.grip>0.:break
 print("Blade-palm gap ",closest," m, peak tip angle between adjacent frames ",rad_to_deg(swing)," degrees")
 check(closest<.155 and palm_seen,"palm catches the actual blade")
 check(swing<1.21,"no sudden blade reversal")
 check(c.yun.action=="AdvancingPalm" and c.li.action=="DrivenBack","paired grapple")
 var held=g.grip
 app.hold=true
 for i in 15:app._process(.04)
 check(g.grip==held,"pause is stable")
 app.hold=false
 app.tap=D.DASH
 app._process(.016)
 check(c.li.action=="SideSlip" and g.escapes==1,"slip and escape")
 for i in 80:app._process(.016)
 app.tap=D.VOLT
 var snake=c.combat.serpent
 var peak=0.
 var seen=false
 var up=Vector3.ZERO
 for i in 129:
  app._process(1./60.)
  if snake.age>0. and snake.age<1.5:
   seen=true
   if up.length()>.1:peak=maxf(peak,snake.up.angle_to(up))
   up=snake.up
 print("Crest frame peak angle ",rad_to_deg(peak))
 check(peak<1.38 and seen,"dragon frame follows turn")
 check(snake.spine.size()==62 and snake.ridges.size()==62,"continuous scaled back")
 check(!snake.root.visible,"dragon exits")
 g.will=100.
 g.locked=true
 app.tap=D.APEX
 for i in 150:app._process(1./60.)
 check(c.combat.great.visible and c.backdrop.ground.get_shader_parameter("apex")>2.,"sword lights night")
 for i in 134:app._process(1./60.)
 check(g.apex_hits==1 and c.backdrop.ground.get_shader_parameter("apex")==0. and !c.combat.great.visible,"sword clears")
 app.menu()
 # The camera used to pass through Li's raised sleeve during the first lock.
 # Sample the actual J path, measuring the lens and sightline to the seal.
 app.guided=true
 app.start_route()
 g=app.g
 var gap=100.
 var sight=100.
 var samples=0
 for i in 400:
  app.hold=false
  app._process((.85 if g.bound>0. else 1.)/30.)
  if g.bound<=0.:
   if samples>0:break
   continue
  samples+=1
  var eye=app.realm.camera.position
  var body=c.li.hero.position
  gap=minf(gap,body.distance_to(eye))
  sight=minf(sight,body.distance_to(Geometry3D.get_closest_point_to_segment(body,eye,g.enemy)))
 print("Seal framing ",samples," frames, lens ",gap," m, sight ",sight," m")
 check(samples>=65,"formation shot plays through")
 check(gap>2.,"camera clears raised sleeve")
 check(sight>1.24,"clear view of seal")
 app.menu()
 app.breeze.stop()
 for node in app.pool:node.stop()
 await create_timer(.34).timeout
 app.queue_free()
 await create_timer(.34).timeout
 print("Pressure checks ",cases," failed ",failed)
 quit(1 if failed else 0)
