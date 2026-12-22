extends RefCounted
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const GOLD=Color("ffb039")
const WHITE=Color("fff6ce")
const ROSE=Color("f649aa")
const LILAC=Color("ffbcf0")
var life=-1.
var palm=-1.
var cut=0
var at=Vector3.ZERO
var base=Vector3.ZERO
var end=Vector3.ZERO
var force=0.
var roll=0.

func reset():
 life=-1.
 palm=-1.
 force=0.
 roll=0.

func cue(ev):
 if ev[0]=="rip":
  palm=0.
  base=ev[1]+U*.31
  end=ev[2]+U*.31
  return
 life=0.
 cut=4 if ev[0]=="parry" else ev[3]
 force=[.52,.71,.99,1.24,1.05][cut]
 roll=[1.,-1.,.26,.6,-.49][cut]

func point(c,g):
 return c.yun.joint("D10R")+U*.066 if g.armed or g.reply>0. else g.enemy+U*.27

func view(lens,side):
 if life<0. or life>.29:return
 var v=force*exp(-life*13.)
 lens.fov-=v*3.4
 lens.position+=side*roll*.116*v*sin(72.*life)+U*.063*v*sin(98.*life)
 lens.rotate_object_local(Z,.027*v*roll*cos(51.*life))

func draw(sc,c,g,dt):
 var cam=sc.camera.global_basis
 var x=cam.x
 var y=cam.y
 if g.armed or g.reply>0.:
  var hand=point(c,g)
  var wind=clampf(1.-g.reply/g.REPLY,0.,1.) if g.reply>0. else 0.
  var bloom=smoothstep(.13,.366,c.yun.age)*(1.-smoothstep(.16,.59,wind))
  # Lotus shield sits on the raised palm; the petals close into a single
  # charged point before he flicks it down a fixed line.
  var n=(g.p-g.enemy).normalized()
  var basis=Basis.looking_at(n,X if absf(n.y)>.98 else U)
  if bloom>.01:
   c.magic.aura(hand,basis,.94*bloom,ROSE,.95*bloom,1)
   c.magic.aura(hand,cam,.74*bloom,LILAC,.36*bloom,1)
   for j in 9:
    var a=j*TAU/9.+wind*.86
    var d=basis.x*cos(a)+basis.y*sin(a)
    var tangent=n.cross(d)
    var top=hand+d*.727*bloom-n*.139
    for s in [-1.,1.]:
     c.trail.arc(hand,top,tangent*s*.134*bloom+n*.14,.022,LILAC,.6*bloom,8)
  sc.glow(hand,LILAC,.34+wind*.42,.34)
  if g.reply>0.:
   var target=g.counter_end+U*.31
   var src=g.enemy+U*.31
   var axis=(target-src).normalized()
   var lateral=axis.cross(U).normalized()
   for s in [-1.,1.]:
    var shift=lateral*1.46*s
    sc.line(src+shift,target+shift,.009,Color(ROSE,.32),.77)
    var pos=src.lerp(target,fposmod(2.*wind,.999))+shift
    sc.line(pos,pos-axis*.68,.033,Color(LILAC,.76))
   for j in 21:
    var f=fposmod(.328*j+1.96*wind,1.)
    var ang=2.4*j+wind*4.
    var ray=x*cos(ang)+y*sin(ang)
    var pos=hand+ray*(1.-f)*(.77+wind*.69)
    c.petal(pos,.039+.023*f,ang)
    sc.line(pos,pos+ray*.16,.016,Color(ROSE,.74))
   c.magic.aura(hand,cam,.18+wind*.28,LILAC,.54,2)
 if palm>=0.:
  var u=minf(palm/.472,1.)
  var f=1.-u
  var d=(end-base).normalized()
  for j in 8:
   var ray=d.cross(U).normalized().rotated(d,j*TAU/8.)
   var spread=ray*(.33+.6*u)
   var b=base+d*(2.4+5.9*smoothstep(0.,.6,u))+spread
   c.trail.arc(b,base.lerp(b,u*.88),ray*.57,.086,LILAC if j%3==0 else ROSE,.89*f)
   for k in 4:
    var p=base.lerp(b,fposmod(.618*k+j*.33+u*.42,1.))+spread*u
    c.petal(p,.083*f,k+j+u*6.)
  sc.glow(base,LILAC,3.2*f,.74*f)
  palm=palm+dt if u<1. else -1.
 if life<0.:return
 if life==0. or (cut==4 and life<.092 and g.reply>0.):at=point(c,g)
 var t=life
 life=life+dt if t<.412 else -1.
 var flash=exp(-19.*t)
 var f=maxf(0.,1.-t/.379)
 var block=cut==4
 if block and t<.226:
  var edge=c.combat.blade.transform
  var touch=Geometry3D.get_closest_point_to_segment(at,edge.origin,edge*(-Z*1.528))
  var traction=1.-smoothstep(.068,.226,t)
  for i in 6:
   var v=(edge.basis.x*cos(i*2.4)+edge.basis.y*sin(i*2.4))
   var q=touch+edge.basis.z*(.19+.1*sin(i+31.*t))*traction
   c.trail.arc(touch,q,v*.063,.021,WHITE,.85*traction,6)
  sc.glow(touch,WHITE,.34*traction,.57*traction)
 var col=LILAC if block else WHITE
 var axis=(x*[1.,1.,.14,1.,.27][cut]+y*[-.59,.67,-1.,.03,.93][cut]).normalized()
 var h=at+cam.z*.084
 sc.glow(h,col,(1.24 if block else 1.7)*force*flash,flash*.76)
 c.magic.aura(h,cam,(.32+.58*(1.-flash))*force,col,flash*.74,2)
 c.magic.aura(h,cam,(1.-f*f)*1.04*force,ROSE if block else GOLD,f*f*.76,1)
 for s in [-1.,1.]:
  sc.line(h,h+axis*s*force*(1.49+t),.042,Color(WHITE,flash))
  sc.line(h,h+x*s*1.77*force,.013,Color(col,flash*.82))
 # Individual glowing filings split tangentially from the striking edge.
 for j in (26 if cut>=2 else 19):
  var a=j*2.4
  var d=(axis*(1. if j%2 else -1.)*.79+x*sin(a)+y*cos(a)+cam.z*sin(2.3*j)*.54).normalized()
  var range_m=(.36+.52*force)*(.51+fposmod(j*.378,1.))
  var pos=h+d*(1.-exp(-8.1*t))*range_m-U*t*t*3.
  var hue=(ROSE if block else GOLD) if j%3 else col
  sc.line(pos,pos+(d-U*t)*(.037+.24*f*f),.008+.011*f,Color(hue,f*.97))
  if block and j%3==0:c.petal(pos,.043*f,j+t*11.)
