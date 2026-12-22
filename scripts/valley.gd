extends Node3D
const Forge=preload("res://scripts/forge.gd")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
var ground=ShaderMaterial.new()
var sky=ShaderMaterial.new()
var hall=Node3D.new()
var night=Node3D.new()
var rng=RandomNumberGenerator.new()
var petals
var astrolabe
var patina=ShaderMaterial.new()
var cliff=ShaderMaterial.new()
var soil
var moon=0.
var flower_light
func batch(mesh,count,parent):
 var n=MultiMeshInstance3D.new()
 n.multimesh=MultiMesh.new()
 n.multimesh.transform_format=MultiMesh.TRANSFORM_3D
 n.multimesh.mesh=mesh
 n.multimesh.instance_count=count
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(n)
 return n.multimesh
func build(sc):
 rng.seed=575
 sky.shader=preload("res://art/valley.gdshader")
 sky.set_shader_parameter("mountains",preload("res://art/sky.jpg"))
 sky.set_shader_parameter("noise_tex",sc.sky.get_shader_parameter("clouds"))
 ground.shader=preload("res://art/garden.gdshader")
 ground.set_shader_parameter("field",preload("res://art/flowers8.png"))
 ground.set_shader_parameter("noise_tex",sc.sky.get_shader_parameter("clouds"))
 var plane=PlaneMesh.new()
 plane.size=Vector2(170,170)
 plane.subdivide_depth=56
 plane.subdivide_width=56
 soil=sc.obj(plane,ground,U*-3.18,self)
 for mat in [patina,cliff]:
  mat.shader=preload("res://art/patina.gdshader")
  mat.set_shader_parameter("grit",sc.sky.get_shader_parameter("clouds"))
 cliff.set_shader_parameter("night",1.)
 add_child(hall)
 add_child(night)
 var m=Forge.new()
 var stone=Color("434052")
 var copper=Color("a06f46")
 var gilt=Color("ffbc69")
 var ink=Color("18263d")
 var lantern=Color("ff9152")
 var a=Vector3.ZERO
 # Raised palace roofs and lamps in two receding terraces.
 for i in 8:
  var h=U*i*1.91
  var r=3.16-i*.22
  m.loft(h,h+U*1.71,r*.7,r*.7,r*.61,r*.61,stone,8)
  m.loft(h+U*.55,h+U*1.21,r*.713,r*.713,r*.696,r*.696,lantern,8)
  for k in 12:
   a=Z.rotated(U,k*TAU/12.)*.667*r+h
   m.tube(a,a+U*1.63,.071,.064,copper)
  m.loft(h+U*1.78,h+U*2.4,r,r,r*.47,r*.47,ink,8)
  m.loft(h+U*1.75,h+U*1.85,r,r,r,r,copper,8)
  for k in 8:
   var d=Z.rotated(U,k*TAU/8.)
   m.tube(h+d*r*.51+U*2.32,h+d*r+U*1.8,.061,.042,copper)
   m.tube(h+d*r+U*1.8,h+d*r*1.19+U*2.31,.15,.01,gilt)
 m.tube(U*15.3,U*18.4,.32,.02,gilt)
 var pagodas=batch(m.upload(),24,hall)
 pagodas.mesh.surface_set_material(0,patina)
 for i in 24:
  var turn=(i+.25)*TAU/24.
  var scale_m=5.4+2.1*sin(i*3.76)
  pagodas.set_instance_transform(i,Transform3D(Basis(U,turn).scaled(Vector3.ONE*scale_m),Z.rotated(U,turn)*(570.+37.*cos(i*3.))-U*6.))
 # Outer city on two terraces. The entire playable disk is clear of roofs.
 for k in 3:
  var h=U*(k*4.)
  var radius=10.-k*1.4
  m.loft(h,h+U*3.6,radius*.86,radius*.73,radius*.86,radius*.73,stone,4,.785)
  m.loft(h+U,h+U*2.8,radius*.87,radius*.74,radius*.87,radius*.74,lantern,4,.785)
  m.loft(h+U*3.,h+U*6.3,radius*1.21,radius,radius*.52,.27,ink,4,.785)
  m.loft(h+U*2.9,h+U*3.14,radius*1.21,radius,radius*1.21,radius,copper,4,.785)
 var city=batch(m.upload(),288,hall)
 city.mesh.surface_set_material(0,patina)
 for i in 288:
  var ang=(i+.1)*TAU/96.+floori(i/96.)*.031
  var v=Z.rotated(U,ang)
  var size=Vector3(2.13,1.48+.68*cos(i*4.36)+floori(i/96.)*1.6,2.2)
  city.set_instance_transform(i,Transform3D(Basis(U,ang).scaled_local(size),v*(530.+floori(i/96.)*106.)-U*3.25))
 for i in 5:
  var r=[1.12,.82,.52,.66,.95][i]
  var y=[0.,.23,.56,7.,7.62,7.83][i]
  m.loft(U*y,U*[.23,.56,7.,7.62,7.83][i],r,r,r,r,stone if i%2==0 else copper,8)
 for y in [.04,.48,1.04,6.76,7.22,7.78]:
  var r=.637 if y>1 and y<7 else .983
  m.loft(U*y,U*(y+.075),r,r,r,r,gilt,8)
 m.tube(U*7.77,U*9.1,.36,.0,gilt)
 for k in [-1,1]:
  m.quad(X*.43*k+U*6.69,X*1.73*k+U*6.69,X*1.73*k+U*2.74,X*.43*k+U*2.2,Color("782b33"))
  m.tube(U*6.69,U*6.69+X*1.91*k,.069,.054,gilt)
  m.tube(X*1.68*k+U*6.69,X*1.68*k+U*2.72,.029,.017,gilt)
 var pillars=batch(m.upload(),64,hall)
 pillars.mesh.surface_set_material(0,patina)
 for j in 64:
  var t=(j+.5)*TAU/64.
  pillars.set_instance_transform(j,Transform3D(Basis(U,t).scaled(Vector3.ONE*4.8),Z.rotated(U,t)*503.-U*3.18))
 astrolabe=Node3D.new()
 hall.add_child(astrolabe)
 astrolabe.position=Vector3(168,84.,-502)
 astrolabe.scale=Vector3.ONE*8.
 for i in 3:
  sc.ring(3.24+i*.27,.059,gilt,astrolabe).rotation=Vector3(.81*i,1.56*i,.42*i)
 sc.obj(sc.orb(.71),sc.lit(Color("a2fff3")),Vector3.ZERO,astrolabe)
 # Flowers are seven real petals per tuft. The field beyond uses mipmapped ground detail.
 for i in 7:
  var v=Z.rotated(U,i*TAU/7.)
  var lat=v.cross(U)*.042
  var q=v*.085+U*.024
  m.quad(Vector3.ZERO,q+lat,v*.151+U*.039,q-lat,Color("7282a8") if i%2 else Color("a5bdd4"))
 m.loft(U*-.29,U*.01,.007,.007,.004,.004,Color("195245"),3)
 m.loft(U*.012,U*.033,.029,.029,.024,.024,Color("ffa83c"),6)
 var blooms=batch(m.upload(),6500,night)
 var bloom_mat=ShaderMaterial.new()
 bloom_mat.shader=preload("res://art/marsh.gdshader")
 blooms.mesh.surface_set_material(0,bloom_mat)
 flower_light=bloom_mat
 for i in 6500:
  var p=Z.rotated(U,rng.randf()*TAU)*sqrt(rng.randf())*28.
  p.y=-3.08+rng.randf()*.196
  var pose=Basis(U,i*2.46)*Basis(X,rng.randf_range(-.57,.57))
  blooms.set_instance_transform(i,Transform3D(pose.scaled(Vector3.ONE*rng.randf_range(.44,1.27)),p))
 # Silhouetted karst spires and pines surround the empty flight volume.
 for i in 3:
  var offs=Z.rotated(U,i*2.4)*i*1.7
  var lower=offs-U*3.8
  var upper=offs+U*(11.-i*2.8)
  for j in 15:
   var a1=lower.lerp(upper,j/15.)
   var a2=lower.lerp(upper,(j+1)/15.)
   var r=3.76-.141*j+.32*cos(j*1.7)
   var r2=3.76-.141*(j+1)+.32*cos((j+1)*1.7)
   m.loft(a1,a2,r,r*.83,r2,r2*.83,Color("16283a"),13,.26)
  m.loft(upper,upper+U*1.59,2.1,1.83,.22,.26,Color("213949"),13,.26)
 for i in 14:
  var p=Z.rotated(U,i*2.4)*(2.74+.47*sin(i*4.))+U*(3.9+3.7*sin(i*3.86))
  m.tube(p-U*.5,p+U*1.76,.086,.03,Color("22202a"))
  for j in 3:
   m.loft(p+U*.58*j,p+U*(1.13+j*.57),1.42-j*.32,1.42-j*.32,.16,.16,Color("0c2430"),8,.32)
 var crags=batch(m.upload(),37,night)
 crags.mesh.surface_set_material(0,cliff)
 for i in 37:
  var a0=TAU*(i+.19)/37.
  crags.set_instance_transform(i,Transform3D(Basis(U,i*3.1).scaled(Vector3(1.43,.31+.53*rng.randf(),1.44)),Z.rotated(U,a0)*rng.randf_range(39.,62.)-U*3.))
 for j in 2:
  var h=U*.016*j
  m.quad(h-Z*.085,h+X*.052,h+Z*.073+U*.016,h-X*.05,Color("f35c9f") if j==0 else Color("ff92d8"))
 petals=batch(m.upload(),185,self)

func update(sc,g,dt):
 moon=1. if g.li or g.showpiece else 0.
 night.visible=moon>.9
 hall.visible=!night.visible
 soil.scale=Vector3.ONE if night.visible else Vector3(14.,1.,14.)
 astrolabe.rotate_z(dt*.16)
 astrolabe.rotate_y(dt*.28)
 for mat in [sky,ground]:
  mat.set_shader_parameter("era",moon)
  mat.set_shader_parameter("clock",sc.ticks)
 var charged=1. if g.grip>0. else (1.-g.reply/g.REPLY if g.reply>0. else 0.)
 ground.set_shader_parameter("pressure",charged)
 ground.set_shader_parameter("apex",g.apex)
 sky.set_shader_parameter("apex",g.apex)
 sky.set_shader_parameter("center",g.enemy)
 if night.visible:
  flower_light.set_shader_parameter("apex",g.apex)
  flower_light.set_shader_parameter("caster",g.p)
  flower_light.set_shader_parameter("target",g.enemy)
  flower_light.set_shader_parameter("time",sc.ticks)
  flower_light.set_shader_parameter("warm",sc.tailor.energy+sc.tailor.push+(.75 if g.bound>0. else 0.))
  flower_light.set_shader_parameter("purple",(.4 if g.warning>0 else 0.)+g.hit*3.+charged*1.97)
 ground.set_shader_parameter("hero",g.p)
 ground.set_shader_parameter("guest",g.enemy)
 for j in 185:
  var t=sc.ticks
  var pos=Vector3(fposmod(j*17.2+t*1.18,36.)-18.,fposmod(j*4.32-t*.82,13.)-3.,fposmod(j*19.12+t*.63,36.)-18.)
  pos+=X*sin(t+j)*.44
  if hall.visible:
   var cell=Vector3(36.,13.,36.)
   pos-=((pos-sc.camera.position)/cell).round()*cell
  var size=maxf(.003,smoothstep(.88,2.9,sc.camera.position.distance_to(pos)))
  petals.set_instance_transform(j,Transform3D((Basis(U,t*2.+j)*Basis(X,t*2.14+j*.46)).scaled(Vector3.ONE*size),pos))
