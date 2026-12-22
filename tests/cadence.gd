extends SceneTree
func _initialize(): run.call_deferred()
func run():
 var a=preload("res://trial.tscn").instantiate()
 root.add_child(a)
 a.mode="fight"
 a.realm.show()
 a.g.focus(true)
 a.guided=true
 a.set_process(false)
 var start=0
 var highest=0
 var slow=0
 var warm=70
 var dt=1./60
 var frames=0
 for i in 1500:
  await process_frame
  if i==warm:start=Time.get_ticks_msec()
  dt=clampf(root.get_process_delta_time(),.008,.05)
  if i>warm:
   frames+=1
   if dt>.03333:slow+=1
  a.fight(dt)
  a.hud.queue_redraw()
  highest=maxi(highest,a.realm.cuts.flow.strips)
  if a.g.t>13.1:break
 print("Duel FPS ",1000.*frames/(Time.get_ticks_msec()-start)," frames ",frames," steps >33ms ",slow," most trails ",highest)
 a.queue_free()
 await create_timer(.32).timeout
 quit()
