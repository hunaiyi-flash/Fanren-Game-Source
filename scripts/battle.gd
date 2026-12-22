extends RefCounted
# Positions are in metres, actor origins at the waist.
enum {DUEL, BURST, SEARCH, GAP, WON, LOST}
const MAX_HP=3050.0
const RADIUS=25.0
const RIFT=Vector3(0.5484119048844308,0.11965350652023944,-0.8276034200983228)
const SWORD=1
const RAIN=2
const VOLT=4
const FROST=8
const DASH=16
const EYE=32
const PEARL=64
const SPRINT=128
const GATHER=256
const FOCUS_SPAN=.82
const CD=[0.37,5.5,3.2,7.0,2.25]
const MAX_HEALTH=100.0
const MAX_QI=100.0
const FROST_BLOOD=MAX_HEALTH*.1
const COST=[0,24,16,MAX_QI*.30,0]
const FROST_DAMAGE=MAX_HP*.5
const EXHAUSTION=30.
const NATURAL_REGEN=5.5
const REDUCED=.10
const FREEZE_SPAN=2.3
var frost_penalty=0.
var frost_time=0.
var frost_span=0.
var frost_casts=0
var flower=Vector3.ZERO
var flower_origin=Vector3.ZERO
var flower_side=Vector3.RIGHT

func restore(amount):
 qi=minf(MAX_QI,qi+amount*(REDUCED if frost_penalty>0. else 1.))

func recover(dt):
 var slowed=minf(dt,frost_penalty)
 qi=minf(MAX_QI,qi+NATURAL_REGEN*(dt-slowed+slowed*REDUCED))
 frost_penalty=maxf(0.,frost_penalty-dt)
 if frost_penalty<.00001:frost_penalty=0.

# Single boss arena. The homing flower ignores the camera cone and starts
# moving the moment R is pressed. The same position drives collision and FX.
func frost():
 if phase!=DUEL or life<=0. or frost_time>0.: return
 if cooldown[3]>.00001:
  info("乾蓝冰焰尚需 %.1f 秒"%cooldown[3],.77)
  return
 if hp<=FROST_BLOOD:
  info("气血须高于 10 才能祭出冰花")
  return
 if qi<COST[3]:
  info("乾蓝冰焰需要 30 点灵力")
  return
 if charge>0.:
  charge=0.
  held_lock=true
 hp-=FROST_BLOOD
 qi-=COST[3]
 frost_penalty=EXHAUSTION
 cooldown[3]=CD[3]
 frost_casts+=1
 cast=.34
 flower_side=Vector3.RIGHT.rotated(Vector3.UP,angle)
 flower_origin=p+Vector3.UP*.61+flower_side*.51+forward()*.29
 flower=flower_origin
 frost_span=clampf(.43+flower_origin.distance_to(enemy)*.015,.48,1.04)
 frost_time=frost_span
 events.append(["ice",flower_origin,enemy,0,6,frost_span])
 info("乾蓝冰焰　·　气血 −10　灵力 −30",.82)

static func track(origin,destination,side,u):
 var t=clampf(u,0.,1.)
 var w=t*t*(1.68-.68*t)
 return origin.lerp(destination,w)+(side*.68+Vector3.UP*.53)*sin(t*PI)

func pursue(dt):
 if frost_time<=0.:return
 frost_time=maxf(0.,frost_time-dt)
 if frost_time<.00001:frost_time=0.
 flower=track(flower_origin,enemy,flower_side,1.-frost_time/frost_span)
 if frost_time>0.:return
 flower=enemy
 chilled=FREEZE_SPAN
 warning=0.
 lunge=0.
 delay=1.
 recoil=Vector3.ZERO
 hurt(3,FROST_DAMAGE,6)
 if phase==DUEL:info("冰封　·　接右键引雷",1.72)

const NAMES=["御剑","剑雨","神雷","乾蓝冰焰","雷遁"]
var phase=DUEL
var p=Vector3(-1,0,10)
var enemy=Vector3(1,0,-6)
var hp=100.0
var qi=100.0
var life=MAX_HP
var cooldown=[0.0,0.0,0.0,0.0,0.0]
var t=0.0
var duration=0.0
var inv=0.0
var chilled=0.0
var stun=0.0
var mark=Vector3.ZERO
var warning=0.0
var windup=1.0
var attack=0
var delay=1.7
var chain=0
var best=0
var last_hit=-9.0
var stagger=0.0
var cast=0.0
var hit=0.0
var pulse=0.0
var speed=Vector3.ZERO
var face=Vector3.FORWARD
var auto_aim=true
var hard_aim=false
var ready=false
var scan=0.0
var vision=false
var window=0.0
var beads=1
var events=[]
var note=""
var note_time=0.0
var dodged=0
var angle=0.0
var elevation=-.07
var locked=false
var retry=false
var previous=0
var pending=[]
var sword_index=0
var last_blade=-5.
var evade=-5.
var countered=0
var recoil=Vector3.ZERO
var charge=0.
var held_lock=false
var volley=0.
var recall=0.
var rain_return=0.
var rain_queue=false
var discharge=0
var lunge=0.
var striking=Vector3.ZERO
var impact=0.
var focus_time=.0

func info(s,span=1.3):
 note=s
 note_time=span

func forward():
 return Vector3(-sin(angle)*cos(elevation),sin(elevation),-cos(angle)*cos(elevation))

func target():
 if phase==DUEL: return enemy
 if phase==GAP: return RIFT*(RADIUS+6)
 return RIFT*RADIUS

func focus(snap=false,dt=0.05):
 var d=(target()-p).normalized()
 var k=1.0 if snap else minf(1.0,dt*7)
 angle=lerp_angle(angle,atan2(-d.x,-d.z),k)
 elevation=lerpf(elevation,clampf(asin(d.y)-.055,-1.15,1.16),k)

func begin_search(reset=false):
 phase=SEARCH
 p=Vector3(-3,0,4)
 speed=Vector3.ZERO
 inv=0
 scan=0
 ready=false
 pending.clear()
 clear_flight()
 charge=0.
 volley=0.
 held_lock=false
 warning=0
 delay=5
 t=0
 chilled=0
 cast=0
 cooldown.fill(0.0)
 frost_time=0.
 if reset:
  hp=MAX_HEALTH
  qi=MAX_QI
  frost_penalty=0.
 else:
  hp=maxf(hp,52)
  if frost_penalty<=0.:qi=MAX_QI
 auto_aim=false
 hard_aim=false
 angle=-.03
 elevation=-.04
 note_time=0
 previous=0
 retry=true

func radius():
 if phase==SEARCH: return 3.1
 return [3.3,3.8,4.8][attack%3] + (0.75 if life<=MAX_HP*.5 else 0.0)

func exposed():
 if phase==DUEL and attack%3==0:
  var along=(mark-enemy).normalized()
  var q=Geometry3D.get_closest_point_to_segment(p,enemy,mark+along*3.)
  return q.distance_to(p)<=radius()*.76
 return mark.distance_to(p)<=radius()

func danger(dt):
 if chilled>0 or stun>0: return
 if warning>0:
  warning=maxf(0,warning-dt)
  if warning>0: return
  var src=enemy if phase==DUEL else mark+Vector3.UP*12
  events.append(["strike",src,mark,attack%3 if phase==DUEL else 2])
  var direct=exposed()
  if phase==DUEL and attack%3==1:
   lunge=.21
   striking=(mark+(enemy-mark).normalized()*3.75).limit_length(21.)
  if inv<=0 and direct:
   hp=maxf(0,hp-(10 if phase==SEARCH else (16 if life<=MAX_HP*.5 else 12)))
   hit=.4
   if charge>0:
    charge=0.
    held_lock=true
   impact=.074
   chain=0
   inv=.68
   speed+=(p-src).normalized()*13
   info("血煞入体",.8)
   if hp<=0:
    phase=LOST
    t=0
  else:
   dodged+=1
   if t-evade<=.47 and phase==DUEL:
    info("雷遁反击　·　回气",1.22)
    countered+=1
    restore(18.)
    focus_time=.28
    launch(0,65,3,.32)
   else: info("闪避",.65)
  delay=4.1 if phase==SEARCH else (1.5 if life<=MAX_HP*.5 else 2.15)
 else:
  delay-=dt
  if delay<=0:
   attack+=1
   mark=p
   windup=.87 if life<=MAX_HP*.5 and phase==DUEL else 1.18
   warning=windup
   events.append(["warn",enemy,mark,attack%3])

func clear_flight():
 recall=0.
 rain_return=0.
 rain_queue=false

func skill(i):
 if i==0 and (rain_return>0. or rain_queue):
  if rain_return>0. and !(previous&SWORD):info("飞剑在途　·　待归阵",minf(.61,rain_return))
  return
 if i==3:
  frost()
  return
 if cooldown[i]>0: return
 if !locked:
  if not (previous & (1<<i)): info("目标偏离　按 F 或左键追踪")
  return
 if qi<COST[i]:
  if not (previous & (1<<i)): info("法力不足　御剑可回气")
  return
 if i==1 and recall>0.:
  rain_queue=true
  info("召剑归阵　·　剑雨待发",minf(recall,.7))
  return
 cooldown[i]=CD[i]
 qi-=COST[i]
 cast=.34
 var dmg=49
 if i==0:
  restore(2.)
  sword_index=(sword_index+1)%3 if t-last_blade<1.06 else 0
  last_blade=t
  cooldown[0]=[.387,.432,.59][sword_index]
  launch(0,[14,17,36][sword_index],sword_index,[.23,.263,.32][sword_index])
  return
 if i==1:
  launch(1,96,4,.51)
  return
 if i==2 and chilled>.0:
  dmg+=86
  chilled=0
  stun=.48
  info("冰雷共鸣",1.1)
  pulse=.23
 if i==2:
  launch(2,dmg,5,.103)
  return


func gather(dt,keys):
 var holding=bool(keys&GATHER)
 if rain_queue:
  if recall>0.:return
  rain_queue=false
  skill(1)
  return
 if !holding: held_lock=false
 if charge<=0:
  if !holding or held_lock or cooldown[1]>0: return
  if not locked or qi<COST[1]:
   info("法力不足" if qi<COST[1] else "按 F 或左键追踪目标")
   held_lock=true
   return
  events.append(["gather",p,enemy,0])
 if not locked or qi<COST[1]:
  charge=0
  held_lock=holding
  info("失去目标" if not locked else "法力不足")
  return
 if holding:
  charge+=dt
  if charge<FOCUS_SPAN:return
 if charge>=FOCUS_SPAN:
  if recall>0.:
   charge=FOCUS_SPAN
   return
  qi-=COST[1]
  cooldown[1]=CD[1]
  cast=.34
  volley=.53
  discharge+=1
  launch(1,174,7,.246)
  info("飞剑齐出",.9)
 else: skill(1)
 held_lock=holding
 charge=0.

func launch(i,dmg,part,span):
 # Combat and the orbit renderer use the same two legs of flight.
 var home=0.
 var name_of=["blade","rain","volt"][i]
 if i<2:
  var extra=clampf((p.distance_to(enemy)-35.)/560.,0.,.64)
  span+=extra
  home=(.44 if i==0 else .68)+extra*.74
  if part==7:name_of="volley"
  if i==1:rain_return=span+home
  if part==3 and rain_return>0.:
   # The whole formation is away. The dodge riposte rides its own lightning.
   name_of="volt"
   home=0.
  recall=maxf(recall,span+home)
 pending.append([span,i,dmg,part])
 events.append([name_of,p,enemy,0,part,span,home])

func hurt(i,dmg,part):
 if i==2: stun=.48
 var force=dmg>=36
 if force:
  impact=maxf(impact,.043 if dmg<65 else .068)
  if part!=6:recoil+=(enemy-p).normalized()*minf(9.,3.+dmg*.049)
 if part==3: stun=.66
 if part==7:
  stun=.71
  warning=0
  delay=1.13
 var before=life
 life=maxf(0,life-dmg)
 stagger=.16
 chain+=1
 last_hit=t
 best=maxi(best,chain)
 events.append(["impact",p,enemy,dmg,part])
 if before>MAX_HP*.5 and life<=MAX_HP*.5:
  info("血尸狂化　注意范围血爆",2)
  pulse=.26
  events.append(["rage",enemy,enemy,0])
 if life<=0:
  frost_time=0.
  phase=BURST
  pending.clear()
  t=0
  warning=0
  pulse=.34
  events.append(["explode",enemy,enemy,0])

func fly_speed(boost):return 12. if boost else 7.2
func step_length():return 11.8
func lock_range():return 40.
func constrain_flight(old):
 p.y=clampf(p.y,-10,12)
 if phase==GAP and p.dot(RIFT)>RADIUS+.4 and (p-RIFT*p.dot(RIFT)).length()<5.7:
  phase=WON
  t=0
  events.append(["exit",old,p,0])
 else:
  p=p.limit_length(RADIUS-1.2)

func constrain_enemy(point):return point.limit_length(21.)
func drift_enemy(dt):
 var pace=1.35 if life<=MAX_HP*.5 else .8
 var home=Vector3(sin(t*pace)*7,1.97*sin(t*.8),-5+cos(t*.67)*4)
 if life<=MAX_HP*.5: home=home.lerp(p,.21+.11*sin(t*2.37))
 if p.distance_to(enemy)<6: home+=(enemy-p).normalized()*9
 enemy=enemy.lerp(home,dt*1.5)

func step(dt,keys,axis):
 dt=minf(dt,.05)
 if phase==WON or phase==LOST: return
 t+=dt
 duration+=dt
 note_time-=dt
 pulse=maxf(0,pulse-dt)
 if phase==BURST: return
 focus_time=maxf(focus_time-dt,0)
 recall=maxf(0.,recall-dt)
 rain_return=maxf(0.,rain_return-dt)
 volley=maxf(0,volley-dt)
 impact=maxf(impact-dt,0.)
 for i in 5: cooldown[i]=maxf(0,cooldown[i]-dt)
 recover(dt)
 inv=maxf(inv-dt,0)
 cast=maxf(cast-dt,0)
 stagger=maxf(stagger-dt,0)
 chilled=maxf(chilled-dt,0)
 stun=maxf(stun-dt,0)
 hit=maxf(hit-dt,0)
 if t-last_hit>2.4: chain=0
 vision=bool(keys&EYE) and phase==SEARCH
 if auto_aim: focus(false,dt)
 var motion=axis.limit_length(1).rotated(Vector3.UP,angle)
 speed=speed.lerp(motion*fly_speed(keys&SPRINT)*(.62 if vision else 1.0),minf(1,dt*10))
 var old=p
 p+=speed*dt
 var dashed=keys&DASH and not (previous&DASH) and cooldown[4]<=0
 if dashed:
  if charge>0:
   charge=0.
   held_lock=true
  if warning>0 and warning<=.47 and exposed(): evade=t
  inv=.63
  cooldown[4]=CD[4]
  var along=motion.normalized() if motion.length()>.1 else forward()
  p+=along*step_length()
 constrain_flight(old)
 if dashed: events.append(["dash",old,p,0])
 face=forward()
 var diff=target()-p
 locked=diff.normalized().dot(face)>.707 and diff.length()<lock_range()
 if phase==DUEL:
  if lunge>0:
   enemy=enemy.lerp(striking,minf(1,dt/lunge))
   lunge=maxf(0,lunge-dt)
  elif warning<=0 and chilled<=0 and stun<=0:
   drift_enemy(dt)
  enemy=constrain_enemy(enemy+recoil*dt)
  recoil=recoil.lerp(Vector3.ZERO,minf(1.,dt*7.75))
  pursue(dt)
  if phase!=DUEL:return
  for n in range(pending.size()-1,-1,-1):
   var hit_due=pending[n]
   hit_due[0]-=dt
   if hit_due[0]<=0:
    pending.remove_at(n)
    hurt(hit_due[1],hit_due[2],hit_due[3])
    if phase!=DUEL: return
  var frost_pressed=keys&FROST and not (previous&FROST)
  if frost_pressed: frost()
  elif not dashed: gather(dt,keys)
  if charge<=0 and volley<.19 and not frost_pressed:
   for i in [2,1,0]:
    if phase==DUEL and keys&(1<<i): skill(i)
 elif phase==SEARCH:
  if vision and locked:
   scan=minf(1,scan+dt*.76)
   if scan>=1 and not ready:
    ready=true
    info("裂隙已现　靠近金纹",1.3)
    events.append(["found",p,target(),0])
  elif !ready: scan=maxf(0,scan-dt*.6)
  if keys&PEARL and not (previous&PEARL):
   if not ready: info("先按住 V 看清裂隙")
   elif diff.length()>8: info("还需靠近至八米内")
   elif beads==1:
    beads=0
    events.append(["open",p,target(),0])
    phase=GAP
    cooldown[4]=0
    window=8.0
    warning=0
    vision=false
    auto_aim=true
    focus(true)
    note_time=0
    pulse=.36
 elif phase==GAP:
  window-=dt
  if window<=0:
   phase=SEARCH
   scan=0
   ready=false
   beads=1
   delay=4.1
   info("缺口已合　青雷珠已返还",2.0)
 if phase==DUEL or phase==SEARCH: danger(dt)
 previous=keys
