extends "res://scripts/forge.gd"
# Separate inner and outer hinges on a pair of sculpted wings.
var roots=[]
var fans=[]
var sheen=ShaderMaterial.new()
var open=0.
var bright=0.
var tilt=0.

func vane(p,tip,w,curve,c,trim):
 var d=(tip-p).normalized()
 var lateral=d.cross(Z).normalized()
 var prev=[]
 for j in 14:
  var t=j/13.
  var h=sin(t*PI)
  var center=p.lerp(tip,t)+curve*h+Z*.045*h
  var breadth=w*(.034+pow(maxf(0,h),.61)*(1.13-.4*t))
  var notch=.092 if j%3==2 and j>5 else 0.
  var row=[center-lateral*breadth*(1.-notch)-Z*.02*h,center-lateral*breadth*.37,center+Z*.031*h,center+lateral*breadth*.45,center+lateral*breadth*(.86-notch)-Z*.015*h]
  if j:
   var tint=c.lerp(trim,.15*t*t)
   for i in 4:
    var col=tint.lightened(.115) if i==1 else tint
    if i==3: col=col.darkened(.32)
    if j>10: col=col.lerp(trim,(j-10)*.207)
    quad(prev[i],prev[i+1],row[i+1],row[i],col)
   var shaft=.008*(1.-t)+.002
   tube(prev[2],row[2],shaft,shaft,trim,4)
   if j>3 and j%2==0:
    var a=prev[2]+Z*.008
    for k in [0,4]:
     var b=row[k]+Z*.005+d*.023
     tri(a,b,a+d*.009,trim)
  prev=row

func build(sc):
 sheen.shader=preload("res://art/plume.gdshader")
 for sign_x in [-1,1]:
  var s=X*sign_x
  var stem=Node3D.new()
  sc.add_child(stem)
  var fan=Node3D.new()
  stem.add_child(fan)
  fan.position=s*.773+U*.421+Z*.057
  roots.append(stem)
  fans.append(fan)
  for i in 3:
   var a=s*(.024+i*.043)+U*i*.041
   var b=s*.52+U*(.154+i*.083)
   cord([a,s*.28+U*(.042+i*.063),b,fan.position+U*(i-.75)*.036],.073-i*.013,brass if i!=1 else gold)
  for j in 28:
   var t=j/27.
   var root=s*(.026+.49*t)+U*(.217*t)+Z*.042
   var point=s*(.313+.712*t)+U*(-.169+.849*t)+Z*.119
   vane(root,point,.126,-U*.092,gold if j%4==0 else Color("8b521a"),Color("fff1a4"))
  for j in 5:
   var d=j*.042
   var p=s*(.12+d)+Z*.165+U*d
   cord([p,p+s*.16+U*.15,p+s*.348+U*.183,p+s*.55+U*.446],.024,Color("ffe3a8"),true)
  var inner=part(stem,"Gold")
  inner.material_override=sheen
  for layer in 4:
   var n=[19,16,14,12][layer]
   for i in n:
    var t=i/float(n-1)
    var h=sin(t*PI)
    var root=s*(.25*t-.22)+U*(.31*t-.112)+Z*.044*layer
    var reach=(1.04+1.13*t+.14*h+.089*cos(15.7*i+layer))*(1.-layer*.173)
    var tip=root+s*reach+U*((-1.02+2.01*t+.114*sin(7.*t))*(1.-.129*layer))+Z*(.29+.38*t+.087*layer)
    var curve=U*(.145-.124*t+.033*layer)+s*.098
    var c=[Color("083253"),Color("0b6992"),Color("224355"),Color("996128")][layer]
    var edge=[Color("00dfff"),Color("92fcff"),Color("93cfdd"),Color("ffeb9e")][layer]
    if i%4==0: c=c.lightened(.07)
    vane(root,tip,.141-layer*.008,curve,c,edge)
  for i in 15:
   var q=i/14.
   var root=-s*.176+Z*.32+U*.074
   var end=s*(.85*q+.21)+U*(.622*q-.273)+Z*.585
   vane(root,end,.067,U*.13,Color("753c14"),Color("ffd376"))
  var outer=part(fan,"Blue")
  outer.material_override=sheen
  outer.extra_cull_margin=1.6
  stem.hide()

func apply(sc,g,dt,anchor):
 var time=sc.ticks
 var age=2.25-g.cooldown[4]
 var burst=smoothstep(.0,.105,age)*(1.-smoothstep(.68,1.17,age))
 var cruise=clampf((g.speed.length()-7.35)/3.8,0.,1.) if g.previous&128 else 0.
 open=lerpf(open,maxf(burst,cruise),minf(1.,dt*(32 if burst>0 and age<.24 else 11)))
 bright=maxf(0.,1.-age*1.45)
 tilt=sin(5.*time)*.19+.81*cos(age*7.)*burst
 sheen.set_shader_parameter("flap",tilt)
 sheen.set_shader_parameter("clock",time)
 sheen.set_shader_parameter("power",bright)
 for i in 2:
  var side=i*2-1
  var n=roots[i]
  n.visible=open>.059 and g.phase!=5
  if !n.visible: continue
  n.position=sc.tailor.joint("Chest",Vector3(.123*side,.052,.126))
  n.rotation=Vector3(-.136,g.angle-side*(.53*(1.-open)+.04),side*(.136*tilt-.42*(1.-open)))
  n.scale=Vector3.ONE*clampf(open*1.15,.0,1.)
  fans[i].rotation=Vector3(.063*tilt,side*(-.89*(1-open)+tilt*.28),side*(.102+.086*sin(time*4.)-.88*(1.-open)))
func radiance(sc):
 for i in 2:
  var root=roots[i]
  if !root.visible:continue
  var side=i*2-1
  var a=root.to_global(X*side*.26+Z*.22+U*.16)
  var b=fans[i].to_global(Vector3(1.43*side,.47,.82))
  sc.glow(a,Color("ffa843"),1.45,.39+.43*bright)
  sc.glow(b,Color("1bdcff"),2.76,.17+.13*bright)
  if bright>.04:
   for j in 4:
    var q=b+U*(j*.31-.54)
    sc.bolt(a,q,Color("96faff",.72*bright),.008,j)
    sc.line(q,q+Z.rotated(U,root.rotation.y)*3.61,.019,Color("b4f7ff",.8*bright))
