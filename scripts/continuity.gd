extends RefCounted
# Pose-space handoff for the two principals. Keep the final visible sample
# and its angular velocity even when a parry interrupts an unfinished cut.
const FOLLOW={"Lunge":.142,"Backcut":.12,"Sunder":.15,"BindYield":.124,
 "Reprise":.132,"SideSlip":.126,"Hit":.134,"Thrown":.15,
 "BladeCatch":.171,"AdvancingPalm":.15,"CrushPalm":.133,"DrivenBack":.156,
 "Idle":.26,"Fly":.23,"Ward":.19,"Fist":.168}
var ids=PackedInt32Array()
var timing=PackedFloat32Array()
var last=[]
var rate=PackedVector3Array()
var start=[]
var velocity=PackedVector3Array()
var span=0.
var elapsed=0.
var previous_drive=Vector3.ZERO
var start_drive=Vector3.ZERO
var start_rate=Vector3.ZERO
var drive_rate=Vector3.ZERO
var spin=0.
var incline=0.
var pitch_rate=0.
var flowing=false

func setup(sk):
 for i in sk.get_bone_count():
  var key=String(sk.get_bone_name(i))
  if key.begins_with("Cord") or key.begins_with("Lock"):continue
  var drag=1.
  if key.begins_with("Hair"):drag=1.38+.079*int(key.right(1))
  elif key.begins_with("Silk") or key.begins_with("Hem"):drag=1.35
  elif key.begins_with("D"):drag=.92
  elif key in ["Waist","Hip","Chest","Root"]:drag=.87
  ids.append(i)
  timing.append(drag)

func reset():
 last.clear()
 start.clear()
 rate.resize(ids.size())
 rate.fill(Vector3.ZERO)
 drive_rate=Vector3.ZERO
 previous_drive=Vector3.ZERO
 flowing=false
 spin=0.
 incline=0.
 pitch_rate=0.

func begin(action):
 if last.is_empty():return
 start=last.duplicate()
 velocity=rate.duplicate()
 start_drive=previous_drive
 start_rate=drive_rate.limit_length(2.3)
 elapsed=0.
 span=FOLLOW.get(action,.165)
 flowing=true

func pose(sk,dt):
 elapsed+=dt
 if elapsed>=span*1.83:flowing=false
 var init=last.is_empty()
 if init:last.resize(ids.size())
 for j in ids.size():
  var id=ids[j]
  var q=sk.get_bone_pose_rotation(id).normalized()
  var t=span*timing[j]
  if flowing and elapsed<t:
   var u=elapsed/t
   var from=start[j]
   var w=velocity[j]
   if w.length_squared()>.00001:
    from=from*Quaternion(w.normalized(),w.length()*elapsed*(1.-u)*(1.-u))
   q=from.slerp(q,u*u*(3.-2.*u)).normalized()
   sk.set_bone_pose_rotation(id,q)
  if not init and dt>.00001:
   var turn=(last[j].inverse()*q).normalized()
   if turn.w<0.:turn=-turn
   var v=Vector3(turn.x,turn.y,turn.z)*(2./dt)
   rate[j]=rate[j].lerp(v.limit_length(9.),1.-exp(-dt*71.))
  last[j]=q

func face(yaw,angle,elevation,dt):
 if last.is_empty():
  incline=elevation
  spin=0.
  pitch_rate=0.
  return angle
 if dt<=.00001:return yaw
 # Critically damped update on the short arc, including across +/- PI.
 var x=angle_difference(angle,yaw)
 var decay=exp(-25.*dt)
 var k=(spin+25.*x)*dt
 var result=yaw+(x+k)*decay-x
 spin=(spin-25.*k)*decay
 var y=incline-elevation
 k=(pitch_rate+25.*y)*dt
 pitch_rate=(pitch_rate-25.*k)*decay
 incline=elevation+(y+k)*decay
 return result

func drive(raw,dt):
 var p=raw
 if flowing and elapsed<span:
  var w=elapsed/span
  p=(start_drive+start_rate*elapsed*(1.-w)*(1.-w)).lerp(raw,smoothstep(0.,1.,w))
 if dt>.00001:drive_rate=(p-previous_drive)/dt
 previous_drive=p
 return p
