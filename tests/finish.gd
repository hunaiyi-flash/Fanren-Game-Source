extends SceneTree
var count=0
var failed=0
func check(ok,label):
 count+=1
 if not ok:
  failed+=1
  push_error(label)
func _initialize():run.call_deferred()
func run():
 var game=preload("res://trial.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.gallery()
 var study=game.realm.study
 study.slow=1.
 var realm=game.realm
 for a in [realm.formal,realm.battle_gear]:
  var mesh=a.sk.get_node("Silhouette").mesh
  var arrays=mesh.surface_get_arrays(0)
  var size=arrays[Mesh.ARRAY_VERTEX].size()
  check(arrays[Mesh.ARRAY_TEX_UV2].size()==size,"model-space garment UVs")
  var good=arrays[Mesh.ARRAY_TANGENT].size()==size*4
  var ts=arrays[Mesh.ARRAY_TANGENT]
  for i in range(0,ts.size(),4):
   if absf(Vector3(ts[i],ts[i+1],ts[i+2]).length()-1.)>.005:good=false
  check(good,"growth tangents")
  for key in ["groom","weave","mesh_links"]:
   var texture=a.silk.get_shader_parameter(key)
   check(texture!=null and texture.get_image().has_mipmaps(),key)
 for key in ["satin","pressure"]:
  check(game.sounds[key].stereo and game.sounds[key].get_length()>.65,"audio "+key)
 for hz in [20,30,60,120]:
  study.choose(game,1)
  var burst=0
  var sleeve=0
  var strongest=0.
  var extreme=0.
  var t_peak=0.
  var max_strips=0
  var dt=1./hz
  for step in int(1.935*hz):
   study.update(game,dt)
   var a=realm.tailor
   if a.rustle:sleeve+=1
   if a.hit_air:burst+=1
   if a.push>strongest:
    strongest=a.push
    t_peak=study.elapsed
   if a.hit_air:
    var tip=a.finger
    study.frozen=true
    study.update(game,dt)
    check(!a.rustle and !a.hit_air and a.finger.distance_to(tip)<.0002,"freeze")
    realm.change_attire()
    study.update(game,dt)
    check(!realm.tailor.hit_air and !realm.tailor.rustle and realm.tailor.finger.distance_to(tip)<.003,"switch")
    study.frozen=false
   extreme=maxf(extreme,a.motion.length())
   max_strips=maxi(max_strips,realm.cuts.flow.strips)
  print("Release ",hz,"Hz peak at ",t_peak,"s, inertia ",extreme," strips ",max_strips)
  check(sleeve==1 and burst==1,"one sound per movement")
  check(strongest>.84 and t_peak>=1.175 and t_peak<1.32,"impulse timing")
  check(extreme>.014 and extreme<=.221,"spring stable")
  check(max_strips>=36 and max_strips<120,"bounded trails")
  check(realm.cuts.flow.batch.get_surface_count()==0,"no stale geometry")
 study.choose(game,5)
 var speed=[]
 for frame in 135:
  study.update(game,1./60.)
  speed.append(realm.tailor.action)
 check("CutRight" in speed and "CutLeft" in speed and "Cleave" in speed,"chained attacks")
 study.choose(game,4)
 for frame in 29:study.update(game,1./60.)
 check(realm.cuts.flow.strips>0,"lightning present")
 study.fx=false
 study.update(game,1./60.)
 check(realm.cuts.flow.strips==0 and realm.tailor.silk.get_shader_parameter("fire")==0.,"suppress spell layers")
 var flow=realm.cuts.flow
 flow.start(realm)
 flow.arc(flow.eye+flow.view,flow.eye+flow.view*2.,Vector3.RIGHT,.3,Color.WHITE,1.)
 flow.end()
 check(!flow.populated and flow.batch.get_surface_count()==0,"fully clipped trail leaves no surface")
 print("Material, movement & FX checks ",count," failed ",failed)
 game.queue_free()
 await create_timer(.37).timeout
 quit(1 if failed else 0)
