extends SceneTree
var total=0
var errors=0
var game
func check(ok,label):
 total+=1
 if not ok:
  push_error(label)
  errors+=1
func press(key):
 var e=InputEventKey.new()
 e.pressed=true
 e.keycode=key
 game._input(e)

func inspect(a):
 var geom=a.sk.get_node("Silhouette")
 check(a.sk.get_bone_count()==82,"skeleton size")
 check(a.mixer.get_animation_list().size()==14,"clip count")
 var bind=geom.skin.get_bind_count()
 check(bind==82,"binds")
 var arrays=geom.mesh.surface_get_arrays(0)
 var weights=arrays[Mesh.ARRAY_WEIGHTS]
 var ids=arrays[Mesh.ARRAY_BONES]
 var count=arrays[Mesh.ARRAY_VERTEX].size()
 check(count>30000 and count<65000 and weights.size()==count*4,"vertex budget and weights")
 var mixes=0
 var used={}
 var valid=true
 for i in count:
  var sum=0.
  for l in 4:
   var w=weights[4*i+l]
   if w>.001: used[ids[4*i+l]]=true
   if w<0 or w>1.001 or ids[4*i+l]>=bind: valid=false
   sum+=w
  if absf(sum-1.)>.00025:valid=false
  if weights[4*i+1]>.01:mixes+=1
 check(valid and mixes>3500 and used.size()>=79,"normalized weights / coverage")
 print(a.hero.name," vertices ",count," blended ",mixes," used ",used.size())
 for name in a.mixer.get_animation_list():
  var anim=a.mixer.get_animation(name)
  var sound=anim.length>.3 and anim.get_track_count()==81
  for i in anim.get_track_count():
   for j in anim.track_get_key_count(i):
    var q=anim.track_get_key_value(i,j)
    if !q.is_finite() or absf(q.length()-1.)>.001:sound=false
  check(sound,"broken clip "+name)
 a.reset()
func _initialize():run.call_deferred()
func run():
 game=preload("res://trial.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 var stage=game.realm
 inspect(stage.formal)
 inspect(stage.battle_gear)
 press(KEY_P)
 check(game.mode=="menu","no gallery key")
 game.gallery()
 var panel=stage.study
 check(game.mode=="study" and stage.visible,"gallery")
 press(KEY_RIGHT)
 check(panel.index==1,"gesture selection")
 var a=stage.tailor
 var before=a.joint("D12R")
 var hair=a.joint("Hair5")
 panel.slow=1.
 for i in 60: panel.update(game,1./60)
 check(a.action=="Gather" and a.energy>.93,"gather timing")
 check(a.finger.distance_to(before)>.48,"right hand rises")
 check(a.joint("Hair5").distance_to(hair)>.057,"hair follows turn")
 check(a.sk.get_bone_pose_rotation(a.bones.D31R).get_angle()>1. and a.sk.get_bone_pose_rotation(a.bones.D11R).get_angle()<.13,"sword seal")
 check(a.finger.distance_to(a.joint("D12R"))<.026,"light attachment")
 check(a.finger.distance_to(a.other)>.065,"separate hands")
 press(KEY_SPACE)
 var held=a.finger
 panel.update(game,.05)
 check(held.distance_to(a.finger)<.0001,"still pose")
 press(KEY_H)
 panel.update(game,0.)
 check(stage.armored and stage.tailor.action=="Gather" and stage.tailor.finger.distance_to(held)<.006,"costume switch preserves pose")
 press(KEY_SPACE)
 for i in 16: panel.update(game,1./60)
 check(stage.tailor.action=="Release" and stage.tailor.finger.distance_to(held)>.365,"volley")
 press(KEY_X)
 panel.update(game,.016)
 check(!panel.fx and stage.flare_count==0 and stage.swords.visible_instance_count==0,"clean FX")
 press(KEY_TAB)
 check(panel.clean,"clean UI")
 press(KEY_T)
 check(panel.slow<.5,"time scale")
 press(KEY_X)
 for i in 7:
  panel.choose(game,i)
  panel.slow=1.
  for frame in 35:panel.update(game,.016)
  check(stage.tailor.finger.is_finite() and stage.tailor.wrist.is_finite() and stage.camera.transform.is_finite(),"finite pose "+str(i))
 press(KEY_ESCAPE)
 check(stage.study==null and game.mode=="menu" and stage.swords.visible_instance_count==36,"return")
 print("Rig and study checks ",total," failed ",errors)
 game.queue_free()
 await create_timer(.35).timeout
 quit(1 if errors else 0)
