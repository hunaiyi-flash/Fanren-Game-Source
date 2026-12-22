extends SceneTree
const Duel=preload("res://scripts/duet.gd")
# Dummy rendering has no MultiMesh readback. Capture the same transform inputs there.
class TracedLock extends "res://scripts/mandate.gd":
 var positions=PackedVector3Array()
 func _init():positions.resize(18)
 func place(court,p,b,size):
  positions[court.count]=p
  super.place(court,p,b,size)

func distance_sum(c,target):
 var total=0.
 for k in 18:
  var p=c.magic.positions[k] if c.magic is TracedLock else c.blocks.get_instance_transform(k).origin
  total+=p.distance_to(target)
 return total

var checks=0
var errors=0
var game
func _initialize():run.call_deferred()
func expect(ok,label):
 checks+=1
 if !ok:
  errors+=1
  push_error(label)
func step(n,dt=.01666667):
 for i in n:game._process(dt)
func run():
 game=preload("res://passage.tscn").instantiate()
 if DisplayServer.get_name()=="headless":game.court.magic=TracedLock.new()
 root.add_child(game)
 game.set_process(false)
 await process_frame
 var c=game.court
 var m=c.magic
 expect(m.slots.size()==18,"eighteen slots")
 for i in m.slots.size():
  var s=m.slots[i]
  expect(abs(s[1].determinant()-1.)<.001,"right handed brick")
  for j in i:
   if m.slots[j][0].distance_to(s[0])<.02:expect(false,"duplicate")
 for name in ["clasp","splinter","blossom"]:
  expect(game.sounds[name].stereo and game.sounds[name].get_length()>1.4,name)
 game.inspect_cast(0)
 for name in ["Raise","Seal","Crush","SweepLeft","Fist"]:
  var anim=c.li.mixer.get_animation(name)
  expect(anim and anim.length>.4,name)
 c.li.play("Raise",0.)
 step(18)
 expect(c.li.other.y>c.li.finger.y+.106,"upper finger and lower palm")
 expect(c.li.finger.distance_to(c.li.other)<.40,"hands meet")
 step(16)
 expect(c.li.finger.distance_to(c.li.other)>1.17,"open arms")
 game.menu()
 for hz in [20,60,120]:
  game.start_route(true)
  var g=game.g
  g.delay=6.
  var dt=1./hz
  g.stacks=6
  g.edge=3
  game.tap=Duel.FROST
  step(roundi(.965*hz),dt)
  expect(m.close_time>.90 and c.count==18,"initial fan")
  var start_distance=distance_sum(c,g.enemy)
  step(roundi(.55*hz),dt)
  var end_distance=distance_sum(c,g.enemy)
  print(hz," Hz distance sums ",start_distance," -> ",end_distance)
  expect(start_distance>end_distance*1.55 and end_distance>15.,"collapse")
  expect(g.bound>2.1 and m.close_time<0. and g.life==2796.,"impact")
  expect(c.count==18 and game.realm.camera.fov<49. and c.yun.action=="Ward","camera")
  game.tap=Duel.VOLT
  step(roundi(.29*hz),dt)
  expect(m.pending_break and c.count==18,"preserve until contact")
  step(roundi(1.41*hz),dt)
  expect(m.shatter>=0. and g.life==2560.,"shatter after punch")
  step(hz,dt)
  expect(m.shatter<0. and c.count==0,"fragments cleared")
  game.menu()
  expect(!c.visible and game.realm.preface==null and m.close_time<0.,"return")
 for kind in 4:
  game.start_route(true)
  game.g.delay=.01
  game.g.attack=kind
  step(37)
  expect(c.yun.action==["Fan","Siphon","Reject","Grip"][kind] and m.used>=2,"telegraph")
  step(49)
  expect(game.g.attack==kind+1 and game.g.hp<100. and m.used>=2,"wave")
  game.menu()
 var g=Duel.new()
 g.transform_form()
 g.edge=3
 g.delay=6.
 g.locked=true
 g.duel(.02,Duel.SWORD,Vector3.ZERO)
 for j in 8:g.duel(.02,0,Vector3.ZERO)
 g.duel(.02,Duel.FROST,Vector3.ZERO)
 for j in 17:g.duel(.02,0,Vector3.ZERO)
 expect(g.scores==[1,0,0,1],"store the short R press while throwing")
 for k in 100:
  if g.action_time<=.02:break
  g.duel(.02,0,Vector3.ZERO)
 g.duel(.02,Duel.VOLT,Vector3.ZERO)
 for j in 15:g.duel(.02,0,Vector3.ZERO)
 expect(g.scores[2]==1 and g.pending[-1][2]==236.,"queued punch gets the bind bonus")
 print("Flower field checks ",checks," failed ",errors)
 game.breeze.stop()
 for player in game.pool:player.stop()
 await create_timer(.26).timeout
 game.queue_free()
 await create_timer(.2).timeout
 quit(1 if errors else 0)
