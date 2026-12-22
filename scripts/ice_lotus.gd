extends RefCounted
# One sculpted corolla, shared between the flight, shock and gallery.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const B=preload("res://scripts/battle.gd")
const frost=Color("aaf8ff")
const azure=Color("2376ff")
const cold=Color("54e6ff")
var node
var material=ShaderMaterial.new()
var petals=0

func build(sc):
 var m=preload("res://scripts/forge.gd").new()
 for layer in 3:
  var count=[11,8,6][layer]
  for k in count:
   petals+=1
   var angle=TAU*k/count+layer*.31
   var axis=X*cos(angle)+U*sin(angle)
   var side=U*cos(angle)-X*sin(angle)
   var length=[1.,.741,.451][layer]+.028*cos(k*5.)
   var width=[.212,.186,.146][layer]
   var last=[]
   for j in 12:
    var t=j/11.
    var w=width*pow(maxf(.0002,sin(PI*pow(t,1.18))),.89)
    var d=axis*(.043+length*t)+side*(.052*sin(t*PI)+.053*t*t)
    d+=Z*(.115*layer+.107*t+.12*layer*t+.21*pow(t,4.)-.043*sin(t*PI))
    var ring=[]
    for u in [-1.,-.89,-.38,-.045,.045,.38,.89,1.]:
     ring.append(d+side*u*w+Z*(absf(u)*.57+.24*maxf(0.,1.-absf(u)*3.))*w-axis*absf(u)*w*.22)
    if j:
     for h in 7:
      var col=Color("093078").lerp(Color("49e5ff"),t*t)
      if h in [2,5]:col=Color("155add").lerp(Color("acedff"),t)
      if h in [0,6]:col=Color("57a9f4").lerp(Color("f2ffff"),t)
      if h==3:col=Color("9bfbff")
      m.quad(last[h],ring[h],ring[h+1],last[h+1],col)
    last=ring
 for i in 9:
  var a=TAU*i/9.
  var p=Z*.421+(X*cos(a)+U*sin(a))*.135
  var q=Z*.421+(X*cos(a+TAU/9.)+U*sin(a+TAU/9.))*.135
  m.tri(p,q,Z*.68,frost if i%2 else cold)
  m.tri(p,q,Z*.13,azure)
 material.shader=preload("res://art/glacial.gdshader")
 node=sc.obj(m.upload(),material)
 node.hide()

func render(sc,g,f):
 var live=f[7]==6
 var study=sc.study!=null
 var t=f[3]
 var travel=f[8] if live else (.96 if study else .49)
 var u=1.-g.frost_time/travel if live else minf(1.,t/travel)
 var hit=maxf(0.,t-travel) if u>=1. else 0.
 var progress=clampf(hit/(f[4]-travel),0.,1.)
 var fade=1.-smoothstep(.36,1.,progress)
 var burst=smoothstep(.0,.23,hit)
 var cam=sc.camera.global_basis
 var loc=g.flower if live else B.track(f[1],f[2],cam.x,u)
 var r=(.355+.59*u*u+1.24*burst)*fade
 if study:
  loc=sc.tailor.joint("D12L")+U*.237+cam.z*.14-X*.17
  r=(.208+.038*sin(t*3.))*smoothstep(0.,.15,t)*(1.-smoothstep(.93,1.26,t))
  fade=1.-smoothstep(.93,1.26,t)
  burst=0.
 if r<.002:return
 var pose=cam*Basis(X,-.51+.22*sin(t*4.))*Basis(Z,t*1.74+.47*burst)
 node.show()
 node.global_transform=Transform3D(pose.scaled(Vector3.ONE*r),loc)
 material.set_shader_parameter("clock",sc.ticks)
 material.set_shader_parameter("opening",.62+.38*smoothstep(.0,.29,t))
 sc.glow(loc-cam.z*.03,azure,r*4.82,.64*fade)
 sc.glow(loc+cam.z*r*.64,cold,r*.92,.83*fade)
 # Blue flames curl from the petal edges. The core stays clear.
 for j in 16:
  var ang=TAU*j/16.+t*.97
  var radial=pose.x*cos(ang)+pose.y*sin(ang)
  var side=pose.y*cos(ang)-pose.x*sin(ang)
  var start=loc+radial*r*(.79+.21*sin(ang*3.-t*3.))
  var path=PackedVector3Array()
  var phase=t*6.7+2.39*j
  for k in 9:
   var v=k/8.
   var lift=U*(.48+.26*sin(phase))+radial*.36
   path.append(start+r*v*(lift+side*.17*sin(v*6.-phase)+pose.z*.27))
  sc.cuts.flow.trail(path,r*.103,azure if j%3 else frost,.72*fade,.49)
  var pt=path[5]
  sc.line(pt,pt+U*r*.084,r*.018,Color(frost,.91*fade))
 if not study and u<1.:
  for j in 3:
   var path=PackedVector3Array()
   for k in 15:
    var q=maxf(0.,u-.018*k)
    var p=B.track(f[1],g.enemy if live else f[2],g.flower_side if live else cam.x,q)
    var a=j*2.094+q*19.
    path.append(p+(cam.x*cos(a)+cam.y*sin(a))*(.045+.21*q))
   sc.cuts.flow.trail(path,.147 if j==0 else .073,azure if j!=2 else frost,.86)
 if study or hit<=0.:return
 var shock=1.-pow(1.-progress,4.)
 sc.corona(loc-cam.z*.21,azure,8.9,fade*.62,shock)
 for i in 39:
  var a=i*2.4
  var dir=cam.x*cos(a)+cam.y*sin(a)+cam.z*.48*cos(a*4.)
  var p=loc+dir*(.76+shock*(1.39+.62*(i%6)))-U*progress*progress
  var end=p-dir*(.15+.37*(i%3))*fade
  sc.line(p,end,.059,Color(azure,.78*fade))
  sc.line(p,end,.021,Color(frost,fade))
  if i%4==0: sc.glow(p,cold,.74,fade*.54)
