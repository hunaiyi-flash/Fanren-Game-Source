extends "res://scripts/blades.gd"
# The sky duel and the dome share the render batch only. All launch poses,
# cooldown timing, target smoothing and wake history here are duel-local.
func bind(original):
 flow=original.flow
 swords=original.swords
 for i in 36:
  poses.append([Vector3.ZERO,U,.5])
  tips.append(U)
  cache.append(Vector3.ZERO)

func begin(sc,g,dt,side,aim):
 x=sc.camera.global_basis.x
 y=sc.camera.global_basis.y
 z=sc.camera.global_basis.z
 clock=sc.ticks
 lock=g.enemy
 var rushing=clampf((g.cooldown[4]-1.53)*1.68,0.,1.)
 hands(sc,g)
 var visibility=smoothstep(.0,1.,sc.preface.lens.volume)
 var back=side.cross(U)
 var viewer=(sc.camera.position-sc.hero.position).normalized()
 var center=sc.hero.position+U*.026
 var quiet=visibility<.015 and g.charge<=0.
 for i in 36:
  var row=floori(i/12.)
  var dir=-1. if row==1 else 1.
  var spin=dir*[.82,1.11,.97][row]
  var angle=TAU*(i%12)/12.+clock*spin+row*.236
  var radial=side*cos(angle)+back*sin(angle)
  var tangent=(back*cos(angle)-side*sin(angle))*dir
  var radius=[1.41,1.91,1.62][row]+.025*sin(angle*3.-clock+row)
  var height=(row-1)*.73+.088*sin(angle*2.+row*1.57)+.044*cos(angle+clock+row)
  var pos=center+radial*radius+U*height
  # Bend the near arcs around the silhouette instead of over the hair.
  var near=smoothstep(.36,.98,radial.dot(viewer))
  var lift=[-.43,-.67,.39][row]
  pos+=U*(near*lift)
  var axis=(tangent*.89+U*(.63-.12*row)+radial*.11).normalized()
  if rushing>0.:
   axis=axis.lerp(aim,rushing*.93).normalized()
   pos-=aim*rushing*.66
  var size=(.49+.032*row)*(1.-.34*near)
  if sc.foe.visible:
   var point=(pos+axis*size*.32-sc.camera.position).normalized()
   var focus=(lock-sc.camera.position).normalized()
   size*=lerpf(.18,1.,smoothstep(.077,.186,point.distance_to(focus)))
  if g.charge<=0.:
   size*=visibility
   pos=center.lerp(pos,.18+.82*visibility)
  cache[i]=pos
  tips[i]=axis
  steer(i,pos,axis,maxf(.00001,size))
  if flights.has(i) or quiet or g.charge>0:continue
  if visibility<.9:continue
  var base=pos-axis*size*.37
  var tail=base-tangent*(.451+.069*row)-U*.048-radial*.099
  flow.arc(base,tail,radial*.045,.047,amber if i%4==0 else aqua,.64*(1.-near*.68),5)
  sc.line(pos+axis*size*.92,pos+axis*size*.11,.021,Color(aqua,.34),.72)
  if i%3==1:
   sc.glow(pos+axis*size*.84,aqua,.37,.30)

 if g.charge>0:pack(sc,g)
 fly_slots(sc,dt)
 if quiet and flights.is_empty():swords.visible_instance_count=0
 ready=true


func send(ev):
 var together=ev[0]!="blade"
 var forward=ev[1].direction_to(ev[2])
 var right=forward.cross(U).normalized()
 if right.is_zero_approx():right=X
 var top=right.cross(forward)
 var d=ev[1].distance_to(ev[2])
 var spread=clampf(.48+d*.035,.67,14.)
 for j in (36 if together else 1):
  var id=j
  if !together:
   cursor=(cursor+13)%36
   for n in 36:
    id=(cursor+n)%36
    if !flights.has(id):break
  var source=poses[id] if ready else [ev[1],U,.5]
  var band=floori(id/12.)
  var a=TAU*(id%12)/12.+band*.36+clock*.39
  var radial=right*cos(a)+top*sin(a)
  var curl=top*cos(a)-right*sin(a)
  var hand=1. if id%2 else -1.
  var lift=right*hand*(2.1+.57*ev[4])+top*(1.72+.28*band)
  var dive=top*.55-right*hand*1.8
  var bank=-right*hand*3.4+top*.74
  var end=Vector3.ZERO
  var delay=0.
  var row=0
  if together:
   row=band
   delay=(id%4)*.011
   if ev[4]==7:
    lift=radial*(2.+.53*band)-curl*1.63
    dive=radial*2.1+curl*2.65
   else:
    # The rain crests in three broad ribbons before diving through the ward.
    lift=top*(2.2+band*.62+sin(a)*1.07)+right*cos(a)*(3.36+.4*band)
    dive=right*cos(a+.38)*(4.12+band)+top*(4.9+1.17*band+sin(a)*1.58)-forward*(1.9+cos(a)*1.32)
   end=radial*(.28+.13*band)+right*(band-1)*.25
   bank=radial*(2.2+.53*band)+curl*3.24+right*sin(2.*a)*1.31
  var span=ev[5]+(row*ev[7] if together else 0.)
  var first=source[0]+source[1]*.91+lift*spread+forward*d*.19
  var back=ev[6]+((2-row)*.051+.045*sin(a)-.05 if together else 0.)
  flights[id]={"origin":source[0],"tip":source[1],"size":source[2],"first":first,
   "control":dive*spread-forward*d*.091,"sweep":bank*spread,"goal":ev[2],"end":end,
   "age":0.,"span":span,"lag":delay,"home":back,"row":row,"group":together,
   "fresh":true,"landed":false,"part":ev[4],"history":PackedVector3Array([source[0]]),
   "point":source[0],"axis":source[1],"exit":Vector3.ZERO,"radial":radial}

func hit(ev):
 for id in flights:
  var f=flights[id]
  if f.landed or f.part!=ev[4]:continue
  if f.group and (ev.size()<6 or f.row!=ev[5]):continue
  f.goal=ev[2]
  f.landed=true
  f.fresh=true
  f.age=f.span
  # Preserve the incoming tangent through impact before banking home.
  f.exit=(-f.control*f.home/maxf(.1,f.span-f.lag)).limit_length(2.8+f.origin.distance_to(f.goal)*.081)
  if !f.group:return

func sky_lift():
 if flights.size()!=36 or !flights.has(24):return 0.
 var f=flights[24]
 return sin(PI*clampf(f.age/f.span,0.,1.)) if f.part==4 else 0.

func fly_slots(sc,dt):
 for id in flights.keys():
  var f=flights[id]
  var dock=poses[id]
  if !f.fresh:f.age+=dt
  f.fresh=false
  var returning=f.landed and f.age>f.span
  var left=f.age-f.span
  if returning and left>=f.home:
   flights.erase(id)
   continue
  var v=clampf(left/f.home,0.,1.) if returning else clampf((f.age-f.lag)/(f.span-f.lag),0.,1.)
  if !f.landed:
   # A moving target steers the remaining curve. Never translate the launch
   # point or rebuild the trail when Yun steps across the line of fire.
   var gain=maxf(1.-exp(-dt*11.),smoothstep(.69,.99,v))
   f.goal=f.goal.lerp(lock,gain)
  var at=f.goal+f.end
  var pt=f.origin
  var direction=f.axis
  var blend=1.-smoothstep(.0,.224,v)
  if returning:
   var u=v+v*v*(1.-v)
   var width=1.+clampf((at.distance_to(dock[0])-f.origin.distance_to(at))*.021,0.,5.)
   var bow=f.sweep*width
   var control=dock[0]+bow-dock[1]*.73
   var t0=at+f.exit
   pt=at.bezier_interpolate(t0,control,dock[0],u)
   # Twist the arc away from the incoming lane, preserving both tangents.
   pt+=f.radial.cross(U)*sin(v*PI)*sin(v*PI)*minf(4.,bow.length()*.44)
   blend=smoothstep(.68,.986,v)
  else:
   var u=v*(.69+.31*v)
   pt=f.origin.bezier_interpolate(f.first,at+f.control,at,u)
  var step=f.point.direction_to(pt)
  if !step.is_zero_approx():direction=step
  if f.landed and !returning:direction=(-f.control).normalized()
  var target=direction.lerp(dock[1] if returning else f.tip,blend).normalized()
  if !target.is_zero_approx():
   f.axis=f.axis.slerp(target,clampf(maxf(blend,1.-exp(-dt*28.)),0.,1.)).normalized()
  var scale=clampf(sc.camera.position.distance_to(pt)*.044,1.,14.)
  var size=lerpf((1.02 if f.group else 1.42)*scale,dock[2] if returning else f.size,blend)
  steer(id,pt,f.axis,maxf(size,.00001))
  var path=f.history
  if f.point.distance_squared_to(pt)>.00001:
   path.insert(0,pt)
   var length=clampi(roundi(.126/maxf(.006,dt)),4,18)
   if path.size()>length:path.resize(length)
  f.history=path
  f.point=pt
  var tint=amber if f.row==1 and f.group or f.part==3 else aqua
  var fade=1.-blend
  var w=(.188 if f.group else .312)*scale
  if returning:w*=.74
  flow.trail(path,w,tint,fade*(.8 if f.group else .97))
  sc.line(pt+f.axis*size*.85,pt-f.axis*size*.37,.029*size,Color(white,fade*.86),.86)
  if !f.group or id%6==0:sc.glow(pt,tint,size*(.94 if f.group else 1.44),.54*fade)
