extends RefCounted
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const rose=Color("ed4ab1")
const violet=Color("a346f4")
const bloom=Color("ffd3fe")
var layers=[]
var used=0
var timer=-1.
var broken=false
var origin
var last
var focus=0.
func make(sc,c):
 for j in 5:
  var mat=ShaderMaterial.new()
  mat.shader=preload("res://art/veil13.gdshader")
  mat.render_priority=3
  mat.set_shader_parameter("clouds",sc.sky.get_shader_parameter("clouds"))
  layers.append(sc.obj(QuadMesh.new(),mat,Vector3.ZERO,c))
 reset()
func reset():
 for node in layers:node.hide()
 timer=-1.
 focus=0.
func release(ev):
 timer=0.
 broken=ev[0]=="sever"
 origin=ev[1]+U*.31
 last=ev[2]+U*.25
func veil(sc,pos,w,h,gain,style=0.,spin=.0):
 if gain<.008 or w<.01 or h<.01 or used>=layers.size():return
 var obj=layers[used]
 used+=1
 obj.show()
 obj.transform=Transform3D(sc.camera.global_basis*Basis(Z,spin)*Basis.from_scale(Vector3(w,h,1.)),pos)
 obj.material_override.set_shader_parameter("time",sc.ticks)
 obj.material_override.set_shader_parameter("intensity",gain)
 obj.material_override.set_shader_parameter("style",style)
func draw(sc,c,g,dt):
 for node in layers:node.hide()
 used=0
 var jaw=clampf(1.-g.grip/g.GRIP_TIME,0.,1.)
 var holding=g.grip>0.
 var wind=1.-g.reply/g.REPLY if g.reply>0. else 0.
 var primed=holding or g.reply>0.
 var target=(.6+.35*wind if not holding else .84+.16*jaw) if primed else 0.
 focus=lerpf(focus,target,1.-exp(-dt*(9.8 if primed else 6.8)))
 var cam=sc.camera.global_basis
 var a=c.yun.hero.position
 var palm=c.yun.joint("D10R")
 var hand=palm.lerp(c.yun.joint("D12R"),.415)+cam.z*.074
 var v=c.t
 if focus>.015:
  var weight=focus*(.93+.07*sin(12.*v))
  veil(sc,a+U*.16-cam.z*.83,3.66,5.6,.86*weight)
  var size=.39+weight*.48
  veil(sc,hand,size,size,weight*.634,1.,v*.77)
  sc.glow(hand,bloom,.39,.28*focus)
  var axis=g.intercept if g.reply>0. else (g.p-g.enemy).normalized()
  # Petals draw inward in a helix. Contraction reads against Yun's white sleeve.
  if primed:
   for j in 38:
    var s=fposmod(.381*j+v*.96,1.)
    var ph=j*2.4+s*3.31+v
    var dir=cam.x*cos(ph)+cam.y*sin(ph)
    var loc=hand+dir*(1.-s)*(.64+.52*weight)+axis*(1.-s)*.44
    c.petal(loc,.13*weight*(.57+s),ph)
    sc.line(loc,loc+dir*(.117+.18*s),.009,Color(rose,weight*.6))
 if holding:
  var victim=sc.tailor.joint("Chest")+U*.093
  var direc=(victim-hand).normalized()
  var side=direc.cross(U).normalized()
  if side.length_squared()<.1:side=X
  var across=direc.cross(side).normalized()
  var gain=smoothstep(.0,.18,jaw)
  var loop=1.-.49*smoothstep(.47,.93,jaw)
  veil(sc,victim-cam.z*.382,2.6,2.6,gain*.89,1.,-v)
  for j in 6:
   var path=PackedVector3Array()
   for k in 23:
    var f=k/22.
    var phase=j*TAU/6.+v*5.+f*5.4
    var radial=side*cos(phase)+across*sin(phase)
    var pos=hand.lerp(victim,f)+radial*(.023+.218*sin(PI*f)+.44*pow(f,3.))*loop
    path.append(pos)
    if k%6==3:c.petal(pos,.097*gain,phase)
   c.trail.trail(path,.039 if j%2 else .07,bloom if j%2 else violet,.75*gain)
  for j in 3:
   var arc=PackedVector3Array()
   for i in 37:
    var f=i/36.
    var phase=v*5.24+f*TAU*1.21+j*2.09
    var pos=victim+X.rotated(U,phase)*(.76-.48*jaw)+U*(f-.5)*1.46
    arc.append(pos)
   c.trail.trail(arc,.059,rose,.76*gain)
   sc.glow(arc[3],rose,.39,.63*gain)
 if timer<0.:return
 var t=timer
 var f=clampf(t/.59,0.,1.)
 var burst=1.-pow(1.-f,3.)
 var color=Color("ffda75") if broken else rose
 var pos=last
 var alpha=(1.-f)*(1.-f)
 veil(sc,pos,3.*burst,3.*burst,1.39*alpha,2. if broken else 1.)
 for j in 61:
  var ray=cam.x*cos(j*2.4)+cam.y*sin(j*2.4)+cam.z*.54*cos(j)
  var point=pos+ray*burst*(.46+1.72*fposmod(j*.23,1.))
  sc.line(point,point-ray*alpha*.39,.019,Color(color,alpha))
  if j%2:c.petal(point,.23*alpha,j+v*6.)
 timer=timer+dt if f<1. else -1.
