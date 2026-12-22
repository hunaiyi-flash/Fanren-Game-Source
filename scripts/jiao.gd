extends RefCounted
# Segments follow a travelling spline. Local -Z is the dragon's nose.
const F=preload("res://scripts/forge.gd")
const X=Vector3.RIGHT
const U=Vector3.UP
const Z=Vector3.BACK
const gilt=Color("da9338")
const dark=Color("783914")
const light=Color("ffdc78")
const pale=Color("fff4c5")
const body_count=62
const crest=preload("res://scripts/dragon_crest.gd")
var head
var body
var jaw
var root=Node3D.new()
var mat=ShaderMaterial.new()
var origin=Vector3.ZERO
var age=-1.
var up=U
var previous_dir=-Z
var spine=PackedVector3Array()
var ridges=PackedVector3Array()
var direction=Vector3.FORWARD
var early=true
var span=1.
var forward=Vector3.FORWARD
var side=Vector3.RIGHT
var width_axis=Vector3.RIGHT
var horizon_axis=Vector3.FORWARD

func branch(m,p,q,r,t,w,c):
 var b=p
 for i in range(1,10):
  var u=i/9.
  var e=p.bezier_interpolate(q,r,t,u)
  m.tube(b,e,w*(1.-u+.135),w*(1.-u+.035),c,7)
  b=e
func make(sc,court):
 court.add_child(root)
 mat.shader=preload("res://art/sunmetal.gdshader")
 var m=F.new()
 crest.face(m)
 for s in [-1.,1.]:
  var h=X*s
  for i in 7:
   var a=.149+i*.064
   branch(m,h*.272+U*(a-.31)-Z*.19,h*.416+U*(a-.22),h*.59+U*(a-.33)+Z*.182,h*(.48+.028*i)+U*(a-.19)+Z*(.51+.064*i),.092,light if i%2==0 else gilt)
  # Forked antlers, swept ears, whiskers and two rows of fangs.
  var p=h*.228+U*.294+Z*.042
  branch(m,p,p+h*.246+U*.416,p+h*.375+U*.276+Z*.6,p+h*.819+U*.412+Z*.99,.117,gilt)
  branch(m,p+h*.178+U*.187+Z*.17,p+h*.34+U*.34,p+h*.233+U*.45,p+h*.392+U*.511+Z*.15,.063,light)
  branch(m,p+h*.35+U*.284+Z*.445,p+h*.59+U*.281+Z*.45,p+h*.621+U*.29+Z*.48,p+h*.82+U*.281+Z*.61,.066,light)
  branch(m,p+h*.53+U*.325+Z*.69,p+h*.664+U*.463+Z*.777,p+h*.72+U*.536+Z*.699,p+h*.78+U*.638+Z*.724,.054,pale)
  for j in 4:
   var orig=h*(.312+.026*j)+U*(.201-.084*j)+Z*.11
   branch(m,orig,orig+h*.311+U*.1,orig+h*.279+U*.058+Z*.54,orig+h*.397-U*(j*.082)+Z*1.021,.041,light)
 for i in 6:
  var p=U*(.27+i*.021)+Z*(i*.108-.15)
  m.tube(p,p+U*.215+Z*.32,.103,.002,light if i%2 else gilt,8)
 head=sc.obj(m.upload(),mat,Vector3.ZERO,root)
 crest.chin(m)
 jaw=sc.obj(m.upload(),mat,Vector3.ZERO,head)
 crest.coat(m)
 var mesh=m.upload()
 mesh.surface_set_material(0,mat)
 body=court.backdrop.batch(mesh,body_count,root)
 reset()

func reset():
 age=-1.
 root.hide()
func summon(p,b,duration):
 origin=p
 forward=(b-p).normalized()
 side=forward.cross(U).normalized()
 if side.length_squared()<.1:side=X
 width_axis=side
 horizon_axis=U.cross(side).normalized()
 span=duration
 age=0.
 early=true
 spine.clear()
 ridges.clear()
func path(u,dest):
 # A long backswing coils behind Li, a banking pass brings the snout
 # toward the lens, and the final dive still has speed on the impact frame.
 var curl=7.63*u-2.255
 var s=maxf(0.,(u-.337)/.663)
 var travel=s*s*(1.81-.81*s)
 var lift=1.-smoothstep(.49,1.,u)
 var crest=sin(PI*clampf((u-.18)/.82,0.,1.))
 var arc=1.-smoothstep(.49,.986,u)
 var trail_back=smoothstep(.0,.36,-u)
 return origin.lerp(dest,travel)+width_axis*(2.37*sin(curl-.57)*arc-.77*sin(travel*TAU))+horizon_axis*((.76+2.03*cos(curl))*arc-3.13*trail_back)+U*((1.85+1.26*sin(curl+.3))*lift+crest*1.48-1.95*trail_back)
func frame(n,dt):
 # Carry the roll from frame to frame. Switching world-up at the zenith
 # used to flip the antlers and the entire belly in one frame.
 if early:
  up=U if absf(n.y)<.92 else side
  previous_dir=n
  early=false
 var transport=Quaternion(previous_dir,n)
 up=transport*up
 previous_dir=n
 var horizon=U-n*n.y
 if horizon.length_squared()>.065:
  var twist=clampf(up.signed_angle_to(horizon.normalized(),n),-1.15,1.15)
  up=up.rotated(n,twist*minf(.28,dt*5.2))
 up=(up-n*n.dot(up)).normalized()
 if up.length_squared()<.9:up=side if absf(side.dot(n))<.9 else forward
 return Basis.looking_at(n,up)

func mane(sc,c,a,rot,size,force):
 # Free ends lag farther behind the jaw than the roots during a turn.
 for k in [-1.,1.]:
  for j in 2:
   var strand=PackedVector3Array()
   var last=a+rot*Vector3(.181*k,.039,-.773)*size
   strand.append(last)
   for i in range(1,21):
    var f=i*.05
    var delay=f*(1.1+.36*j)
    var wave=age*8.2-delay*5.6+j*1.54+k
    var v=Vector3(k*(.181+f*1.462+.16*sin(PI*f)*sin(wave)),.039+.186*sin(TAU*f+j*PI)+f*(.14+.287*cos(wave)),-.773+f*f*(2.26-j*.52))
    var p=a+rot*v*size
    strand.append(p)
    sc.line(last,p,(.014-.011*f)*size,Color(pale,force),.86)
    last=p
   c.trail.trail(strand,.023*size,light,.92*force)
   for i in [4,9,14]:
    var path=PackedVector3Array()
    for l in 11:
     var f=l*.1
     var source=Vector3(k*(.286+i*.009),.09+i*.015,.106)
     var tail=Vector3(k*(.526+.09*j),.234-.54*j+.21*sin(11.*age-4.*f+i),1.11+.07*i)
     path.append(a+rot*(source+tail*f+U*.14*sin(PI*f))*size)
    c.trail.trail(path,.046*size,light,.73*force)
  var flare=a+rot*Vector3(k*.83,.69,.86)*size
  c.combat.pressure.veil(sc,flare,.92*size,.7*size,.43*force,2.,k*age)
 var eye=a+rot*Vector3(0.,.042,-.84)*size
 var power=smoothstep(.66,1.24,age)*(1.-smoothstep(1.43,1.61,age))
 sc.glow(eye,pale,.45*size,power*.432)
func update(sc,court,g,dt):
 root.hide()
 if age<0. or not g.li:return
 age+=dt
 var u=age/span
 if u>=1.18:
  reset()
  return
 root.show()
 var a=path(u,g.enemy)
 var dir=(a-path(u-.013,g.enemy)).normalized()
 if dir.length_squared()<.5:dir=forward
 # Lead the descending curve with the eyes instead of the chin.
 var bank=smoothstep(.22,.398,u)*(1.-smoothstep(.449,.731,u))
 var aim=(width_axis*.86+horizon_axis*.43-U*.096).normalized()
 dir=dir.slerp(aim,bank*.76).normalized()
 var strength=smoothstep(0.,.176,u)*(1.-smoothstep(.953,1.17,u))
 var size=(1.36+.176*smoothstep(.26,.51,u))*strength
 var rot=frame(dir,dt)
 direction=dir
 mane(sc,court,a,rot,size,strength)
 head.transform=Transform3D(rot*Basis.from_scale(Vector3.ONE*size),a)
 jaw.rotation.x=-.085-.55*smoothstep(.186,.42,u)+.44*smoothstep(.466,.619,u)-.584*smoothstep(.657,.892,u)+.39*smoothstep(.915,1.,u)
 for s in [1.,-1.]:
  var horn=a+rot*Vector3(.851*s,.639,.8)*size
  for j in 5:
   var tail=rot*Vector3(s*(.29+j*.068),.21+.14*sin(age*12.+j),.76+j*.124)
   var bow=rot*Vector3(s*.111,sin(j+age*9.)*.131,0.)
   court.trail.arc(horn,horn+tail*size,bow,.045,light,.39*strength)
  sc.glow(horn,light,.599*size,.25*strength)
  sc.glow(a+rot*Vector3(s*.43,.186,-.426)*size,light,.145*size,.52*strength)
 mat.set_shader_parameter("time",age)
 mat.set_shader_parameter("force",.08+.09*sin(u*PI))
 mat.set_shader_parameter("reptile",true)
 spine.clear()
 ridges.clear()
 var last=a
 var cursor=u
 var ridge=rot.y
 for i in body_count:
  var f=i/float(body_count)
  var w=.266*(1.-.951*f**1.72)*(1.+.29*exp(-f*18.))
  var depth=w*1.14
  var delta=depth/clampf(path(cursor,g.enemy).distance_to(path(cursor-.01,g.enemy))*100.,6.,45.)
  cursor-=delta
  var p=path(cursor,g.enemy)
  var wave=sin(f*PI)**1.5*smoothstep(0.,.36,u)
  p+=U*((sin(f*6.94-u*7.4)-.17)*wave*.63)+side*(wave*.98*sin(f*6.+u*3.44))
  var d=(last-p).normalized()
  if d.length_squared()<.5:d=forward
  if absf(d.dot(ridge))>.97:ridge=X if absf(d.x)<.96 else U
  var b=Basis.looking_at(d,ridge)
  ridge=b.y
  spine.append(p)
  ridges.append(ridge*w)
  body.set_instance_transform(i,Transform3D(b*Basis.from_scale(Vector3(w*size,w*size,last.distance_to(p)*1.38*minf(1.,size))),(last+p)*.5))
  if i%5==0:
   sc.glow(p,light,1.56*size,.082*strength)
   court.trail.arc(p,p+b.y*.23+b.z*.84,b.y*.21,.086,light,.74*strength)
  last=p
 sc.glow(a,light,2.65*size,.105*strength)
 var throat=a+rot*Vector3(0,-.182,-.592)*size
 var breath=strength*smoothstep(.57,.91,u)
 sc.glow(throat,pale,.77*size,.71*breath)
 for sign_x in [-1.,1.]:
  var eye=a+rot*Vector3(sign_x*.421,.15,-.45)*size
  var beam=rot*Vector3(sign_x,0.,.36)*size
  sc.line(eye,eye+beam*.349,.022,Color(pale,.81*strength))
  sc.glow(eye,light,.369*size,.68*strength)
  # Long tapered streamers sweep from the swept ears back into the nape.
  for j in 9:
   var plume=PackedVector3Array()
   var root_point=a+rot*Vector3(sign_x*.389,.072+j*.022,.048)*size
   for n in 17:
    var t=n/16.
    var id=mini(61,roundi(t*(8.+j*.955)))
    var v=ridges[id].normalized()
    var tangent=(spine[id]-spine[mini(61,id+1)]).normalized()
    var out=tangent.cross(v)*sign_x
    var height=.227+.15*sin(11.*age+j*.69-t*6.)+j*.043
    var lip=v*height+out*(.51+sin(t*PI)*.44)
    var tip=spine[id]+lip*size*(1.-t*t)
    plume.append(root_point.lerp(tip,smoothstep(0.,.44,t)))
   court.trail.trail(plume,(.049+.009*(j%3))*size,light if j%3 else pale,.42*strength)
 # Golden threads spiral from the nape down the back instead of a rigid halo.
 for s in [-1.,1.]:
  var filament=PackedVector3Array()
  for j in range(1,body_count-1):
   var ray=(spine[j-1]-spine[j+1]).normalized()
   var normal=ridges[j]
   var cross=ray.cross(normal)
   var ripple=sin(.356*j-11.*age)
   var q=spine[j]+size*(normal*(1.09+.27*ripple)+cross*s*(.51+.54*ripple))
   filament.append(q)
   if j%3==1:
    var fire=q+normal*.29
    sc.line(fire,fire-ray*(.24+.194*ripple),.013,Color(pale,(.62+.31*ripple)*strength))
  court.trail.trail(filament,.052*size,light,.54*strength)
 for j in 83:
  var f=fposmod(j*.38197+age*.811,1.)
  var n=mini(body_count-2,int(f*body_count))
  var ray=(spine[n]-spine[n+1]).normalized()
  var v=ridges[n].rotated(ray,j*2.4+age*.96)
  var p=spine[n]+v*(1.53+2.23*sin(f*PI)*sin(f*PI))
  sc.line(p,p-ray*(.044+.199*f),.009+.011*f,Color(pale,strength*(1.-f)))
 if u>.763:
  var charge=smoothstep(.763,.968,u)
  var pos=g.enemy+U*.19
  var blast=smoothstep(.974,1.18,u)
  court.combat.pressure.veil(sc,pos,2.74+blast*6.9,2.74+blast*6.9,charge*(1.-blast)*1.06,2.)
  for j in 26:
   var v=X.rotated(U,2.4*j)+U*sin(11.*j)
   var land=pos+v*(1.31+4.2*blast)
   var hot=charge*(1.-blast)
   court.trail.arc(land,pos+v*.54,rot.y*.21,.041,light,.74*hot)
   sc.line(land,land+v*.62,.021,Color(pale,hot))
