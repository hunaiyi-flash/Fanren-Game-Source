extends Node3D
const B=preload("res://scripts/battle.gd")
const Stage=preload("res://scripts/realm.gd")
const Ink=preload("res://scripts/ink.gd")
const Guide=preload("res://scripts/guide.gd")
const relics=["破禁珠","千重峰","乾蓝冰焰","紫罗天火","辟邪神雷"]
var g=B.new()
var realm=Stage.new()
var hud=Ink.new()
var movie=VideoStreamPlayer.new()
var mode="menu"
var clip=0
var story_card=false
const CARD_TIME=4.2
var timer=0.
var hold=false
var mute=false
var guided=false
var hold_start=0
var tap=0
var relic=-1
var sounds={}
var pool=[]
var breeze=AudioStreamPlayer.new()
var freeze=0.
var swell=0.
var wing_sound=0.
var voice=0
var audit=OS.has_feature("editor") and OS.get_cmdline_user_args().has("--audit")
var snapshots={}
var frames=0
var start_ms=0
var track_time=0.
var duel_start=0
var duel_end=0
var grace=0.
var actual=0.
func _ready():
 add_child(realm)
 realm.refresh(g,0.)
 realm.hide()
 var layer=CanvasLayer.new()
 add_child(layer)
 layer.add_child(movie)
 movie.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 movie.expand=true
 movie.mouse_filter=Control.MOUSE_FILTER_IGNORE
 movie.volume_db=-4
 movie.finished.connect(after_clip)
 movie.hide()
 hud.owner_game=self
 layer.add_child(hud)
 add_child(breeze)
 breeze.stream=load("res://art/wind.wav")
 breeze.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
 breeze.stream.loop_end=roundi(breeze.stream.get_length()*breeze.stream.mix_rate)
 breeze.volume_db=-68
 breeze.play()
 var limiter=AudioEffectLimiter.new()
 limiter.ceiling_db=-1.8
 limiter.threshold_db=-3.
 AudioServer.add_bus_effect(0,limiter)
 for s in ["blade","sweep","lance","hit","nick","cleave","counter","volt","rain","ice","strike","explode","dash","open","exit","found","warn","gather","volley","wing","break","satin","pressure"]:
  sounds[s]=load("res://art/"+s+".wav")
 for i in 16:
  var ap=AudioStreamPlayer.new()
  add_child(ap)
  pool.append(ap)
 start_ms=Time.get_ticks_msec()

func sound(k):
 if k=="rage": k="explode"
 if !sounds.has(k): return
 var a=pool[voice]
 voice=(voice+1)%pool.size()
 a.stream=sounds[k]
 a.volume_db={"pressure":-10,"satin":-17,"blade":-15,"sweep":-13,"lance":-11,"hit":-15,"nick":-15,"cleave":-11,"warn":-8,"exit":-4,"ice":-6,"counter":-7,"strike":-8,"gather":-10,"wing":-11,"break":-6}.get(k,-7)
 if swell>.0 and k in ["blade","sweep","lance","hit","nick","cleave"]: a.volume_db-=5.
 a.pitch_scale=randf_range(.89,1.11) if k in ["blade","sweep","hit","nick"] else randf_range(.96,1.05)
 if k in ["volt","strike","explode","open","counter","break","dash"]: swell=.47
 a.play()

func body_sound():
 var actor=realm.tailor
 if actor.rustle: sound("satin")
 if actor.hit_air: sound("pressure")

func cursor():
 var capture=mode=="fight" and !hold and !guided and !audit and g.phase not in [B.WON,B.LOST]
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if capture else Input.MOUSE_MODE_VISIBLE
 grace=.22
 tap=0

func reset_world():
 realm.cuts.reset()
 freeze=0
 swell=0
 realm.marks.clear()
 realm.tailor.reset()
 hud.numbers.clear()
 for a in pool: a.stop()
 timer=0.
 tap=0

func gallery():
 if not OS.has_feature("editor"):return
 reset_world()
 g=B.new()
 mode="study"
 realm.study=preload("res://scripts/study.gd").new()
 realm.study.choose(self,0)
 realm.show()
 realm.study.update(self,0.)
 cursor()

func menu():
 realm.study=null
 realm.swords.visible_instance_count=36
 mode="menu"
 hold=false
 breeze.stream_paused=false
 movie.stop()
 movie.paused=false
 movie.hide()
 realm.hide()
 reset_world()
 g=B.new()
 cursor()

func start_demo(show_me):
 guided=show_me
 reset_world()
 g=B.new()
 g.focus(true)
 play_clip(0)

func play_clip(which):
 mode="clip"
 clip=which
 story_card=false
 timer=0.
 realm.hide()
 cursor()
 var path="res://art/"+("challenge" if which==0 else "descent")+".ogv"
 if ResourceLoader.exists(path):
  movie.stream=load(path)
  if movie.stream:
   movie.show()
   movie.play()
   return
 story_card=true
 movie.hide()

func after_clip():
 if mode!="clip": return
 mode="fight" if clip==0 else "probe"
 movie.stop()
 movie.hide()
 timer=0.
 realm.show()
 if clip==1:
  realm.cuts.reset()
  g.begin_search()
  g.focus(true)
  relic=-1
  realm.marks.clear()
  hud.numbers.clear()
 realm.refresh(g,0)
 cursor()

func deploy():
 realm.cuts.reset()
 mode="fight"
 g.begin_search()
 realm.marks.clear()
 realm.refresh(g,0)
 cursor()

func pause_game(b):
 hold=b
 breeze.stream_paused=b
 if mode=="clip" or mode=="film": movie.paused=b
 for n in pool: n.stream_paused=b
 cursor()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and !audit and mode!="menu" and g.phase not in [B.WON,B.LOST]:
  pause_game(true)

func _input(e):
 if mode=="study" and not (e is InputEventKey and e.keycode in [KEY_M,KEY_F11]):
  if hold:
   if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_SPACE]: pause_game(false)
   return
  realm.study.input(self,e)
  return
 if e is InputEventMouseMotion:
  if g.hard_aim:return
  if mode=="menu": hud.mouse=get_viewport().get_mouse_position()
  elif Input.mouse_mode==Input.MOUSE_MODE_CAPTURED and grace<=0 and e.relative.length()>.65:
   g.auto_aim=false
   g.angle-=e.relative.x*.00235
   g.elevation=clampf(g.elevation-e.relative.y*.002,-1.15,1.16)
  return
 if e is InputEventMouseButton and e.pressed:
  if mode=="menu" and e.button_index==MOUSE_BUTTON_LEFT:
   if Ink.major.has_point(e.position): start_demo(false)
  elif mode=="fight" and not hold:
   if e.button_index==MOUSE_BUTTON_WHEEL_UP: realm.zoom=maxf(realm.zoom-.55,3.06)
   if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: realm.zoom=minf(realm.zoom+.55,10)
   if e.button_index==MOUSE_BUTTON_LEFT:
    hold_start=Time.get_ticks_msec()
    tap|=B.SWORD
   if e.button_index==MOUSE_BUTTON_RIGHT: tap|=B.VOLT
 if not (e is InputEventKey and e.pressed and not e.echo): return
 var k=e.keycode
 var enter=k==KEY_ENTER or k==KEY_KP_ENTER
 if k==KEY_H and mode in ["menu","fight"] and not hold:
  realm.change_attire()
  realm.refresh(g,0.)
  g.info("玄甲" if realm.armored else "元婴服")
  return
 if k==KEY_M:
  mute=!mute
  AudioServer.set_bus_mute(0,mute)
  return
 if k==KEY_F11:
  var windowed=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_WINDOWED
  DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if windowed else DisplayServer.WINDOW_MODE_WINDOWED)
  return
 if mode=="menu":
  if k==KEY_ESCAPE: shutdown()
  elif enter: start_demo(false)
  return
 if g.phase in [B.LOST,B.WON]:
  if k==KEY_ESCAPE: menu()
  if enter:
   var saved=g.retry and g.phase==B.LOST
   var best=g.best
   var elapsed=g.duration
   var avoided=g.dodged
   var returns=g.countered
   reset_world()
   g=B.new()
   if saved:
    g.begin_search(true)
    g.best=best
    g.dodged=avoided
    g.countered=returns
    g.duration=elapsed
   else: g.focus(true)
   guided=false
   cursor()
  return
 if k==KEY_ESCAPE or k==KEY_TAB:
  pause_game(!hold)
  return
 if hold:
  if k==KEY_BACKSPACE: menu()
  return
 if enter:
  if mode=="clip": after_clip()
  elif mode=="probe": deploy()
  return
 if mode!="fight": return
 if k==KEY_F:
  g.auto_aim=true
  g.hard_aim=false
  g.focus(true)
  grace=.12
 if k==KEY_E: tap|=B.DASH
 if k==KEY_Q: tap|=B.RAIN
 if k==KEY_R: tap|=B.FROST
 if k==KEY_G: tap|=B.PEARL

func down(k): return int(Input.is_physical_key_pressed(k))

func human():
 var keys=tap
 if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): keys|=B.SWORD
 if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT): keys|=B.VOLT
 if down(KEY_V): keys|=B.EYE
 if down(KEY_Q): keys=(keys&~B.RAIN)|B.GATHER
 if down(KEY_SHIFT): keys|=B.SPRINT
 var axis=Vector3(down(KEY_D)-down(KEY_A),down(KEY_SPACE)-maxi(maxi(int(Input.is_key_pressed(KEY_CTRL)),down(KEY_C)),down(KEY_X)),down(KEY_S)-down(KEY_W))
 var pressed=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
 if pressed:
  if Time.get_ticks_msec()-hold_start>=220:
   g.auto_aim=true
   g.hard_aim=true
   g.focus(true)
 elif g.hard_aim:
  g.hard_aim=false
  g.auto_aim=false
 return [keys,axis]

func fight(dt):
 if g.phase in [B.WON,B.LOST]:
  if g.t<1.75:
   g.t+=dt
   realm.refresh(g,dt)
  return
 if freeze>0:
  freeze=maxf(0,freeze-dt)
  dt*=.18
 elif g.focus_time>0: dt*=.56
 var v=Guide.input_for(g) if guided else human()
 tap=0
 g.step(dt,v[0],v[1])
 wing_sound=maxf(0.,wing_sound-dt)
 if g.speed.length()>8.25 and g.previous&B.SPRINT and wing_sound<=0:
  sound("wing")
  wing_sound=1.91
 for ev in g.events:
  realm.event(ev)
  if ev[0]=="blade":
   sound(["blade","sweep","lance","lance"][ev[4]])
  elif ev[0]=="impact":
   if ev[4]<4: sound(["hit","nick","cleave","counter"][ev[4]])
   if ev[4]==7: sound("break")
   hud.numbers.append([ev[2],ev[3],0.,(g.chain%3)*48])
   freeze=maxf(freeze,g.impact)
  else:
   sound(ev[0])
   if ev[0]=="strike" and g.hit>0: freeze=maxf(freeze,.069)
  if ev[0]=="open": grace=.55
 g.events.clear()
 for i in range(hud.numbers.size()-1,-1,-1):
  hud.numbers[i][2]+=dt
  if hud.numbers[i][2]>.79: hud.numbers.remove_at(i)
 realm.refresh(g,dt)
 body_sound()
 if g.phase==B.BURST and g.t>=1: play_clip(1)
 if g.phase in [B.WON,B.LOST]: cursor()

func _process(delta):
 hud.queue_redraw()
 if hold: return
 var dt=minf(delta,.05)
 var bed=-20. if mode=="menu" else (-55. if mode=="clip" else -16.)
 swell=maxf(swell-dt,0)
 breeze.volume_db=lerpf(breeze.volume_db,bed-swell*12.,minf(1,dt*4.))
 timer+=dt
 grace-=dt
 hud.clock+=dt
 if mode=="clip":
  if story_card:
   if timer>=CARD_TIME:after_clip()
  elif timer>(7. if clip==0 else 16.) or (timer>.2 and !movie.is_playing()): after_clip()
 elif mode=="probe":
  if timer>6.5:
   deploy()
  else:
   if floori(timer/1.26)>relic and relic<4:
    relic+=1
    var kind=["pearl","peak","ice","violet","volt"][relic]
    realm.event([kind,g.p,g.target(),0])
    sound(["found","strike","ice","rain","volt"][relic])
   g.cast=fmod(timer,1.26)*.38
   g.cast=maxf(0,.34-g.cast)
   realm.refresh(g,dt)
 elif mode=="study":
  realm.study.update(self,dt)
  body_sound()
 elif mode=="fight":
  fight(dt)
 if audit: verify(delta)

func photo(key):
 if snapshots.has(key): return
 snapshots[key]=true
 print("Audit ",key," mode=",mode," hp=",g.hp," time=",g.duration," playhead=",movie.stream_position if movie.visible else 0)
 if DisplayServer.get_name()=="headless": return
 await RenderingServer.frame_post_draw
 var path=OS.get_user_data_dir()
 get_viewport().get_texture().get_image().save_png(path.path_join("audit_"+key+".png"))

func verify(delta):
 actual+=delta
 if actual>=140:
  print("AUDIT TIMEOUT")
  get_tree().quit(1)
 if mode=="menu":
  if timer>.3: photo("title")
  if timer>1: start_demo(true)
 elif mode=="clip" and timer>1.4: photo("clip"+str(clip))
 elif mode=="probe" and timer>3.12: photo("probe")
 elif mode=="fight":
  if g.phase==B.DUEL:
   if duel_start==0: duel_start=Time.get_ticks_msec()
   duel_end=Time.get_ticks_msec()
   track_time+=delta
   frames+=1
   if g.t>.74: photo("duel")
   if g.warning>0 and g.warning<.82: photo("warn")
   if g.frost_time>0 and .54<g.frost_time/g.frost_span and g.frost_time/g.frost_span<.74: photo("flower")
   if g.chilled>1.64 and g.chilled<1.94: photo("ice")
   if g.pulse>.12 and g.note=="冰雷共鸣": photo("volt")
   if g.cooldown[1]>4.91 and g.cooldown[1]<5.08: photo("rain")
   if g.cooldown[4]>1.69 and g.cooldown[4]<1.75: photo("dash")
   if g.charge>.71: photo("gather")
   if g.volley>.277 and g.volley<.329: photo("volley")
  elif g.phase==B.SEARCH:
   if g.scan>.48: photo("vision")
   if g.ready and g.target().distance_to(g.p)<10: photo("rift")
  elif g.phase==B.GAP and g.window<7.36: photo("gap")
  elif g.phase==B.WON:
   if g.t>1.2: photo("win")
   if g.t>1.6:
    print("AUDIT WON. Duel FPS ",1000.*(frames-1)/maxf(1.,duel_end-duel_start)," frames ",frames," elapsed ms ",duel_end-duel_start," total real ms ",Time.get_ticks_msec()-start_ms)
    shutdown()
  elif g.phase==B.LOST: get_tree().quit(1)

func shutdown():
 set_process(false)
 set_process_input(false)
 breeze.stop()
 for ap in pool: ap.stop()
 await get_tree().create_timer(.28).timeout
 get_tree().quit()
