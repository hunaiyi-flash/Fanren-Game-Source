extends SceneTree
const D=preload("res://scripts/duet.gd")
var count=0
var errors=0
func check(ok,msg):
 count+=1
 if !ok:
  errors+=1
  push_error(msg)
func _initialize():run.call_deferred()
func run():
 var g=D.new()
 g.hp=68.
 g.qi=70.
 g.cooldown[1]=4.
 g.cooldown[4]=1.4
 g.transform_form()
 g.cooldown[1]=3.
 g.cooldown[2]=1.2
 g.duel(.04,0,Vector3.ZERO)
 check(g.li and g.inv==0 and g.cooldown[4]>1.3,"no free dodge on O")
 g.transform_form()
 check(!g.li and absf(g.cooldown[1]-3.96)<.01 and g.hp==68. and g.qi<71.,"restore Han cooldown")
 g.transform_form()
 check(g.cooldown[1]<3. and g.cooldown[2]>1.1 and g.inv<=0.,"restore Li cooldown")
 g.locked=true
 g.art(3)
 check(g.pending.is_empty(),"no early seal")
 g.will=99.
 g.ascend()
 check(g.apex==0. and g.will==99.,"sword cost")
 g=D.new()
 g.transform_form()
 g.delay=10.
 g.enemy=g.p+Vector3.FORWARD*19.
 g.locked=true
 g.art(0)
 check(g.pending.is_empty(),"no hit at 19m")
 g.enemy=g.p+Vector3.FORWARD*10.
 g.art(0)
 for i in 17:g.duel(.016,0,Vector3.ZERO)
 check(g.p.distance_to(g.enemy)<3. and g.life==D.MAX_HP,"close first")
 for i in 5:g.duel(.016,0,Vector3.ZERO)
 check(g.sword_hits==1 and g.life==D.MAX_HP-18.,"contact damage")
 for hz in [20,30,60,120]:
  var dt=1./hz
  for way in ["counter","protect","dodge","shatter","leave"]:
   g=D.new()
   g.transform_form()
   g.edge=3
   g.stacks=6
   g.delay=9.
   g.locked=true
   g.art(3)
   for i in roundi(1.6*hz):g.duel(dt,0,Vector3.ZERO)
   check(g.bound>2. and g.life==2796.,"lock before response")
   if way=="shatter":g.art(2)
   if way=="leave":
    g.transform_form()
    check(!g.li and g.retaliation>0. and g.bound==0.,"release while changing form")
   if way=="protect":g.zone=6.
   # On voluntary release the .62 s retaliation starts immediately. Stop before the next fan stroke.
   for i in roundi((1.2 if way=="leave" else 3.3)*hz):
    g.duel(dt,D.DASH if way=="dodge" and g.retaliation>0. and g.retaliation<.3 else 0,Vector3.RIGHT if way=="dodge" else Vector3.ZERO)
   if way=="shatter":
    check(g.rewards==1 and g.failures==0 and g.life==2560. and g.hp==100.,"dragon wins contest")
   else:
    check(g.failures==1 and g.rewards==0 and g.hp==(100. if way in ["protect","dodge"] else 87.),"repel "+way)
    check(g.bound==0. and g.pending.is_empty() and g.li==(way!="leave"),"clear formation")
  g=D.new()
  g.transform_form()
  g.will=100.
  g.locked=true
  g.ascend()
  for i in roundi(3.22*hz):g.duel(dt,D.APEX,Vector3.RIGHT)
  check(g.apex>3. and g.life==D.MAX_HP and g.hp==100. and g.will==0.,"cinematic windup")
  for i in roundi(1.1*hz):g.duel(dt,0,Vector3.ZERO)
  check(g.apex==0. and g.life==2510. and g.apex_hits==1,"one final hit")
 var a=preload("res://passage.tscn").instantiate()
 root.add_child(a)
 a.set_process(false)
 await process_frame
 a.start_route(true)
 a.g.will=100.
 a.g.enemy=a.g.p+Vector3.FORWARD*1.85
 a.tap=D.APEX
 for j in 25:a._process(.02)
 check(!a.court.yun.hero.visible and a.court.li.hero.visible and a.court.count==0,"unobstructed close-range portrait")
 for j in 57:a._process(.02)
 check(a.court.yun.hero.visible and a.court.li.hero.visible,"both return to the wide shot")
 check(a.court.combat.swarm.visible_instance_count==72 and a.court.combat.great.visible,"sword assembly")
 a.morph()
 check(a.g.waiting_swap and a.g.li,"defer change during film")
 for j in 160:a._process(.02)
 check(!a.g.li and a.realm.swords.visible_instance_count==36 and a.g.life==2510.,"resume Han and avoid duplicate impact")
 a.morph()
 a.g.edge=3
 a.g.delay=8.
 a.g.qi=100.
 a.tap=D.FROST
 for j in 52:a._process(.03)
 a.tap=D.VOLT
 for j in 28:a._process(.03)
 check(a.court.combat.serpent.root.visible and a.court.magic.pending_break,"golden jiao")
 a.morph()
 for j in 65:a._process(.03)
 check(!a.g.li and a.g.pending.is_empty() and !a.court.combat.serpent.root.visible and a.court.count==0,"no stale dragon or tiles")
 a.menu()
 check(a.realm.preface==null and !a.court.visible,"release scene")
 print("Exchange checks ",count," failed ",errors)
 a.breeze.stop()
 for player in a.pool:player.stop()
 await create_timer(.24).timeout
 a.queue_free()
 await create_timer(.2).timeout
 quit(1 if errors else 0)
