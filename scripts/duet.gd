extends "res://scripts/battle.gd"
# Only the arena movement and Han's untransformed input use the original duel.
const LOCK_SPAN=1.32
const CLAMPS=[.974,1.144,LOCK_SPAN]
const TITLES=["近身剑","金牌阵","金蛟","合围","踏风"]
const APEX=512
const SWORD_TIME=4.15
const STROKES=[18.,21.,33.,49.]
const CONTACT=[.306,.269,.41,.243]
const REPLY=.82
const OPENING=1.1
const GRIP_TIME=.89
var grip=0.
var grasp_from=Vector3.ZERO
var escapes=0
var slams=0
var blade_queue=0.
var parry_origin=Vector3.ZERO
var intercept=Vector3.ZERO
var stance_step=Vector3.ZERO
var stance_time=0.
var stance_span=0.

func begin_grip():
 if hp<=0.:return
 grip=GRIP_TIME
 grasp_from=p
 snared=GRIP_TIME
 speed=Vector3.ZERO
 note_time=0.
 blade_queue=0.
 buffered=-1
 events.append(["ensnare",enemy,p,0])

func grip_step(dt,keys,axis):
 # Check defensive input before resolving the last frame of the bind.
 var escape=bool(keys&DASH) and not (previous&DASH) and cooldown[4]<=0.
 var ward=li and bool(keys&(GATHER|RAIN)) and cooldown[1]<=0. and qi>=FEES[1]
 if escape or ward or chilled>0.:
  grip=0.
  snared=0.
  escapes+=1
  events.append(["sever",enemy,p,0])
  if escape:
   sidestep(axis)
  elif ward:
   action_time=0.
   locked=true
   art(1)
   zone=0.
  delay=.85
  return
 grip=maxf(0.,grip-dt)
 var tugs=1.-grip/GRIP_TIME
 var d=(grasp_from-enemy).normalized()
 var here=enemy+d*1.96+Vector3.UP*.43
 p=grasp_from.lerp(here,smoothstep(.125,.79,tugs))+d*sin(PI*tugs)*.45
 p.y+=sin(PI*tugs)*.49
 speed=Vector3.ZERO
 focus(true)
 if grip>0.:return
 slams+=1
 events.append(["crush",enemy,p,0])
 wound(8,2)
 speed=d*30.-Vector3.UP*4.
 snared=0.
 delay=1.24
 action_time=.28
 info("花劲震退",.68)
var armed=false
var reply=0.
var riposte=0.
var counter_end=Vector3.ZERO
var parries=0
var answered=0
var counter_hits=0
var returns=0

func threatened():
 return Geometry3D.get_closest_point_to_segment(p,enemy,counter_end).distance_to(p)<1.46

func take_blade():
 armed=false
 parries+=1
 reply=REPLY
 parry_origin=enemy
 intercept=(p-enemy).normalized()
 counter_end=enemy+(p-enemy).normalized()*8.35
 delay=1.24
 warning=0.
 # The blade stays seated against the palm before Li is levered away.
 speed=Vector3.ZERO
 events.append(["parry",enemy,p,0])

func release_palm():
 events.append(["rip",enemy,counter_end,0])
 delay=1.26
 var blocked=inv<=0. and threatened() and zone>0.
 if blocked:
  zone=0.
  events.append(["guard",p,p,0])
 if blocked or inv>0. or not threatened():
  answered+=1
  if !blocked:dodged+=1
  if li:
   restore(5.)
   gain(5.)
   riposte=OPENING
   cooldown[0]=0.
   action_time=minf(.09,action_time)
  return
 counter_hits+=1
 wound(11,1)
 last_cut=-9.
 begin_grip()

func sidestep(axis):
 # During the palm tell a compact lateral step keeps both actors in view.
 var right=Vector3.RIGHT.rotated(Vector3.UP,angle)
 var from=p
 var heading=-1. if axis.x<0. else 1.
 if absf(axis.x)<.1 and p.dot(right)>0.:heading=-1.
 p=(p+right*heading*3.48+(p-enemy).normalized()*.41).limit_length(RADIUS-1.2)
 speed=Vector3.ZERO
 inv=.39
 cooldown[4]=CD[4]
 snared=0.
 evade=t
 auto_aim=true
 focus(true)
 events.append(["dash",from,p,0])
var dormant=[0.,0.,0.,0.]
var edge=0
var slash=0
var pursuit=0.
var disengage=0.
var last_cut=-9.
var will=0.
var apex=0.
var apex_hits=0
var sword_request=0.
var waiting_swap=false
var retaliation=0.
var dragon=0.
var broken=false
var sword_hits=0
var failures=0
var rewards=0
func unlocked():return edge>=3
func channel():
 if apex>0. or bound>0. or dragon>0.:return true
 for item in pending:
  if item[3]==11:return true
 return false
func gain(points):will=minf(100.,will+points)
func disperse():
 bound=0.
 if broken:return
 failures+=1
 shield=2.35
 retaliation=.62
 delay=.9
 warning=0.
 events.append(["reject",enemy,p,0])
 info("云露震开金牌　·　按 E 避开反震",.82)
func burst_back():
 events.append(["repulse",enemy,p,0])
 if inv>0. or p.distance_to(enemy)>18.:return
 if zone>0.:
  zone=0.
  events.append(["guard",p,p,0])
  return
 wound(13,2)
 speed+=(p-enemy).normalized()*24.
 charge=0.
func wound(amount,kind):
 hp=maxf(0.,hp-amount)
 hit=.37
 chain=0
 charge=0.
 events.append(["wound",enemy,p,kind])
 if hp<=0.:phase=LOST
func ascend():
 if will<100.:
  info("剑意未满　·　近战、闪避和破阵可积累",.93)
  return
 if !locked:
  info("按 F 或左键追踪云露")
  return
 if channel() or retaliation>0. or reply>0. or grip>0.:
  info("对招结束后按 T 祭剑",.66)
  return
 if not pending.is_empty() or action_time>.05:
  sword_request=1.26
  return
 sword_request=0.
 apex=.001
 will=0.
 warning=0.
 shield=0.
 snared=0.
 hit=0.
 speed=Vector3.ZERO
 buffered=-1
 auto_aim=true
 focus(true)
 events.append(["ascend",p,enemy,0])
func sword_movie(dt):
 t+=dt
 duration+=dt
 var before=apex
 apex+=dt
 if before<2.91 and apex>=2.91:events.append(["sunder",p,enemy,0])
 if before<3.33 and apex>=3.33:
  apex_hits+=1
  hurt(1,540.,12)
 if apex>=SWORD_TIME:
  apex=0.
  delay=1.3
  inv=.35
  note_time=0.
  previous=0

const FEES=[0.,20.,14.,34.,0.]
const SPANS=[.79,5.6,4.4,10.,2.25]
const TECH=["拂袖花潮","隔空摄魂","花海震荡","移形花障"]
var li=false
var showpiece=false
var form_age=99.
var snared=0.
var bound=0.
var stacks=0
var zone=0.
var shield=0.
var action_time=0.
# Catch a deliberate press during the recovery of a throw, including
# the short interval between the seal gesture and actual brick contact.
var buffered=-1
var grace_left=0.
var win_clock=0.
var chain_pulse=0.
var hit_delay=0.
var emanation=0.
var last_skill=-1
var refills=0
var scores=[0,0,0,0]
# The flower memory is a compact melee set. Only Tianyi uses sky distances.
const SKY_RADIUS=480.
const SKY_HEIGHT=156.
const BLINK=212.
var anchor=Vector3.ZERO
var in_memory=false
var crossings=0

var deployed=true
var settle=0.
var dodge_hold=0.
var volley_index=0
const Q_GAP=.102

func toggle_flight():
 if phase!=DUEL or apex>0.:return
 deployed=!deployed
 var gear="牌印环绕" if li else "风雷翅与飞剑"
 info(gear+("展开" if deployed else "收起　·　移速降低"),.95)

func fly_speed(_boost):
 if li:return 9.6 if deployed else 6.2
 return 128. if deployed else 48.

func focus(snap=false,dt=.05):
 # Aim belongs to the simulation. The independent boom eases into this heading.
 if li or !auto_aim:
  super.focus(snap,dt)
  return
 var d=enemy-p
 if Vector2(d.x,d.z).length()>.05:angle=atan2(-d.x,-d.z)
 elevation=clampf(asin(clampf(d.normalized().y,-1.,1.)),-1.52,1.52)

func input_axis(axis,keys):
 if li or !auto_aim or (keys&DASH and cooldown[4]<=0. and !(previous&DASH)):return axis
 var distance=Vector2(enemy.x-p.x,enemy.z-p.z).length()
 # Keep a stopping distance when holding W and slow the orbit at short range.
 var speed_limit=128. if deployed else 72.
 var out=axis
 out.x*=minf(1.,maxf(9.,distance*.99)/speed_limit)
 if out.z<0.:
  out.z*=minf(1.,maxf(0.,distance-10.)*3.4/speed_limit)
 if !is_zero_approx(out.y):out.y*=minf(1.,.32+maxf(0.,distance-12.)*.011+absf(enemy.y-p.y)*.018)
 return out

func launch(i,dmg,part,span):
 if i!=1:
  super.launch(i,dmg,part,span+.076 if i==0 else span)
  return
 # All 36 leave orbit, but each group of twelve passes the ward separately.
 var first=(.397 if part==7 else .552)+clampf((p.distance_to(enemy)-32.)/520.,0.,.68)
 var home=.74+first*.29
 var waves=[38.,54.,82.] if part==7 else [20.,29.,47.]
 volley_index=0
 for row in 3:pending.append([first+row*Q_GAP,i,waves[row],part])
 rain_return=first+Q_GAP*2.+home
 recall=rain_return
 events.append(["volley" if part==7 else "rain",p,enemy,0,part,first,home,Q_GAP])

func step_length():return super.step_length() if li else BLINK
func lock_range():return super.lock_range() if li else 1000.

func inside_sky(at,radius):
 var horizontal=Vector3(at.x,0.,at.z).limit_length(radius)
 horizontal.y=clampf(at.y,-1.58,SKY_HEIGHT)
 return horizontal

func constrain_flight(old):
 if li:
  super.constrain_flight(old)
  return
 if old.distance_to(p)>10.:
  p=old+old.direction_to(p)*BLINK
  dodge_hold=.48
  auto_aim=true
  speed=Vector3.ZERO
 p=inside_sky(p,SKY_RADIUS)
 if auto_aim:focus(true)

func constrain_enemy(point):
 return super.constrain_enemy(point) if li else inside_sky(point,SKY_RADIUS-6.)

func drift_enemy(dt):
 if retaliation>0.:return
 if li:
  super.drift_enemy(dt)
  return
 if settle>0.:return
 var d=p-enemy
 var flat=Vector3(d.x,0.,d.z)
 var n=flat.normalized() if flat.length()>.01 else Vector3.BACK
 var side=n.cross(Vector3.UP)
 var late=life<=MAX_HP*.5
 var orbit=sin(.69*t+.31)*minf(6.2 if late else 4.6,flat.length()*.24)
 var approach=clampf((flat.length()-(22.+5.*sin(.71*t)))*.62,-6.4,14. if late else 10.)
 var climb=clampf((p.y+2.3+2.*sin(t*.97)-enemy.y)*.69,-6.,6.)
 var velocity=(n*approach+side*orbit+Vector3.UP*climb).limit_length(15. if late else 11.)
 enemy+=velocity*dt*smoothstep(.0,.43,t)

func veil_step():
 var old=enemy
 var late=life<=MAX_HP*.5
 var step=(36.+float((crossings*7)%13)) if late else (9.+float((crossings*3)%6))
 var flat=Vector3(old.x-p.x,0.,old.z-p.z)
 var aim=flat.normalized() if flat.length()>.01 else Vector3.FORWARD.rotated(Vector3.UP,angle)
 var side=aim.cross(Vector3.UP)*(-1. if crossings%2 else 1.)
 # Score displacements from the previous position, never a new point around Han.
 # Keep the landing in the forward hemisphere and avoid blinking further away.
 var best=-INF
 for i in 32:
  var a=TAU*i/32.
  var ray=(side*cos(a)+aim*sin(a)+Vector3.UP*(.10 if crossings%2==0 else -.087)).normalized()
  var site=constrain_enemy(old+ray*step)
  var offset=Vector3(site.x-p.x,0.,site.z-p.z)
  var yaw=aim.angle_to(offset.normalized())
  var goal=clampf(flat.length()-step*.4,32. if late else 17.,46. if late else 26.)
  var cost=absf(goal-offset.length())*.72
  cost+=maxf(0.,yaw-(.54 if late else .36))*130.+maxf(0.,8.-offset.length())*8.
  cost+=maxf(0.,step-old.distance_to(site))*3.8
  var score=ray.dot(side)*5.-cost
  if score>best:
   best=score
   enemy=site
 crossings+=1
 settle=.87 if late else 1.15
 events.append(["veil_step",old,enemy,0])
 recoil=Vector3.ZERO
 if auto_aim:focus(true)
 face=forward()
 locked=face.dot((enemy-p).normalized())>.707

func change_space():
 if li:
  in_memory=p.length()>15. or enemy.length()>18. or p.distance_to(enemy)>16. or p.y>7.4
  if !in_memory:return
  anchor=p
  var vector=enemy-p
  var to=Vector3(vector.x,clampf(vector.y,-2.,3.),vector.z).normalized()
  if Vector2(to.x,to.z).length()<.38:to=Vector3.FORWARD.rotated(Vector3.UP,angle)
  p=Vector3(0.,0.,5.)
  enemy=p+to*clampf(vector.length(),3.,11.)
  enemy.y=clampf(enemy.y,-1.,4.)
  mark=p+(mark-anchor).limit_length(18.)
  flower_origin=p+(flower_origin-anchor).limit_length(2.)
 elif in_memory:
  var offset=anchor-Vector3(0.,0.,5.)
  p=inside_sky(p+offset,SKY_RADIUS)
  enemy=constrain_enemy(enemy+offset)
  mark+=offset
  parry_origin+=offset
  counter_end+=offset
  grasp_from+=offset
  flower_origin+=offset
  in_memory=false
 else:return
 speed=Vector3.ZERO
 recoil=Vector3.ZERO
 focus(true)
 face=forward()
 locked=true

func _init():
 p=Vector3(-.7,0.,8)
 enemy=Vector3(.68,0.,-2.5)
 delay=2.1
 focus(true)
func transform_form():
 if phase!=DUEL:return false
 if apex>0.:
  waiting_swap=!waiting_swap
  return false
 waiting_swap=false
 sword_request=0.
 armed=false
 riposte=0.
 blade_queue=0.
 last_cut=-9.
 li=!li
 change_space()
 clear_flight()
 form_age=0.
 # Keep health, spirit, cooldowns and fatigue. Han's launched ice still lands.
 # Li releases his channelled spells when the form is dismissed.
 charge=0.
 volley=0.
 held_lock=false
 pursuit=0.
 buffered=-1
 action_time=0.
 for i in 4:
  var old=cooldown[i]
  cooldown[i]=dormant[i]
  dormant[i]=old
 # Leaving an unfinished seal lets the opponent break free.
 if not li:
  pending=pending.filter(func(a):return a[3]<8)
  if bound>0.:disperse()
  dragon=0.
  disengage=0.
  zone=0.
  broken=false
 events.append(["change",p,p,0])
 info("化形　·　李化元" if li else "复归　·　韩立",1.)
 return true

func radius():
 if !li:return [14.,19.,26.,22.][attack%4]
 return [2.85,3.83,4.4,3.2][attack%4]+(.35 if life<=MAX_HP*.5 else 0.)
func exposed():
 if attack%4==0:
  var v=(mark-enemy).normalized()
  return Geometry3D.get_closest_point_to_segment(p,enemy,mark+v*5.).distance_to(p)<radius()*.72
 return p.distance_to(mark)<radius()

func danger(dt):
 if reply>0.:
  # Resolve after motion, including a dodge pressed on the last frame.
  if chilled>0. or phase!=DUEL:
   reply=0.
   return
  reply=maxf(0.,reply-dt)
  if reply<=0.:release_palm()
  return
 if armed or riposte>0. or grip>0.:return
 if phase!=DUEL or chilled>0. or stun>0. or bound>0. or retaliation>0.:return
 for item in pending:
  if item[3]==11 or (item[3]==10 and broken):return
 if warning<=0.:
  delay-=dt
  if delay<=0:
   mark=p
   windup=[.98,1.17,1.06,1.16][attack%4]-(.18 if life<MAX_HP*.5 else 0.)
   warning=windup
   events.append(["warn",enemy,p,attack%4])
  return
 warning=maxf(0.,warning-dt)
 if warning>0.:return
 var n=attack%4
 events.append(["petals",enemy,mark,n])
 if inv>0. or not exposed():
  dodged+=1
  if t-evade<=.49:
   restore(14.)
   countered+=1
   if li:
    gain(12.)
    stacks=mini(6,stacks+2)
   info("踏过花影　·　回灵",.8)
 elif zone>0.:
  zone=0.
  events.append(["guard",p,p,0])
  info("金轮挡下花雨",.84)
 else:
  wound([10,12,15,14][n],n)
  if n==1:
   snared=1.42
   speed=(enemy-p).normalized()*18.
  if n==2:speed+=(p-enemy).normalized()*11.
  if n==3:qi=maxf(qi-12.,0.)
  info(["花刃穿身","魅丝缠身　·　E 解开","落英爆发","幻境侵扰　·　失去灵力"][n],.9)

 if !li:
  if n==0 or n==2:veil_step()
  if n==3:shield=2.3
 elif n==3:
  var arc=(p-enemy).normalized().rotated(Vector3.UP,1.85)
  enemy=(p-arc*9.).limit_length(19.)
  shield=2.3
 attack+=1
 delay=.83 if life<=MAX_HP*.5 else 1.27
 if !li:delay+=.43

func art(i):
 if action_time>.0 or cooldown[i]>.0001:return
 if not locked:
  if not previous&(1<<i):info("按 F 或左键追踪云露",.6)
  return
 if qi<FEES[i]:
  if not previous&(1<<i):info("灵力不足　·　金砖命中回灵",.69)
  return
 if i in [1,3] and !unlocked():
  info("近身剑命中三次可祭出金牌　%d / 3"%edge,.79)
  return
 if reply>0. and i!=1:return
 if retaliation>0. and i==0:return
 if i==0 and p.distance_to(enemy)>17.:
  info("靠近至 17 米内突进",.55)
  return
 if bound>0. and i!=2:
  info("趁花障未稳　·　按右键唤金蛟",.51)
  return
 if dragon>0.:return
 var cost=FEES[i]
 qi-=cost
 cooldown[i]=SPANS[i]
 action_time=[.396,.74,.96,1.17][i]
 var damage=[18.,104.,72.,98.][i]
 var span=[.31,.93,1.54,LOCK_SPAN][i]
 if i==0:
  slash=3 if riposte>0. else ((slash+1)%3 if slash<3 and t-last_cut<1.19 else 0)
  riposte=0.
  armed=slash==2 and warning<=0. and chilled<=0. and stun<=0. and life>22.
  if armed:events.append(["catch",enemy,p,0])
  # Shift the line of attack rather than hovering in the same two spots.
  stance_span=CONTACT[slash]
  auto_aim=true
  stance_time=stance_span
  stance_step=Vector3.RIGHT.rotated(Vector3.UP,angle)*[.208,-.294,.17,-.094][slash]
  blade_queue=0.
  last_cut=t
  damage=STROKES[slash]
  span=CONTACT[slash]
  pursuit=span

  cooldown[0]=[.48,.48,.79,.65][slash]
  action_time=cooldown[0]-.051
  focus(true)
  face=forward()
 elif i==1:
  zone=2.45
  if reply<=0.:riposte=0.
 elif i==2:
  riposte=0.
  broken=bound>0.
  if broken:
   damage+=164.
   rewards+=1
   bound=0.
   note_time=0.
  dragon=span
  disengage=.327
  inv=maxf(inv,.21)
 elif i==3:
  riposte=0.
  broken=false
  disengage=.374
  warning=0.
  damage+=stacks*26.
  # Three opposing packs close in succession. Only the last hit seals.
  var first=floorf(damage*.24)
  pending.append([CLAMPS[0],3,first,13])
  pending.append([CLAMPS[1],3,first,14])
  damage-=2.*first
  info("金砖合围　·　%d 印"%stacks,1.25)
  stacks=0
 events.append([["steel","wheel","fist","prison"][i],p,enemy,damage,slash,span])
 pending.append([span,i,damage,8+i])
 scores[i]+=1
 last_skill=i
 cast=.31

func hurt(i,dmg,part):
 if shield>0. and part not in [6,10,11,12,13,14]:dmg=roundf(dmg*.48)
 if part==8:
  if p.distance_to(enemy)>3.1:
   armed=false
   last_cut=-9.
   events.append(["miss",enemy,p,0])
   info("剑锋落空",.49)
   return
  sword_hits+=1
  edge=mini(3,edge+1)
  if sword_hits==3 and !armed:info("剑势已成　·　Q 金牌阵　R 合围",1.14)
  restore(3.)
  gain(4.)
  stacks=mini(6,stacks+1)
  if armed and chilled<=0. and stun<=0.:
   dmg=roundf(dmg*.65)
   take_blade()
  else:
   if slash==3:
    returns+=1
    gain(7.)
    stun=.51
    delay=.68
    warning=0.
   events.append(["edge",p,enemy,slash])
  armed=false
 if part==9:
  gain(8.)
  stacks=mini(6,stacks+1)
 if part==10:
  gain(21. if broken else 7.)
  shield=0.
  dragon=0.
  if broken:delay=1.06
 if part==11:
  gain(12.)
  shield=0.
  warning=0.
  delay=.94
  bound=2.58
  recoil=Vector3.ZERO
 if i==1 and part in [4,7]:
  var seq=volley_index
  volley_index+=1
  # Only the last charged wave interrupts. Record a contact index for the FX.
  var slot=events.size()
  super.hurt(i,dmg,4 if seq<2 else part)
  events[slot][4]=part
  events[slot].append(seq)
  if seq==2:recoil+=(enemy-p).normalized()*(13. if part==7 else 8.)
 else:super.hurt(i,dmg,part)
 if part>=8:recoil=Vector3.ZERO
 if part==8 and reply<=0.:
  recoil=(enemy-p).normalized()*[2.1,3.5,6.,10.][slash]
 if part==6:
  reply=0.
  if grip>0.:
   grip=0.
   snared=0.
  armed=false
 if phase==BURST:
  grip=0.
  snared=0.
  note_time=0.
  reply=0.
  armed=false
  riposte=0.
  warning=0.
  bound=0.
  shield=0.
 elif life<=MAX_HP*.5 and note.begins_with("血尸"):info("云露　·　花影重重")

func duel(dt,keys,axis):
 if phase!=DUEL:return
 dt=minf(dt,.05)
 form_age+=dt
 settle=maxf(0.,settle-dt)
 dodge_hold=maxf(0.,dodge_hold-dt)
 blade_queue=maxf(0.,blade_queue-dt)
 snared=maxf(0.,snared-dt)
 if apex>0.:
  sword_movie(dt)
  return
 for i in 4:dormant[i]=maxf(0.,dormant[i]-dt)
 riposte=maxf(0.,riposte-dt)
 dragon=maxf(0.,dragon-dt)
 if retaliation>0.:
  retaliation=maxf(0.,retaliation-dt)
  if retaliation==0.:
   burst_back()
   if phase!=DUEL:return
 if bound>0.:
  bound=maxf(0.,bound-dt)
  if bound==0.:disperse()
 var in_grip=grip>0.
 if in_grip:
  grip_step(dt,keys,axis)
  if phase==LOST:return
  if grip>0.:
   axis=Vector3.ZERO
   keys=0
 if disengage>0.:
  var away=(p-enemy).normalized()
  if keys&DASH:disengage=0.
  elif p.distance_to(enemy)<9.7:
   p=p.lerp(enemy+away*9.7,minf(1.,dt/maxf(.01,disengage)))
   focus(true)
  disengage=maxf(0.,disengage-dt)
 if pursuit>0.:
  if keys&DASH and cooldown[4]<=0. and not (previous&DASH):
   pursuit=0.
   stance_time=0.
  elif snared<=0.:
   var d=enemy-p
   # Reserve the wind-up, then close the last metres before the contact beat.
   var range_m=1.97 if armed else 1.81
   var move=d.length()-range_m
   var k=1.-pursuit/CONTACT[slash]
   var next=k+dt/CONTACT[slash]
   var progress=smoothstep(.16,.877,k)
   var step=(smoothstep(.16,.877,next)-progress)/maxf(.00001,1.-progress)
   p+=d.normalized()*move*(1. if progress>=.999 else step)
   if k<.81:
    p-=stance_step*(smoothstep(.12,.82,next)-smoothstep(.12,.82,k))*.94
   speed=Vector3.ZERO
   focus(true)
  pursuit=maxf(0.,pursuit-dt)
 shield=maxf(0.,shield-dt)
 action_time=maxf(0.,action_time-dt)
 zone=maxf(0.,zone-dt)
 if keys&DASH and cooldown[4]<=0.:snared=0.
 if channel():stun=maxf(stun,.09)
 if (li and (pursuit>0. or armed or riposte>0. or t-last_hit<.165)) or reply>0. or grip>0.:
  # Keep the guard rooted. Use the base movement override, not the stun flag:
  # a mage already casting must still finish that spell.
  lunge=dt
  striking=enemy
  if li and stance_time>0. and warning<=0.:
   var before=1.-stance_time/stance_span
   striking+=stance_step*(smoothstep(.13,.85,before+dt/stance_span)-smoothstep(.13,.85,before))
  if reply>0.:
   var pressure=1.-reply/REPLY
   if inv<=0.:
    var next_pressure=pressure+dt/REPLY
    p+=intercept*.78*(smoothstep(.046,.332,next_pressure)-smoothstep(.046,.332,pressure))
   striking=parry_origin+intercept*(.65*smoothstep(.38,.97,pressure)-.108*sin(PI*pressure))
   # Pull along the committed axis. Moving across it remains safe.
   if threatened() and p.distance_to(enemy)>2.19 and inv<=0.:
    p-=intercept*dt*1.54*smoothstep(.11,.77,pressure)
 stance_time=maxf(0.,stance_time-dt)
 if li and reply>0. and keys&DASH and !(previous&DASH) and cooldown[4]<=0.:
  sidestep(axis)
 # Sample a last-frame guard before the base movement resolves the palm.
 if li and reply>0. and reply<=dt and !bool(keys&DASH) and (keys&(RAIN|GATHER) or buffered==1):
  if cooldown[1]<=0. and action_time<=0. and locked and qi>=FEES[1]:
   art(1)
   buffered=-1
 var prev=previous
 var input=keys&~SPRINT if not li else keys&DASH
 super.step(dt,input,input_axis(axis,keys)*(.21 if snared>0 else 1.))
 if li:p.y=clampf(p.y,-1.86,7.4)
 enemy.y=maxf(enemy.y,-1.58)
 if not li or phase!=DUEL or in_grip:return
 previous=prev
 if keys&DASH or !locked or channel() or (keys&(RAIN|VOLT|FROST|GATHER|APEX)):
  blade_queue=0.
 elif keys&SWORD and !(prev&SWORD) and cooldown[0]<.146 and reply<.14:
  blade_queue=.165
 sword_request=maxf(0.,sword_request-dt)
 if keys&DASH or not locked:sword_request=0.
 if reply<=0. and (keys&APEX or sword_request>0.):
  ascend()
  previous=keys
  return
 var request=3 if keys&FROST else (1 if (keys&RAIN or keys&GATHER) else (2 if keys&VOLT else -1))
 var enclosing=false
 for item in pending:
  if item[3]==11:enclosing=true
 grace_left=maxf(0.,grace_left-dt)
 if grace_left<=0. or keys&DASH or !locked:buffered=-1
 if request>0 and locked and not keys&DASH and cooldown[request]<=.31 and (reply<=0. or request==1):
  buffered=request
  grace_left=.46 if reply>0. and request==1 else .31
 if reply>0. and buffered!=1:buffered=-1
 if buffered>0:
  if action_time<=0. and cooldown[buffered]<=.0001 and !(buffered==2 and enclosing):
   art(buffered)
   buffered=-1
 elif request>0 and !locked:art(request)
 elif (keys&SWORD or blade_queue>0.) and not enclosing and bound<=0. and !(keys&DASH):art(0)
 previous=keys

func pilot():
 auto_aim=true
 var keys=0
 var axis=Vector3.ZERO
 if t>1. and form_age>.76:
  if li:
   keys=SWORD
   if p.distance_to(enemy)>15.5:axis.z=-1.
   if unlocked() and cooldown[1]<=0. and qi>=58. and stacks>=3:keys=RAIN
   if bound>1.57 or retaliation>0.:keys=0
   if unlocked() and stacks>=4 and cooldown[3]<=0. and cooldown[2]<1. and qi>=48.:keys=FROST
   if bound>.1 and bound<1.57 and qi>=14.:keys=VOLT if failures>0 else 0
   if will>=100. and !channel() and retaliation<=0.:keys=APEX
   if reply>0.:
    keys=0
    if reply<.48 and zone<=0. and !(parries==2 and returns>0 and cooldown[4]<.6):
     if cooldown[4]<=0.:keys=DASH
     elif cooldown[1]<=.1:keys=RAIN
   elif grip>0.:
    keys=0
    if grip<.326:keys=DASH if cooldown[4]<=0. else RAIN
   elif riposte>0.:keys=SWORD
  else:
   keys=SWORD
   if t>4. and frost_casts==0 and qi>46.:keys=FROST
   elif chilled>0. and chilled<1.36:keys=VOLT
   elif cooldown[1]<=0. and qi>56. and !held_lock:keys=GATHER
 if warning>0. and warning<.35 and not zone and exposed() and cooldown[4]<=0.:
  axis.x=-1. if p.dot(Vector3.RIGHT.rotated(Vector3.UP,angle))>0 else 1.
  keys|=DASH
 if p.distance_to(enemy)>23. and axis.x==0.:axis.z=-1.
 return [keys,axis]
