extends SceneTree
const D=preload("res://scripts/duet.gd")
const B=preload("res://scripts/battle.gd")
var app
var failed=0
var checks=0

func ok(v,tag):
 checks+=1
 if !v:
  push_error(tag)
  failed+=1

func step(keys=0,axis=Vector3.ZERO,dt=.025):
 app.g.duel(dt,keys,axis)
 app.dispatch(dt)
 app.realm.refresh(app.g,dt)

func _initialize():run.call_deferred()
func run():
 for hz in [20,30,60,120]:
  var dt=1./hz
  var g=D.new()
  var from=g.p
  g.duel(dt,D.DASH,Vector3.RIGHT)
  var blink=g.p-from-g.speed*dt
  ok(absf(blink.length()-212.)<.002 and g.locked,"Han blink, reacquire")
  for i in hz*2:g.duel(dt,D.SPRINT,Vector3.UP)
  ok(g.p.y==156. and absf(g.speed.length()-128.)<.02,"height limit")
  for i in hz*6:g.duel(dt,D.SPRINT,Vector3.RIGHT)
  ok(Vector2(g.p.x,g.p.z).length()<=480.01 and g.crossings>=1,"sky perimeter and AI")
  var hops=[]
  for e in g.events:
   if e[0]=="veil_step":hops.append(e[1].distance_to(e[2]))
  ok(hops.size()>=1 and hops.max()<=12.01 and hops.max()>6.,"Yun small steps")
  from=g.p
  g.transform_form()
  ok(g.p.distance_to(g.enemy)<17. and g.p.length()<24. and g.enemy.length()<21.,"melee set")
  g.transform_form()
  ok(g.p.distance_to(from)<.1,"return to origin")
  var base=B.new()
  from=base.p
  base.step(dt,B.DASH,Vector3.RIGHT)
  ok(absf(from.distance_to(base.p)-11.8)<.28 and base.fly_speed(true)==12. and base.fly_speed(false)==7.2 and base.lock_range()==40.,"unchanged dome")
  g=D.new()
  g.p=Vector3(410,8,0)
  g.enemy=Vector3(-411,5,0)
  g.delay=12.
  g.focus(true)
  g.duel(dt,D.SWORD,Vector3.ZERO)
  ok(g.locked and g.recall>1.5,"long lock")
  var early=false
  for i in hz*3:
   g.duel(dt,D.GATHER,Vector3.ZERO)
   if g.discharge>0:
    early=g.life==D.MAX_HP
    break
  ok(!early and g.discharge==1 and g.life==D.MAX_HP-14,"first blade hits before all blades")
  g=D.new()
  g.transform_form()
  g.locked=true
  g.edge=3
  g.stacks=6
  g.art(3)
  var parts=[]
  var loss=[]
  var actual=[]
  for j in roundi(hz*1.5):
   g.duel(dt,0,Vector3.ZERO)
   for e in g.events:
    if e[0]=="impact":
     parts.append(e[4])
     loss.append(e[3])
     actual.append(g.t)
   g.events.clear()
  ok(parts==[13,14,11] and loss==[60.,60.,134.] and g.bound>0.,"packed hits")
  for idx in 3:ok(absf(actual[idx]-D.CLAMPS[idx])<dt+.001,"time of contact")
 app=preload("res://passage.tscn").instantiate()
 root.add_child(app)
 app.set_process(false)
 await process_frame
 app.start_route()
 var a=app.g
 a.delay=42.
 var sc=app.realm
 var blades=sc.cuts
 var ring=blades.poses.duplicate(true)
 step(D.SWORD)
 ok(blades.flights.size()==1 and sc.swords.visible_instance_count==36,"one instance leaves")
 var id=blades.flights.keys()[0]
 ok(blades.poses[id][0].distance_to(ring[id][0])<.01,"launch from orbit")
 step(D.RAIN)
 ok(a.rain_queue and a.qi==100.,"queued until returned")
 for j in 16:
  if blades.flights[id].landed:break
  step()
 ok(a.life==D.MAX_HP-14 and blades.poses[id][0].distance_to(a.enemy)<.01,"move and hit on same tick")
 for j in 33:
  if blades.flights.size()==36:break
  ring=blades.poses.duplicate(true)
  step()
 ok(blades.flights.size()==36 and a.cooldown[1]>0.,"tap Q uses whole formation")
 var spread=0.
 for k in 36:spread=maxf(spread,blades.poses[k][0].distance_to(ring[k][0]))
 ok(spread<.015,"all retain slot identity")
 step(D.SWORD)
 ok(a.pending.size()==3 and a.pending[0][3]==4,"three scheduled contacts, no extra sword")
 for j in 36:
  step()
  if a.volley_index==3:break
 ok(a.life==D.MAX_HP-110 and blades.flights.size()==36,"rain impacts")
 step(D.DASH,Vector3.RIGHT)
 for j in 49:step(0,Vector3.BACK)
 ok(sc.camera.position.distance_to(a.p)<12. and sc.camera.position.length()>155. and sc.camera.far>=2000.,"camera follows in open sky")
 var biggest=0.
 for k in 36:biggest=maxf(biggest,blades.poses[k][0].distance_to(blades.cache[k]))
 ok(biggest<.001 and blades.flights.is_empty() and a.p.distance_to(a.enemy)>150.,"regroup on moving Han")
 a.cooldown[1]=0.
 for j in 46:
  step(D.GATHER)
  if a.discharge>0:break
 ok(a.discharge==1 and blades.flights.size()==36,"charged formation")
 for j in 120:step()
 ok(blades.flights.size()==0 and a.life==D.MAX_HP-284,"charged return")
 app.morph()
 var magic=app.court.magic
 a.edge=3
 a.stacks=6
 a.qi=100.
 a.delay=20.
 step(D.FROST)
 var impacts=0
 var best=[9.,9.,9.]
 var back=[0.,0.,0.]
 for j in 79:
  step()
  if magic.compression>0.:
   var index=magic.hit_axis
   var dist=magic.contact_points[12+index].distance_to(a.enemy)
   best[index]=minf(best[index],dist)
   if magic.compression<.04:back[index]=maxf(back[index],dist)
   if magic.hit_axis==impacts:impacts+=1
 print("Six tiles per hit, distance to target ",best," rebound ",back)
 ok(impacts==3 and a.bound>0. and app.court.count==18,"all eighteen tiles remain for followup")
 for k in 3:ok(best[k]<1.4 and back[k]>best[k]+.21,"collision then rebound "+str(k))
 app.menu()
 ok(!sc.preface and sc.camera.far==250. and sc.firmament.scale==Vector3.ONE and blades.flights.is_empty(),"reset arena")
 print("Sky checks ",checks," failed ",failed)
 app.breeze.stop()
 for player in app.pool:player.stop()
 await create_timer(.2).timeout
 app.queue_free()
 await create_timer(.2).timeout
 quit(1 if failed else 0)
