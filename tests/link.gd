extends SceneTree
const D=preload("res://scripts/duet.gd")
var tested=0
var failed=0
var a
func ok(b,name):
 tested+=1
 if not b:
  failed+=1
  push_error(name)
func press(k):
 for v in [true,false]:
  var e=InputEventKey.new()
  e.keycode=k
  e.physical_keycode=k
  e.pressed=v
  Input.parse_input_event(e)
  Input.flush_buffered_events()

func _initialize():run.call_deferred()
func run():
 a=preload("res://passage.tscn").instantiate()
 root.add_child(a)
 a.set_process(false)
 await process_frame
 ok(a.mode=="menu","boot")
 for actor in [a.court.li,a.court.yun]:
  ok(actor.sk.get_bone_count()==82 and actor.mixer.get_animation_list().size()==29,"rig")
  for anim in ["Raise","Fist","Seal","Fan","Grip","Crush"]:
   ok(actor.mixer.has_animation(anim),anim)
 for key in ["SlipLeft","SlipRight","BladeCatch","AdvancingPalm","CrushPalm","Thrown"]:ok(a.court.yun.mixer.has_animation(key),key)
 for key in ["Reprise","BindYield","SideSlip","DrivenBack"]:ok(a.court.li.mixer.has_animation(key),key)
 for k in ["pull13","fracture13","pressure13","sky13","roar13","nick12","chop12","bind12","palm12","break12","fall12","gong","silks","punch","grasp","chime","stone","mirror"]:
  ok(a.sounds[k].stereo,k)
 for key in [KEY_K,KEY_P,KEY_B,KEY_J]:
  press(key)
  ok(a.mode=="menu" and !a.guided,"retired shortcut")
 for pt in [Vector2(153,520),Vector2(442,453),Vector2(442,522)]:
  var e=InputEventMouseButton.new()
  e.position=pt
  e.button_index=MOUSE_BUTTON_LEFT
  e.pressed=true
  a._input(e)
  ok(a.mode=="menu","removed buttons")
 a.bridge()
 a.film(2)
 ok(a.mode=="menu","no direct entry")
 press(KEY_ENTER)
 ok(a.mode=="film" and (!a.movie.visible if a.story_card else a.movie.is_playing()),"intro")
 press(KEY_ESCAPE)
 ok(a.hold and a.movie.paused,"pause")
 var frozen=a.timer
 a._process(.04)
 ok(a.timer==frozen,"story pause holds clock")
 press(KEY_ESCAPE)
 ok(a.movie_id==0 and a.FILMS[0]=="interruption","Dong and Han")
 if !a.story_card:ok(a.movie.stream.resource_path.ends_with("interruption.ogv"),"intro file")
 a.timer=a.CARD_TIME-.1 if a.story_card else 25.
 a._process(.04)
 ok(a.mode=="film" and a.movie_id==0,"no early cut")
 press(KEY_SPACE)
 ok(a.mode=="choice" and !a.realm.visible and !a.movie.is_playing(),"freeze on violet eyes")
 press(KEY_1)
 press(KEY_ENTER)
 press(KEY_SPACE)
 press(KEY_F)
 ok(a.mode=="mind" and !a.yun_cleared and !a.seals and a.backlash>0.,"mind cannot be skipped")
 for count in 3:
  for frame in 50:
   if a.sync_ratio()>=.64:break
   a._process(.04)
  press(KEY_F)
  ok(a.seals==count+1,"timed defense")
 ok(a.yun_cleared,"pass")
 for j in range(1,4):
  ok(a.mode=="film" and a.movie_id==j and (!a.movie.visible if a.story_card else a.movie.is_playing()),"story "+str(j))
  ok(a.FILMS[j]==["","mediation","enterfield","redfoe"][j],"order")
  if !a.story_card:ok(a.movie.stream.resource_path.ends_with(a.FILMS[j]+".ogv"),"movie file")
  press(KEY_O)
  ok(a.mode=="film" and !a.g.li,"no morph during film")
  if j==1:
   a.timer=a.CARD_TIME-.1 if a.story_card else 45.
   a._process(.04)
   ok(a.mode=="film" and a.movie_id==1,"mediation uninterrupted")
  if j==2:
   if a.story_card:a.timer=a.CARD_TIME-.01
   else:a.after_clip()
   a._process(.04)
  else:press(KEY_ENTER)
 ok(a.mode=="clip" and a.clip==0 and a.realm.preface==null,"link")
 press(KEY_ENTER)
 ok(a.mode=="fight" and a.g.hp==100 and a.g.qi==100 and a.realm.swords.visible_instance_count==36,"base controls")
 press(KEY_ESCAPE)
 press(KEY_BACKSPACE)
 press(KEY_ENTER)
 press(KEY_SPACE)
 press(KEY_2)
 ok(a.mode=="duel" and !a.g.li and a.realm.preface!=null,"duel Han")
 press(KEY_R)
 a._process(.04)
 ok(a.g.hp==90 and a.g.frost_time>0.,"Han's flower")
 press(KEY_O)
 a._process(.04)
 ok(a.g.li and a.realm.hero==a.court.li.hero and a.g.hp==90 and a.g.frost_penalty>0. and a.realm.swords.visible_instance_count==0,"morph")
 for j in 25:a._process(.04)
 ok(a.g.life==1525 and a.court.backdrop.night.visible and not a.court.backdrop.hall.visible,"preserve homing")
 press(KEY_O)
 a._process(.04)
 ok(!a.g.li and a.g.cooldown[3]>4. and a.realm.swords.visible_instance_count==36 and a.court.backdrop.hall.visible,"back to Han without resetting ice")
 press(KEY_O)
 a._process(.04)
 ok(a.g.li and a.g.hp==90 and a.g.edge==0,"return to Li")
 press(KEY_Q)
 a._process(.04)
 ok(a.g.zone==0. and a.g.scores[1]==0,"no wheel before swordplay")
 for i in 3:
  a.tap=D.SWORD
  for j in (24 if i==2 else 16):a._process(.04)
 ok(a.g.edge==3 and a.g.sword_hits==3,"three sword strikes")
 press(KEY_Q)
 a._process(.04)
 ok(a.g.zone>0 and a.g.scores[1]==1,"Q wheel")
 a.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
 ok(a.hold,"blur")
 press(KEY_ESCAPE)
 press(KEY_J)
 ok(!a.guided,"duel cannot autoplay")
 a.guided=true
 for i in 1950:
  if a.mode!="duel":break
  a._process(.05)
 ok(a.mode=="outcome" and a.verdict=="击杀云露","won")
 for j in 185:a._process(.05)
 ok(a.mode=="outcome" and !a.realm.visible and !a.movie.is_playing() and a.yun_cleared,"victory awaits player")
 press(KEY_R)
 ok(a.mode=="duel" and a.g.li and !a.guided and a.g.hp==100,"retry Li")
 for j in 1650:
  if a.mode=="outcome":break
  a._process(.05)
 ok(a.mode=="outcome" and a.verdict=="生死道消" and a.g.phase==D.LOST,"death")
 for j in 140:a._process(.05)
 ok(a.mode=="outcome" and !a.realm.visible and !a.yun_cleared,"death blocks progress")
 press(KEY_ENTER)
 ok(a.mode=="choice" and a.realm.preface==null and !a.guided,"choose again")
 press(KEY_RIGHT)
 press(KEY_ENTER)
 ok(a.mode=="duel" and !a.g.li and a.realm.hero==a.realm.formal.hero,"Han default")
 a.g.life=10
 a.g.hurt(0,50,0)
 for j in 45:a._process(.04)
 ok(a.mode=="outcome" and a.verdict=="击杀云露" and !a.g.li,"Han victory")
 press(KEY_ENTER)
 ok(a.mode=="film" and a.movie_id==2 and a.yun_cleared,"duel victory unlocks march")
 for j in 2:press(KEY_ENTER)
 ok(a.mode=="clip" and a.realm.preface==null and !a.court.visible,"restore")
 press(KEY_ENTER)
 ok(a.mode=="fight" and a.g.hp==100. and not a.g.frost_penalty and a.realm.hero==a.realm.formal.hero,"fresh boss")
 a.menu()
 press(KEY_B)
 ok(a.mode=="menu" and !a.yun_cleared,"gate resets on leaving")
 print("Passage controls ",tested," failed ",failed)
 a.breeze.stop()
 for player in a.pool:player.stop()
 await create_timer(.24).timeout
 a.queue_free()
 await create_timer(.21).timeout
 quit(1 if failed else 0)
