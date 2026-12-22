extends RefCounted
# Both costumes share a rest pose, action timings, digit names and attachment points.
const B=preload("res://scripts/battle.gd")
const ROBE=preload("res://art/HanLi.glb")
const ARMOR=preload("res://art/HanLiArmor.glb")
const SPELL={"ice":"Frost","rain":"Rain","volt":"Thunder","gather":"Gather","volley":"Release","open":"Release","peak":"Rain","violet":"Frost","pearl":"Thunder","dash":"Dash","exit":"Dash"}
const HOLD={"BindYield":.95,"SideSlip":.61,"DrivenBack":1.14,"AdvancingPalm":1.24,"CrushPalm":.73,"Thrown":.659,"Reprise":.627,"BladeCatch":1.59,"SlipLeft":.645,"SlipRight":.625,"Lunge":.49,"Backcut":.49,"Sunder":.77,"Ascend":4.14,"Ward":4.3,"Reject":.89,"Siphon":1.46,"Raise":.88,"Seal":2.21,"Crush":.39,"SweepLeft":.39,"Fist":1.08,"Fan":.87,"Grip":1.11,"CutRight":.31,"CutLeft":.32,"Cleave":.424,"Rain":.615,"Thunder":.397,"Frost":.501,"Dash":.26,"Release":.48,"Gather":.88,"Hit":.22}
const HUES={"Reprise":Color("ffd872"),"BindYield":Color("ffc760"),"SideSlip":Color("ffe395"),"DrivenBack":Color("c462ff"),"BladeCatch":Color("cb45fa"),"AdvancingPalm":Color("c439fc"),"CrushPalm":Color("fa65ca"),"SlipRight":Color("f889df"),"SlipLeft":Color("e579d4"),"Thrown":Color("ffcc72"),"Lunge":Color("ffc651"),"Backcut":Color("ffbd41"),"Sunder":Color("ffde75"),"Ascend":Color("ffe297"),"Ward":Color("ff66be"),"Siphon":Color("c140ef"),"Reject":Color("fb56b6"),"Raise":Color("ffe477"),"Seal":Color("ffe384"),"Fist":Color("ffbe31"),"Crush":Color("ffa91f"),"SweepLeft":Color("ffbb45"),"Fan":Color("ff63be"),"Grip":Color("fb4ed5"),"Frost":Color("48adff"),"Thunder":Color("ffc34c"),"Sight":Color("55cfff"),"Rain":Color("80ffe9"),"Dash":Color("74caff")}
var suit:bool
var hero:Node3D
var sk:Skeleton3D
var mixer:AnimationPlayer
var silk=ShaderMaterial.new()
var action=""
var age=0.
var release=0.
var drift=0.
var yaw=0.
var lean=Vector3.ZERO
var hurt=0.
var energy=0.
var tint=Color.WHITE
var bones={}
var extra={}
var flex=[]
var finger=Vector3.ZERO
var other=Vector3.ZERO
var wrist=Vector3.ZERO
var previous=[]
var time=0.
# Phase-aligned drive and recovery. Body, cloth and camera share one impulse.
const BEATS={"CrushPalm":[.22,1.14],"AdvancingPalm":[.779,.62],"Reprise":[.238,1.74],"BladeCatch":[1.154,1.14],"Lunge":[.297,1.41],"Backcut":[.25,1.39],"Sunder":[.405,1.83],"Ascend":[3.05,1.93],"Ward":[.61,.64],"Reject":[.266,1.23],"Siphon":[.86,.91],"Raise":[.55,.81],"Seal":[1.288,1.56],"Crush":[.218,.82],"SweepLeft":[.218,.82],"Fist":[.46,1.78],"Fan":[.61,.67],"Grip":[.95,.77],"Release":[.139,1.0],"Cleave":[.232,.82],"Thunder":[.104,.89],"Rain":[.471,.71],"Frost":[.31,.56],"CutRight":[.158,.36],"CutLeft":[.17,.44]}
var push=0.
var weight=0.
var flick=0.
var rustle=false
var hit_air=false
var beat_sent=false
var sleeve_sent=false
var motion=Vector2.ZERO
var rate=Vector2.ZERO
var body_turn=0.
var hot=0.
var burst_colour=Color.WHITE
var burst_point=Vector3.ZERO
var master=false
var continuity=preload("res://scripts/continuity.gd").new()

func _init(armored=false):
 suit=armored

func make(stage,body=null,role=0):
 master=role>0
 var source=body if body else (ARMOR if suit else ROBE)
 hero=source.instantiate()
 stage.add_child(hero)
 sk=hero.get_node("Skeleton3D")
 mixer=hero.get_node("AnimationPlayer")
 mixer.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
 for key in ["Idle","Fly","Sight"]: mixer.get_animation(key).loop_mode=Animation.LOOP_LINEAR
 var mesh=sk.get_node("Silhouette")
 silk.shader=preload("res://art/satin.gdshader")
 silk.set_shader_parameter("role",float(role))
 silk.set_shader_parameter("groom",preload("res://art/comb.png"))
 silk.set_shader_parameter("weave",preload("res://art/jacquard.png"))
 silk.set_shader_parameter("mesh_links",preload("res://art/links.png"))
 mesh.material_override=silk
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 mesh.lod_bias=8.
 mesh.extra_cull_margin=2.
 for i in sk.get_bone_count(): bones[sk.get_bone_name(i)]=i
 if master:continuity.setup(sk)
 for family in ["Hair","Hem","Cord","Lock"]:
  for side in ([""] if family=="Hair" else ["L","R"]):
   for i in (6 if family=="Hair" else 4):
    flex.append([bones[family+str(i)+side],i,1 if side=="R" else -1,{"Hair":.77,"Hem":.66,"Cord":1.6,"Lock":.94}[family]])
 reset()
 return hero

func reset():
 if master:continuity.reset()
 mixer.stop()
 release=0.
 previous.clear()
 drift=0.
 lean=Vector3.ZERO
 extra.clear()
 action=""
 hurt=0.
 time=0.
 hot=0.
 push=0.
 weight=0.
 body_turn=0.
 flick=0.
 motion=Vector2.ZERO
 rate=Vector2.ZERO
 play("Idle",0.)

func play(key,fade=.058):
 action=key
 age=0.
 beat_sent=false
 sleeve_sent=false
 release=HOLD.get(key,0.)
 if master and fade>0.:continuity.begin(key)
 mixer.play(key,0. if master else fade)
 mixer.advance(0.)

func carry(old):
 reset()
 play(old.action,0.)
 age=old.age
 beat_sent=old.beat_sent
 sleeve_sent=old.sleeve_sent
 release=old.release
 time=old.time
 yaw=old.yaw
 drift=old.drift
 lean=old.lean
 motion=old.motion
 rate=old.rate
 body_turn=old.body_turn
 hot=old.hot
 burst_point=old.burst_point
 burst_colour=old.burst_colour
 mixer.seek(old.mixer.current_animation_position,true)
 hero.transform=old.hero.transform

func cue(ev):
 var k=ev[0]
 if k=="impact" or k=="explode":
  hot=1.46 if k=="explode" or ev[3]>=36 else .53
  burst_point=ev[2]
  burst_colour=Color("ff903b") if k=="explode" or ev[4] in [2,5] else (Color("6edfff") if ev[4]==6 else Color("4affc6"))
 if k=="blade":
  if release>0. and action not in ["CutLeft","CutRight","Cleave"]: return
  play(["CutRight","CutLeft","Cleave","Cleave"][ev[4]],.054)
 elif SPELL.has(k):
  if k=="gather": play("Gather",.118)
  elif k=="dash" or k=="exit":
   previous.clear()
   play("Dash",.056)
  elif k=="volley": play("Release",.026)
  else: play(SPELL[k],.038 if k=="volt" else .077)

func add_motion(id:int,p:float,q:float,r:float):
 var raw=sk.get_bone_pose_rotation(id)
 extra[id]=raw
 sk.set_bone_pose_rotation(id,(raw*Quaternion.from_euler(Vector3(p,q,r))).normalized())

func joint(key,shift=Vector3.ZERO):
 var loc=sk.get_bone_global_pose(bones[key])
 return sk.to_global(loc*shift)

func dynamics(dt):
 # Critically damped response to torso rotation, plus the sharper recoil.
 # Two substeps at 20 Hz keep the solver stable at the capped step.
 var q=sk.get_bone_pose_rotation(bones.Waist)*sk.get_bone_pose_rotation(bones.Chest)
 var turn=q.get_euler().y
 var impulse=clampf((turn-body_turn)/maxf(.006,dt),-12.,12.) if time>dt and dt>0 else 0.
 body_turn=turn
 push=0.
 weight=0.
 flick=0.
 rustle=false
 hit_air=false
 if action in BEATS:
  var beat=BEATS[action]
  var u=age-beat[0]
  var scale=beat[1]
  if dt>0 and u>=-.097 and !sleeve_sent:
   sleeve_sent=true
   rustle=true
  if dt>0 and u>=-.012 and !beat_sent:
   beat_sent=true
   hit_air=scale>.61
  push=scale*exp(-pow((u-.016)/.071,2.))
  weight=scale*(smoothstep(-.16,-.048,u)-smoothstep(-.042,.036,u))
  flick=scale*exp(-pow((u-.127)/.082,2.))
 elif action=="Gather":
  weight=.75*smoothstep(.26,.79,age)
 var target=Vector2(.056*push+.034*flick+.049*absf(lean.z),clampf(-drift*.044-impulse*.014-.058*lean.x,-.19,.19))
 var step=dt*.5
 for sub in 2:
  rate+=((target-motion)*153.-rate*16.)*step
  motion+=rate*step
 motion=motion.limit_length(.22)
 hot=maxf(hot-5.2*dt,0.)

func move(g,t,dt):
 for i in extra: sk.set_bone_pose_rotation(i,extra[i])
 extra.clear()
 if time>0. and dt>0.:
  var delta=angle_difference(yaw,g.angle)/dt
  drift=lerpf(drift,clampf(delta,-2.6,2.6),1.-exp(-dt*5.))
 yaw=continuity.face(yaw,g.angle,g.elevation,dt) if master else g.angle
 var pitch=continuity.incline if master else g.elevation
 time+=dt
 age+=dt
 release=maxf(0.,release-dt)
 if g.hit>hurt+.01 and g.hit>.31 and action not in ["Gather","DrivenBack"]: play("Hit",.064)
 hurt=g.hit
 if action=="Gather" and g.charge==0: release=0.
 if g.phase==B.LOST:
  if action!="Death": play("Death",.09)
 elif release<=0.:
  var key="Sight" if g.vision else ("Fly" if g.speed.length()>4.55 else "Idle")
  if action!=key: play(key,.197 if key=="Fly" or action=="Fly" else .149)
 mixer.advance(dt)
 var local=g.speed.rotated(Vector3.UP,-yaw)
 lean=lean.lerp(local.limit_length(12.)*.083,1.-exp(-dt*6.4))
 dynamics(dt)
 var drive=.198*push-.083*weight-.067*flick
 if action=="Fist":
  drive+=.52*smoothstep(.341,.474,age)*(1.-smoothstep(.557,.81,age))-.24*sin(PI*clampf(age/.37,0.,1.))
 if action=="Seal":
  drive+=.3*smoothstep(1.18,1.314,age)*(1.-smoothstep(1.42,1.72,age))-.16*sin(age*PI)
 if action in ["Lunge","Backcut","Sunder","Reprise"]:
  var beat=BEATS[action][0]
  var weight_shift=smoothstep(beat-.104,beat,age)*(1.-smoothstep(beat+.056,beat+.22,age))
  drive+=.125*weight_shift-.16*sin(PI*minf(age/beat,1.))
  add_motion(bones.Hip,-.094*weight+.084*push,0.,.042*weight)
 if action=="BladeCatch":
  drive-=.197*smoothstep(.407,.502,age)*(1.-smoothstep(.53,.774,age))
  drive+=.261*smoothstep(1.036,1.19,age)*(1.-smoothstep(1.24,1.54,age))
 if action.begins_with("Slip"):
  var dodge=.303 if action=="SlipRight" else .269
  drive-=.184*exp(-pow((age-dodge-.054)/.112,2.))
 if action=="Thrown":drive-=.28*sin(PI*clampf(age/.41,0.,1.))
 if action=="BindYield":drive+=.43*(1.-smoothstep(.0,.184,age))-.123*sin(PI*clampf(age/.375,0.,1.))
 if action=="AdvancingPalm":drive+=.16*(1.-smoothstep(.45,.78,age))
 if action=="Ward":drive-=.174*sin(PI*clampf(age/.86,0.,1.))+.026*sin(age*23.)
 hero.position=g.p+Vector3.UP*(.03*sin(t*2.4)-.047*weight+.026*push-.022*flick)+g.forward()*drive
 if action in ["Seal","Fist","Ascend"]:
  hero.position.y+=-.133*weight+.038*push
  add_motion(bones.Hip,-.118*weight+.108*push,0.,0.)
 if action=="SideSlip":hero.position.y+=.19*sin(PI*clampf(age/.36,0.,1.))
 if master:
  hero.position=g.p+continuity.drive(hero.position-g.p,dt)
 hero.rotation=Vector3(-pitch*.34,-.093+yaw,-lean.x*.22-drift*.049)
 add_motion(bones.Head,-pitch*.35+.022*sin(t*1.54)-.058*push,.112-drift*.084,-.026*sin(t*2.))
 add_motion(bones.Waist,.061*push-.037*flick,.037*push,-.018*weight)
 add_motion(bones.Chest,-pitch*.26+.013*cos(2.41*t),.04*drift,-lean.x*.09)
 for data in flex:
  var i=data[1]
  var k=data[2]
  var factor=data[3]
  var a=t*3.48-i*.984+k*.458
  var pulse=sin(a)+.47*cos(a*1.73)
  var delay=maxf(0.,age-.035*i)
  var snap=sin(delay*14.)*exp(-delay*5.6) if HOLD.has(action) else 0.
  var amount=(.83+.11*i)*factor
  var rear=-(.027+.019*pulse+.024*absf(lean.z)+.023*lean.y+.063*snap)*factor-motion.x*amount
  var side=(-.022+.032*sin(a*.89)+.022*snap+.006*k)*factor+motion.y*amount
  if factor>1.4:
   side=side*.66
   rear=rear*.68
  if master and factor==.77:
   rear=clampf(rear,-.071,.004)
   side=clampf(side*.68,-.055,.055)
  add_motion(data[0],rear,side*.47,side)
 # Include procedural hip, spine and silk impulses in the handoff as well.
 if master:continuity.pose(sk,dt)
 sk.force_update_all_bone_transforms()

func drape():
 var center=joint("Chest")
 var unit=hero.global_basis.x.length()
 var spine=(joint("Neck")-joint("Waist")).normalized()
 var back=(joint("Chest",Vector3.BACK)-center).normalized()
 back=(back-spine*back.dot(spine)).normalized()
 silk.set_shader_parameter("thorax",Vector4(center.x,center.y,center.z,unit))
 silk.set_shader_parameter("cloth_up",spine)
 silk.set_shader_parameter("cloth_back",back)
 silk.set_shader_parameter("crown",(joint("Head",Vector3(0,.105,-.018))-center)/unit)
 silk.set_shader_parameter("sleeve_l",(joint("ElbowL")-center)/unit)
 silk.set_shader_parameter("sleeve_r",(joint("ElbowR")-center)/unit)
 silk.set_shader_parameter("hand_l",(joint("D10L")-center)/unit)
 silk.set_shader_parameter("hand_r",(joint("D10R")-center)/unit)
 silk.set_shader_parameter("wrist_l",(joint("WristL")-center)/unit)
 silk.set_shader_parameter("wrist_r",(joint("WristR")-center)/unit)
 silk.set_shader_parameter("flutter",time*4.+drift*.12)

func seat_hilt(axis,previous_turn,response):
 # The index finger sits on the guard side. Correct the authored wrist
 # in its parent frame and keep the handle inside the curled fingers.
 var id=bones.WristR
 var parent=(sk.global_basis*sk.get_bone_global_pose(bones.ElbowR).basis).orthonormalized()
 var base=sk.get_bone_pose_rotation(id)
 var delta=Quaternion(base*Vector3.FORWARD,parent.inverse()*axis)
 if delta.w<0.:delta=-delta
 var weight=minf(1.,1.02/maxf(.001,delta.get_angle()))
 var target=Quaternion.IDENTITY.slerp(delta,weight)
 var rotation=previous_turn.slerp(target,response).normalized()
 extra[id]=base
 sk.set_bone_pose_rotation(id,(rotation*base).normalized())
 sk.force_update_all_bone_transforms()
 finger=joint("D12R",Vector3(0,-.023,0))
 silk.set_shader_parameter("light_point",finger)
 drape()
 return rotation

func attach(dt):
 if master:drape()
 finger=joint("D12R",Vector3(0,-.023,0))
 other=joint("D12L",Vector3(0,-.023,0))
 wrist=joint("WristR")
 if action in ["CutLeft","Frost","SweepLeft","Grip"]:
  finger=other
  other=joint("D12R",Vector3(0,-.023,0))
  wrist=joint("WristL")
 if dt>0.:
  if previous.size() and previous[-1][0].distance_to(finger)>1.65: previous.clear()
  previous.append([finger,time])
  while previous.size()>1 and previous[0][1]<time-.145: previous.pop_front()
 tint=HUES.get(action,Color("52ffcc"))
 energy=0.
 if action=="Gather": energy=smoothstep(.0,.72,age)
 elif action=="Sight": energy=.41
 elif release>0. and action not in ["Dash","Hit"]:
  energy=smoothstep(0.,.14,release)
 silk.set_shader_parameter("light_point",finger)
 silk.set_shader_parameter("light_color",Vector3(tint.r,tint.g,tint.b))
 var gentle=action in ["BladeCatch","AdvancingPalm","CrushPalm","BindYield","SideSlip","SlipRight","SlipLeft","DrivenBack","Seal","Raise","Crush","SweepLeft","Fist","Grip","Ward","Siphon"]
 if master and action in ["Lunge","Backcut","Sunder","Reprise","Ascend"]:gentle=true
 silk.set_shader_parameter("power",energy*(.33+push*.19 if gentle else .74+push*.63))
 silk.set_shader_parameter("fire",hot+(.57 if gentle else .92)*push)
 silk.set_shader_parameter("secondary",burst_point if hot>0. else finger)
 var shine=burst_colour if hot>0. else tint
 silk.set_shader_parameter("backlight",Vector3(shine.r,shine.g,shine.b))
 silk.set_shader_parameter("hurt",smoothstep(.26,.4,hurt))
