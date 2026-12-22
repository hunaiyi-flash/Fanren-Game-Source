extends SceneTree
const Demo=preload("res://trial.tscn")
const B=preload("res://scripts/battle.gd")
var app
var checks=0
var errors=0
func check(ok,tag):
 checks+=1
 if not ok:
  push_error(tag)
  errors+=1
func key(k,pressed=true):
 var ev=InputEventKey.new()
 ev.pressed=pressed
 ev.keycode=k
 ev.physical_keycode=k
 Input.parse_input_event(ev)
 Input.flush_buffered_events()
func tap(k):
 key(k)
 key(k,false)
func mouse(k,pressed):
 var e=InputEventMouseButton.new()
 e.position=root.get_final_transform()*Vector2(220,446)
 e.button_index=k
 e.pressed=pressed
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func _initialize(): run.call_deferred()
func run():
 app=Demo.instantiate()
 root.add_child(app)
 app.set_process(false)
 await process_frame
 print("headless window ",root.size," transform ",root.get_final_transform())
 check(app.mode=="menu","boot")
 mouse(MOUSE_BUTTON_LEFT,true)
 mouse(MOUSE_BUTTON_LEFT,false)
 print("after click ",app.mode)
 check(app.mode=="clip" and (not app.movie.visible if app.story_card else app.movie.is_playing()),"click start")
 # All subsequent inputs run in the same instance.
 tap(KEY_ESCAPE)
 check(app.hold and app.movie.paused,"pause video")
 tap(KEY_ESCAPE)
 tap(KEY_ENTER)
 check(app.mode=="fight" and !app.guided and app.realm.visible,"skip intro")
 var g=app.g
 tap(KEY_H)
 check(app.realm.armored and app.realm.hero.visible and not app.realm.formal.hero.visible,"armour")
 tap(KEY_H)
 check(!app.realm.armored and app.realm.hero.visible and not app.realm.battle_gear.hero.visible,"formal outfit")
 key(KEY_W)
 app.fight(.04)
 key(KEY_W,false)
 check(g.p.z<10,"W")
 key(KEY_SPACE)
 app.fight(.04)
 key(KEY_SPACE,false)
 check(g.p.y>0,"ascend")
 key(KEY_CTRL)
 app.fight(.04)
 app.fight(.04)
 key(KEY_CTRL,false)
 check(g.speed.y<0,"descend")
 mouse(MOUSE_BUTTON_LEFT,true)
 app.fight(.04)
 mouse(MOUSE_BUTTON_LEFT,false)
 check(g.cooldown[0]>0,"left sword")
 tap(KEY_Q)
 app.fight(.04)
 check(g.rain_queue and g.cooldown[1]==0,"Q waits for the actual ring")
 for i in 22:
  if g.cooldown[1]>0.:break
  app.fight(.04)
 check(g.cooldown[1]>0,"rain")
 tap(KEY_R)
 app.fight(.04)
 check(g.frost_time>0 and g.hp==90,"instant homing ice flower")
 for i in 30:
  if g.chilled>0: break
  app.fight(.04)
 check(g.chilled>0 and g.life<B.MAX_HP*.5,"ice")
 mouse(MOUSE_BUTTON_RIGHT,true)
 app.fight(.04)
 mouse(MOUSE_BUTTON_RIGHT,false)
 check(g.stun>0 and !g.chilled,"thunder")
 tap(KEY_E)
 app.fight(.04)
 check(g.inv>0 and g.cooldown[4]>0,"dash")
 for i in 5: app.fight(.04)
 check(app.realm.wings.open>.75,"dash feathers")
 g.auto_aim=false
 tap(KEY_F)
 check(g.auto_aim,"track")
 tap(KEY_TAB)
 check(app.hold,"help")
 tap(KEY_TAB)
 tap(KEY_J)
 check(!app.guided,"no autoplay")
 tap(KEY_J)
 check(not app.guided,"take over")
 app.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
 check(app.hold,"focus loss")
 tap(KEY_ESCAPE)
 # Set up the final hit only. The continuous combat run is tested in check.gd.
 for i in 36:
  if g.rain_return<=0.:break
  app.fight(.04)
 check(g.rain_return==0. and app.realm.cuts.flights.is_empty(),"rain returned before the killing stroke")
 g.life=1
 g.cooldown.fill(0.)
 tap(KEY_F)
 mouse(MOUSE_BUTTON_LEFT,true)
 app.fight(.04)
 mouse(MOUSE_BUTTON_LEFT,false)
 for i in 39:
  if app.mode=="fight": app.fight(.04)
 check(app.mode=="clip" and app.clip==1,"burst video")
 tap(KEY_ENTER)
 check(app.mode=="probe","probe")
 tap(KEY_ENTER)
 check(app.mode=="fight" and g.phase==B.SEARCH,"search")
 key(KEY_V)
 tap(KEY_F)
 for i in 35: app.fight(.04)
 key(KEY_V,false)
 check(g.ready,"eye")
 key(KEY_W)
 for i in 100:
  app.fight(.04)
  if g.p.distance_to(g.target())<6: break
 key(KEY_W,false)
 tap(KEY_G)
 app.fight(.04)
 check(g.phase==B.GAP,"pierce")
 tap(KEY_E)
 app.fight(.04)
 check(g.phase==B.WON,"escape")
 tap(KEY_ENTER)
 check(app.g.phase==B.DUEL and app.g.hp==100,"replay")
 key(KEY_Q)
 for i in 24: app.fight(.04)
 key(KEY_Q,false)
 check(app.g.discharge==1 and app.g.volley>0.,"physical Q hold")
 tap(KEY_ESCAPE)
 tap(KEY_BACKSPACE)
 check(app.mode=="menu","return")
 print("Control checks ",checks," failed ",errors)
 app.queue_free()
 await create_timer(.4).timeout
 quit(1 if errors else 0)
