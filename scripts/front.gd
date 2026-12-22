extends "res://scripts/trial.gd"
const Duel=preload("res://scripts/duet.gd")
const Court=preload("res://scripts/petals.gd")
const DuelPanel=preload("res://scripts/scroll.gd")
const FILMS=["interruption","mediation","enterfield","redfoe"]
const TAGS=["第 204 集    ·    天一城","第 204 集    ·    神识交锋","第 205 集    ·    十人入阵","第 205 集    ·    黑袍现身"]
const SECONDS=[171.72,105.84,38.32,11.12]
const SUITE=["film","choice","duel","outcome","portrait","mind"]
var court=Court.new()
var movie_id=-1
var verdict=""
var choice=0
var yun_cleared=false
var seals=0
var backlash=0.
var cycle=0.
const SYNC=[1.98,1.72,1.54]
func sync_ratio():
 return cycle/SYNC[mini(2,seals)]

func repel():
 if mode!="mind" or hold or backlash>0.:return
 if absf(sync_ratio()-.68)>.14:
  backlash=.43
  sound("mirror")
 else:
  sound("chime")
  seals+=1
  if seals==3:
   yun_cleared=true
   film(1)
 cycle=0.
var side_time=0.
var look_intent=Vector2.ZERO
var branch="mind" if OS.get_cmdline_user_args().has("--sense") else ("han" if OS.get_cmdline_user_args().has("--han") else "li")
var audit_loss=OS.get_cmdline_user_args().has("--lose")
var audit_short=OS.get_cmdline_user_args().has("--short")
var old_zoom=4.88
var film_queue=false
var clean=false
var frozen=false

func _ready():
 hud.free()
 hud=DuelPanel.new()
 super._ready()
 realm.add_child(court)
 court.build(realm)
 for k in ["rain16","lock16"]:sounds[k]=load("res://art/"+k+".wav")
 for k in ["gong","silks","punch","grasp","chime","stone","mirror","clasp","splinter","blossom","jiao","heavens","gathering","nick12","chop12","bind12","palm12","break12","fall12","pull13","fracture13","pressure13","roar13","sky13"]:
  sounds[k]=load("res://art/"+k+".wav")
 if audit:print("Prelude route ",branch)

func menu():
 if realm.preface:
  court.leave(realm)
  realm.zoom=old_zoom
 yun_cleared=false
 guided=false
 clean=false
 frozen=false
 film_queue=false
 movie_id=-1
 side_time=0.
 super.menu()

func cursor():
 super.cursor()
 if mode=="duel" and not guided and not audit and !hold:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func start_demo(yes):
 yun_cleared=false
 guided=yes and audit
 reset_world()
 old_zoom=realm.zoom
 verdict=""
 side_time=0.
 g=Duel.new()
 film(0)

func film(i):
 if i>0 and !yun_cleared:return
 movie_id=i
 story_card=false
 film_queue=false
 mode="film"
 realm.hide()
 timer=0.
 cursor()
 var path="res://art/"+FILMS[i]+".ogv"
 if ResourceLoader.exists(path):
  movie.stream=load(path)
  if movie.stream:
   movie.paused=false
   movie.show()
   movie.play()
   return
 story_card=true
 movie.hide()

func after_clip():
 if mode=="film":film_queue=true
 else:super.after_clip()

func next_film():
 if mode!="film":return
 if audit:print("Clip end ",FILMS[movie_id]," at ",movie.stream_position," elapsed ",timer)
 film_queue=false
 movie.stop()
 movie.hide()
 movie.paused=false
 if movie_id==0:landing()
 elif movie_id+1<FILMS.size():film(movie_id+1)
 else:bridge()

func landing():
 yun_cleared=false
 movie.stop()
 movie.hide()
 movie.paused=false
 film_queue=false
 realm.hide()
 if realm.preface:
  court.leave(realm)
  realm.zoom=old_zoom
 reset_world()
 g=Duel.new()
 choice=0
 mode="choice"
 cursor()

func pick(i):
 if mode!="choice":return
 choice=i
 if i==0:
  seals=0
  cycle=0.
  backlash=0.
  mode="mind"
  sound("silks")
 else:start_route()

func start_route(as_li=false):
 look_intent=Vector2.ZERO
 yun_cleared=false
 reset_world()
 side_time=0.
 g=Duel.new()
 court.enter(realm)
 mode="duel"
 court.mode=mode
 g.locked=true
 realm.zoom=4.88
 realm.show()
 if as_li:morph()
 realm.refresh(g,0.)
 cursor()
 if audit:print("Prelude start ",mode," form ",g.li)

func morph():
 if mode!="duel" or g.phase!=B.DUEL:return
 if not g.transform_form():return
 tap=0
 if g.li:court.swap(realm)
 else:court.restore_han(realm)
 if audit:print("FORM LI @ " if g.li else "FORM HAN @ ",g.t," hp ",g.hp," qi ",g.qi)

func bridge():
 if not yun_cleared or mode!="film" or movie_id!=3:return
 if realm.preface:court.leave(realm)
 realm.zoom=old_zoom
 movie_id=-1
 reset_world()
 if audit:print("REJOIN 205 ",branch)
 super.start_demo(guided)

func result():
 mode="outcome"
 court.mode=mode
 timer=0.
 var ok=g.phase==B.BURST and g.life<=0.
 yun_cleared=ok
 verdict="击杀云露" if ok else "生死道消"
 realm.hide()
 cursor()
 for player in pool:player.stop()
 sound("gong" if ok else "strike")
 if audit:print("Prelude ",verdict," duration ",g.duration," life ",g.life," hp ",g.hp," casts ",g.scores," sword hits ",g.sword_hits," apex ",g.apex_hits," breaks ",g.rewards," rebounds ",g.failures," parries ",g.parries," evaded/guarded ",g.answered," landed ",g.counter_hits," return thrusts ",g.returns," escapes ",g.escapes," slams ",g.slams)

func inspect_cast(i):
 if not OS.has_feature("editor"):return
 if mode!="portrait":
  reset_world()
  guided=false
  old_zoom=realm.zoom
  mode="portrait"
  realm.show()
  cursor()
 g=Duel.new()
 g.showpiece=true
 court.enter(realm)
 court.mode=mode
 g.li=true
 g.form_age=4.
 court.swap(realm)
 court.inspect=posmod(i,2)
 court.orbit=PI-.43
 court.height=.28
 court.range_m=2.51
 court.li.reset()
 court.yun.reset()
 realm.refresh(g,0.)

func _input(e):
 var key=e is InputEventKey and e.pressed and !e.echo
 var k=e.keycode if key else 0
 var confirm=k in [KEY_ENTER,KEY_KP_ENTER]
 var click=e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
 if mode not in SUITE or k in [KEY_M,KEY_F11]:
  super._input(e)
  return
 if mode=="outcome" and k==KEY_ESCAPE:
  menu()
  return
 if k in [KEY_ESCAPE,KEY_TAB] and mode not in ["portrait","outcome"]:
  pause_game(!hold)
  return
 if hold:
  if k==KEY_BACKSPACE:menu()
  return
 if mode=="mind":
  if k==KEY_F or click:repel()
  return
 if mode=="film":
  if k==KEY_SPACE or confirm or click:next_film()
  return
 if mode=="choice":
  if e is InputEventMouseMotion:
   for j in 2:
    if DuelPanel.CARDS[j].has_point(e.position):choice=j
  if k in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:choice=1-choice
  if k in [KEY_1,KEY_2]:pick(0 if k==KEY_1 else 1)
  elif confirm:pick(choice)
  elif click:
   for j in 2:
    if DuelPanel.CARDS[j].has_point(e.position):pick(j)
  return
 if mode=="outcome":
  if timer<.45:return
  if confirm or click:
   guided=false
   if yun_cleared:film(2)
   else:landing()
  elif k==KEY_R:
   guided=false
   start_route(g.li)
  elif k==KEY_BACKSPACE:menu()
  return
 if k==KEY_O:
  guided=false
  morph()
  cursor()
  return
 if k==KEY_H:return
 if mode=="duel":
  if k==KEY_C:
   g.toggle_flight()
   sound("wing" if g.deployed else "satin")
   return
  if e is InputEventKey:
   if k==KEY_T and g.li:tap|=Duel.APEX
   if k==KEY_R:tap|=B.FROST
   if k==KEY_E:tap|=B.DASH
   if k==KEY_Q:tap|=B.RAIN
  if k==KEY_F:
   look_intent=Vector2.ZERO
   g.auto_aim=true
   g.hard_aim=false
   g.focus(true)
   grace=.12
  if e is InputEventMouseButton:
   if e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
    look_intent=Vector2.ZERO
    hold_start=Time.get_ticks_msec()
    tap|=B.SWORD
   if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:tap|=B.VOLT
   if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
    realm.zoom=clampf(realm.zoom+(-.4 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .4),3.1,9.6)
  if e is InputEventMouseMotion:
   if g.hard_aim:return
   g.auto_aim=false
   super._input(e)

func human():
 var inputs=super.human()
 if mode=="duel":
  inputs[0]&=~B.SPRINT
  inputs[1].y=down(KEY_SPACE)-int(Input.is_key_pressed(KEY_SHIFT) or down(KEY_SHIFT) or Input.is_key_pressed(KEY_CTRL) or down(KEY_X))
 return inputs

func contact_sound(key,index):
 sound(key)
 var track=pool[posmod(voice-1,pool.size())]
 track.pitch_scale=[1.19,.99,.79][index]
 track.volume_db=[-9.,-7.,-4.7][index]

func dispatch(dt):
 for ev in g.events:
  realm.event(ev)
  var k=ev[0]
  if k=="impact":
   hud.numbers.append([ev[2],ev[3],0.,(g.chain%3)*38])
   if ev[4] in [4,7] and ev.size()>5:
    hud.numbers[-1][3]=ev[5]*38.
    contact_sound("rain16",ev[5])
    freeze=[.026,.041,.089][ev[5]]
    if ev[5]==2:sound("cleave")
    continue
   if ev[4] in [13,14,11]:
    var axis=[13,14,11].find(ev[4])
    hud.numbers[-1][3]=axis*38.
    contact_sound("lock16",axis)
   if ev[4]==8:continue
   if ev[4]==12:sound("fall12")
   elif ev[4] in [13,14]:sound("nick12" if ev[4]==13 else "chop12")
   elif ev[4]==11:sound("clasp")
   elif ev[4]==10 and ev[3]>200:sound("splinter")
   else:sound("stone" if ev[4]>=8 else "hit")
   freeze=.143 if ev[4]==11 else (.067 if ev[4] in [13,14] else (.073 if ev[3]>=100 else .019))
  elif k=="steel":sound(["blade","sweep","lance","lance"][ev[4]])
  elif k=="edge":
   sound(["nick12","chop12","chop12","break12"][ev[3]])
   freeze=[.048,.063,.096,.116][ev[3]]
  elif k=="parry":
   sound("bind12")
   sound("pressure13")
   freeze=.123
  elif k=="rip":sound("palm12")
  elif k=="ensnare":sound("pull13")
  elif k in ["crush","sever"]:
   sound("fracture13")
   freeze=.097 if k=="crush" else .046
  elif k in ["miss","catch"]:continue
  elif k in ["reject","repulse"]:sound({"reject":"mirror","repulse":"blossom"}[k])
  elif k=="ascend":
   sound("gathering")
   sound("sky13")
  elif k=="sunder":sound("heavens")
  elif k=="fist":
   sound("roar13")
   sound("punch")
  elif k=="veil_step":sound("mirror")
  elif k=="blade":sound(["blade","sweep","lance"][ev[4]])
  elif k=="dash":sound("wing" if g.li else "dash")
  elif k in ["wheel","prison","change","petals","guard","wound","warn","rage"]:
   sound({"wheel":"gong","prison":"grasp","change":"gong","petals":["silks","silks","blossom","mirror"][int(ev[3])%4] if k=="petals" else "silks","guard":"chime","wound":"strike","warn":"warn","rage":"silks"}[k])
  elif k!="explode":sound(k)
 g.events.clear()
 for i in range(hud.numbers.size()-1,-1,-1):
  hud.numbers[i][2]+=dt
  if hud.numbers[i][2]>.78:hud.numbers.remove_at(i)

func finish_loss_audit():
 # Fixed-step headless runs advance scene timers much faster than the audio
 # mixer. Let the mix thread consume the final stop before quitting.
 if DisplayServer.get_name()=="headless":
  set_process(false)
  breeze.stop()
  for player in pool:
   player.stop()
   player.stream=null
  var deadline=Time.get_ticks_msec()+330
  while Time.get_ticks_msec()<deadline:
   OS.delay_msec(5)
   await get_tree().process_frame
 shutdown()

func _process(delta):
 if mode not in SUITE:
  super._process(delta)
  return
 hud.queue_redraw()
 if hold:return
 var dt=minf(.05,delta)
 hud.clock+=dt
 grace-=dt
 timer+=dt
 side_time+=dt
 look_intent*=exp(-dt*5.7)
 breeze.volume_db=lerpf(breeze.volume_db,-57. if mode in ["film","outcome"] else -17.,minf(1.,dt*5.))
 if mode=="film":
  if story_card:
   if timer>=CARD_TIME or (audit and audit_short and timer>1.36):next_film()
   return
  if audit:
   if timer>.62:photo(FILMS[movie_id])
   if movie_id==0 and movie.stream_position>169.38:photo("unleash")
   if movie_id==1 and movie.stream_position>63.65:photo("truce")
   if movie_id==2 and movie.stream_position>36.48:photo("entrance")
  if film_queue or timer>SECONDS[movie_id]+12. or (timer>.27 and !movie.is_playing()) or (audit and audit_short and timer>1.36):next_film()
  return
 if mode=="mind":
  if audit and timer>.8:photo("mind")
  backlash=maxf(0.,backlash-dt)
  if backlash<=0.:cycle+=dt
  if audit and sync_ratio()>=.66:repel()
  elif sync_ratio()>=1.:repel()
  return
 if mode=="choice":
  if audit and timer>.57:photo("choice")
  if guided and timer>2.14:pick(0 if branch=="mind" else 1)
  return
 if mode=="portrait":
  realm.refresh(g,.0 if frozen else dt)
  return
 if mode=="outcome":
  if audit and timer>1.45:photo("loss" if g.phase==B.LOST else "consequence")
  if audit and timer>2.2:
   if (g.phase==B.LOST)!=audit_loss:get_tree().quit(1)
   elif yun_cleared:
    print("AUDIT WIN ",verdict)
    film(2)
   else:
    print("AUDIT END ",verdict," gate closed")
    finish_loss_audit()
  return
 if freeze>0.:
  var frozen_dt=minf(dt,freeze)
  freeze=maxf(0.,freeze-dt)
  dt-=frozen_dt*.77
 if g.phase==B.DUEL:
  if g.waiting_swap and g.apex<=0.:morph()
  if guided and branch=="li" and mode=="duel" and g.t>2.12 and not g.li:morph()
  var inputs=g.pilot() if guided else human()
  if audit and audit_loss:inputs=[0,Vector3.ZERO]
  g.duel(dt,inputs[0],inputs[1])
  tap=0
  dispatch(dt)
 else:
  g.win_clock+=dt
  if g.win_clock>.46:
   result()
   return
 realm.refresh(g,dt)
 body_sound()
 if audit:
  if not g.li and g.t>.8:photo("han")
  if g.li:
   if g.form_age>.4:photo("form")
   if g.zone>0 and g.cooldown[1]<4.04:photo("circle")
   if g.bound>0.:photo("prison")
  if side_time>128.:get_tree().quit(1)
