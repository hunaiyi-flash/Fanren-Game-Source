extends Node3D
const Forge=preload("res://scripts/forge.gd")
const B=preload("res://scripts/battle.gd")
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const jade=Color("7fffe8")
const brass=Color("ffce73")
const ice=Color("56c3ff")
const crimson=Color("f43440")
var craft=Forge.new()
var battle_gear=preload("res://scripts/performer.gd").new(true)
var formal=preload("res://scripts/performer.gd").new()
var tailor=formal
var armored=false

func change_attire():
 hero.hide()
 armored=!armored
 var old=tailor
 tailor=battle_gear if armored else formal
 tailor.carry(old)
 hero=tailor.hero
 hero.show()
var hero
var foe
var camera
var sky=ShaderMaterial.new()
var spheres=ShaderMaterial.new()
var inks={}
var strokes:ImmediateMesh=ImmediateMesh.new()
var view_dir:Vector3
var eye_pos:Vector3
var fogs=[]
var bursts=[]
var flare_count=0
var marks=[]
var swords
var close_blade
var flight_blade
var jade_material=ShaderMaterial.new()
var lotus=preload("res://scripts/ice_lotus.gd").new()
var wings=preload("res://scripts/wings.gd").new()
var shift_from=Vector3.ZERO
var shift_age=1.
var slide=0.
var cuts=preload("res://scripts/blades.gd").new()
var zoom_kick=0.
var body
var ensigns=[]
var ticks=0.0
var rng=RandomNumberGenerator.new()
var glyph
var back_rays=[]
var sparks
var layer
var aim_at=Vector3.ZERO
var shake=0.0
var blood=0.0
var summit
var ships

var study
var preface
var domes=[]
var firmament
var zoom=4.88
var reduced=false

func lit(col,alpha=1.0):
 var key=str(col)+str(alpha)
 if inks.has(key): return inks[key]
 var m=StandardMaterial3D.new()
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.albedo_color=Color(col,alpha)
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 if alpha<1:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.depth_draw_mode=BaseMaterial3D.DEPTH_DRAW_DISABLED
 inks[key]=m
 return m

func obj(mesh,mat,pos=Vector3.ZERO,root=self):
 var n=MeshInstance3D.new()
 n.mesh=mesh
 if mat: n.material_override=mat
 root.add_child(n)
 n.position=pos
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return n

func multi(mesh,count,mat=null):
 var o=MultiMeshInstance3D.new()
 o.multimesh=MultiMesh.new()
 o.multimesh.transform_format=MultiMesh.TRANSFORM_3D
 o.multimesh.mesh=mesh
 o.multimesh.instance_count=count
 if mat: o.material_override=mat
 o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(o)
 return o.multimesh

func orb(r,n=32):
 var m=SphereMesh.new()
 m.radius=r
 m.height=2*r
 m.radial_segments=n
 m.rings=n/2
 return m

func ring(r,w,col,root,pos=Vector3.ZERO,alpha=1.0):
 var t=TorusMesh.new()
 t.inner_radius=r-w
 t.outer_radius=r+w
 t.rings=64
 t.ring_segments=6
 return obj(t,lit(col,alpha),pos,root)

func _ready():
 rng.seed=205
 camera=Camera3D.new()
 camera.near=.055
 camera.far=250
 camera.fov=54
 add_child(camera)
 camera.current=true
 var env=WorldEnvironment.new()
 var e=Environment.new()
 e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 e.ambient_light_color=Color("b3bcd8")
 e.ambient_light_energy=.86
 e.background_mode=Environment.BG_COLOR
 env.environment=e
 add_child(env)
 for i in 2:
  var sun=DirectionalLight3D.new()
  sun.rotation_degrees=Vector3(-31,(-32 if i==0 else 150),0)
  sun.light_color=Color("ffda9d") if i==0 else Color("b7faff")
  sun.light_energy=1.23 if i==0 else 1.54
  add_child(sun)
 sky.shader=preload("res://art/veil.gdshader")
 sky.set_shader_parameter("horizon",preload("res://art/sky.jpg"))
 sky.set_shader_parameter("exit_axis",B.RIFT)
 # Seed once. Texture filtering interpolates samples of the flowing veil.
 var noise=RandomNumberGenerator.new()
 noise.seed=8715
 var voxels=PackedByteArray()
 voxels.resize(128*128)
 for i in voxels.size(): voxels[i]=noise.randi()&255
 var tile=Image.create_from_data(128,128,false,Image.FORMAT_R8,voxels)
 var mist=ImageTexture.create_from_image(tile)
 sky.set_shader_parameter("clouds",mist)
 for i in 4:
  var material=ShaderMaterial.new()
  material.shader=preload("res://art/corona.gdshader")
  material.render_priority=2
  material.set_shader_parameter("clouds",mist)
  var flare=obj(QuadMesh.new(),material)
  flare.hide()
  bursts.append(flare)
 firmament=obj(orb(153,96),sky)
 spheres.shader=preload("res://art/dome.gdshader")
 for j in 9:
  var v=Vector3(0,0,-1).rotated(U,TAU*j/9+.18)
  var p=v*(84+j%3*6)-U*(16.+sin(j*2)*3.0)
  var d=obj(orb(9.12,32),spheres,p)
  domes.append(d)
  d.material_override.render_priority=1

 var ship=craft.ship_mesh()
 var vessels=multi(ship,32)
 ships=vessels
 # A stepped seal in the shape of a cluster of peaks.
 for j in 7:
  var o=Z.rotated(U,j*TAU/6)*(0.0 if j==6 else 1.64)
  var h=6.0 if j==6 else 2.65+.66*(j%3)
  craft.loft(o-U*1.4,o+U*.35,1.56,1.46,1.24,1.27,Color("1f232c"),8,.32)
  craft.loft(o+U*.35,o+U*h,1.24,1.27,.14,.18,Color("455459"),8,.32)
  craft.loft(o-U*1.1,o-U*.95,1.65,1.48,1.59,1.49,brass,8)
  craft.loft(o+U*h,o+U*(h+.51),.16,.17,0,0,brass,7)
 summit=obj(craft.upload(),null)
 summit.hide()
 for i in 32:
  var pos=Z.rotated(U,i*2.39996)*(43+rng.randf()*53)-U*rng.randf_range(7,22)
  var rot=Basis(U,i*.69).scaled(Vector3.ONE*rng.randf_range(.17,.48))
  vessels.set_instance_transform(i,Transform3D(rot,pos))
 # Fine threads on the inside of the barrier.
 for z in 2:
  var b=ImmediateMesh.new()
  b.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
  for j in (48 if z==0 else 190):
   var a=rng.randf()*TAU
   var v=Z.rotated(U,a)
   var dir=v.cross(U)
   var prev=Vector3.ZERO
   var w=rng.randf_range(.005,.027) if z==0 else rng.randf_range(.009,.071)
   var start=rng.randf_range(-1.62,.12)
   for k in 32:
    var h=start+.054*k
    var point=((v+dir*(sin(k*.42+j)*.069+sin(k*1.31+j)*.012+j%4*.013))*cos(h)+U*sin(h)).normalized()*25.2
    if k and point.normalized().distance_to(B.RIFT)>.23:
     var tangent=dir*w*(1+.38*sin(k*2+j))
     for vert in [prev-tangent,prev+tangent,point+tangent,point+tangent,point-tangent,prev-tangent]:
      b.surface_add_vertex(vert)
    prev=point
  b.surface_end()
  var shell=obj(b,lit(Color("a9c3d7"),.28) if not z else lit(Color("36051a"),.69))
  back_rays.append(shell)
 battle_gear.make(self).hide()
 hero=formal.make(self)
 foe=craft.actor(self,true)
 foe.scale=Vector3.ONE*1.36
 var smith=preload("res://scripts/bamboo.gd").new()
 close_blade=smith.build()
 flight_blade=smith.build(false)
 jade_material.shader=preload("res://art/jade.gdshader")
 swords=multi(flight_blade,36,jade_material)
 lotus.build(self)
 cuts.configure(self)
 wings.build(self)
 var speck=QuadMesh.new()
 speck.size=Vector2(.025,.062)
 var dots=lit(Color("ffd996")).duplicate()
 dots.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 sparks=multi(speck,320,dots)
 for j in 320:
  sparks.set_instance_transform(j,Transform3D(Basis(U,j),Vector3(rng.randf_range(-22,22),rng.randf_range(-15,15),rng.randf_range(-22,22))))
 var mesh=obj(strokes,null)
 mesh.custom_aabb=AABB(-Vector3.ONE*60,Vector3.ONE*120)
 var fxmat=StandardMaterial3D.new()
 fxmat.vertex_color_use_as_albedo=true
 fxmat.vertex_color_is_srgb=true
 fxmat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 fxmat.cull_mode=BaseMaterial3D.CULL_DISABLED
 fxmat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 fxmat.render_priority=4
 mesh.material_override=fxmat
 glyph=Node3D.new()
 add_child(glyph)
 glyph.position=B.RIFT*25
 glyph.quaternion=Quaternion(U,B.RIFT)
 ring(1.0,.014,brass,glyph)
 ring(.85,.006,brass,glyph)
 for j in 12:
  var n=BoxMesh.new()
  n.size=Vector3(.021,.024,.185 if j%3==0 else .082)
  var a=j*TAU/12
  obj(n,lit(brass),Z.rotated(U,a)*.93,glyph).rotation.y=a
 for i in 28:
  var q=QuadMesh.new()
  var glow=ShaderMaterial.new()
  glow.shader=preload("res://art/silk.gdshader")
  glow.render_priority=3
  fogs.append(obj(q,glow))
  fogs[-1].hide()

func corona(at,col,size,strength,phase):
 if flare_count>=bursts.size() or strength<.015: return
 var n=bursts[flare_count]
 flare_count+=1
 n.show()
 n.global_transform=Transform3D(camera.global_basis.scaled(Vector3.ONE*size),at)
 n.material_override.set_shader_parameter("tint",Color(col,strength))
 n.material_override.set_shader_parameter("clock",ticks)
 n.material_override.set_shader_parameter("fullness",phase)

var fog_count=0
func glow(at,col,w,s=1.0):
 if fog_count>=fogs.size(): return
 var n=fogs[fog_count]
 fog_count+=1
 n.show()
 n.global_transform=Transform3D(camera.global_basis.scaled(Vector3.ONE*w),at)
 n.material_override.set_shader_parameter("tint",Color(col,s))

func line(a:Vector3,b:Vector3,w:float,col:Color,end:float=.1):
 var depth:float=(eye_pos-(a+b)*.5).dot(view_dir)
 if depth<-.2 or col.a<=.004: return
 var v:Vector3=(b-a).cross(view_dir).normalized()*w*clampf(depth*.223,.028,1.)
 var last:Vector3=v*end
 strokes.surface_set_color(col)
 strokes.surface_add_vertex(a-v)
 strokes.surface_add_vertex(a+v)
 strokes.surface_add_vertex(b+last)
 strokes.surface_add_vertex(b+last)
 strokes.surface_add_vertex(b-last)
 strokes.surface_add_vertex(a-v)

func bolt(a,b,col,w,j):
 var prev=a
 var r=(a-b).length()*.034
 for i in range(1,13):
  var v=a.lerp(b,i/12.0)
  var p=j*47+i*9+floor(ticks*24)
  if i<12:
   v+=Vector3(sin(p),sin(3.8*p),cos(2.3*p))*r
  line(prev,v,w*3.26,Color(col,.19*col.a),.71)
  line(prev,v,w,col,.79)
  if i%3==1: line(v,v+Vector3(sin(p),cos(p),-1)*r*2,w*.66,col)
  prev=v

func circle(at,x,y,r,w,c,start=0.0,span=TAU,count=48):
 var p=at+(x*cos(start)+y*sin(start))*r
 for j in range(1,count+1):
  var a=start+span*j/count
  var v=at+(x*cos(a)+y*sin(a))*r
  line(p,v,w,c,1)
  p=v

func event(ev):
 if preface and preface.route(self,ev):return
 tailor.cue(ev)
 var k=ev[0]
 if k in ["blade","rain","volley"]:
  cuts.send(ev)
  return
 if k in ["warn","gather"]: return
 if k=="dash":
  shift_from=ev[1]
  shift_age=0.
 var span={"blade":.32,"volt":.44,"rain":1.1,"ice":1.55,"dash":.56,"explode":1.05,"open":1.23,"exit":.75,"pearl":1.18,"peak":1.2,"violet":1.23}
 var style=ev[4] if ev.size()>4 else 0
 var travel=ev[5] if ev.size()>5 else 0.
 var length=span.get(k,.62)
 if k=="ice" and style==6: length=travel+1.13
 if k=="impact":
  cuts.hit(ev)
  length=.39 if ev[3]>=36 else .265
  shake=maxf(shake,.16 if ev[3]>=36 else .047)
  zoom_kick=2.6 if ev[3]>=36 else .59
 if k=="strike": shake=.14
 marks.append([k,ev[1],ev[2],0.0,length,ticks,ev[3],style,travel])
 if k in ["volt","explode","open","dash"]: shake=.16

func spell(f,g):
 var k=f[0]
 var a=f[1]
 var b=f[2]
 var t=f[3]/f[4]
 var o=1-t
 var x=camera.global_basis.x
 var y=camera.global_basis.y
 if k=="peak":
  summit.show()
  summit.position=b+U*9*pow(maxf(1-t*1.72,0),2)
  summit.rotation.y=t*1.25
  summit.scale=Vector3.ONE*minf(1,minf(t*5,o*5))
  circle(summit.position-U*1.3,X,Z,3.2,.08,brass)
  if t>.52: circle(b,x,y,(t-.52)*20,.097,Color(brass,o*2))
 elif k=="pearl" or k=="violet":
  var c=Color("cb7dff") if k=="violet" else Color("92e7e9")
  var p=a.lerp(b,minf(t*2,1))
  glow(p,c,6,1.9*o)
  if k=="pearl":
   glow(p,Color.WHITE,1.6,1.55*o)
   for i in 3: circle(p,x,y,1.26+i*.24,.037,c,t*6+i*2,3.3)
  for j in 42:
   var v=x*cos(j*2.399)+y*sin(j*2.399)
   var w=p+v*(.61+(j%6)*.11+maxf(0,t-.5)*12)
   var tail=U*(.48+1.64*abs(sin(j+t*7)))+x*sin(j+t*9)*.32
   line(w,w+(tail if k=="violet" else v*1.17),.148,Color(c,.56*o))
   line(w,w+(tail*.68 if k=="violet" else v*.83),.045,Color(Color.WHITE,o))
 elif k=="impact": cuts.impact(self,f)
 elif k=="volt": cuts.thunder(self,f)
 elif k in ["dash","exit"]:
  var c=ice
  for i in 3: bolt(a+U*.48+Z.rotated(U,i*1.8)*.4,b,Color(c,o),.011,i)
  glow(b,c,4,.77*o)
  if k=="dash":
   for j in 27:
    var dir=x*cos(j*2.4)+y*sin(j*2.4)
    var p=a+dir*(.29+.077*j)
    var q=b+dir*(.42+.08*j)
    var wing_color=brass if j%4==0 else ice
    var u=sqrt(t)
    line(p.lerp(q,u),p.lerp(q,maxf(0.,u-.38)),.023,Color(wing_color,o*.8))
 elif k=="ice": lotus.render(self,g,f)
 elif k=="strike":
  if f[6]==0:
   var center=b+x*(4*t-2.0)
   for j in 3:
    var arc=center+U*(j-1)*.74
    circle(arc,x,y,2.8+t,.125,Color(crimson,o),-1.13+t,2.26)
    circle(arc,x,y,2.92+t,.028,Color("ffd0b0",o),-1.13+t,2.26)
  elif f[6]==1:
   var prev=a
   for i in range(1,35):
    var q=i/34.
    var angle=q*TAU*2+t*11
    var now=a.lerp(b,q)+(sin(angle)*x+cos(angle)*U)*sin(q*PI)*1.75*o
    line(prev,now,.129,Color(crimson,o),.94)
    line(prev,now,.039,Color("ffc889",o),.94)
    prev=now
  else:
   for j in 14:
    var at=b+(x*sin(j*3.78)+y*cos(j*3.78))*(1.15+.48*(j%6))*sqrt(t)
    glow(at,crimson,6.4,o*.58)
    circle(at,x,y,1.8*t,.064,Color(crimson,o*.77),t*6+j,1.73)
  glow(b,crimson,5,o)
  circle(b,x,y,3*t,.125,Color(crimson,o))
 else:
  var col=jade if k in ["open","found"] else crimson
  var r=16.0 if k in ["open","explode"] else 4.5
  glow(b,col,r*o*1.21,o*.84)
  circle(b,x,y,r*t,.108,Color(col,o))
  for j in 66:
   var v=Vector3(cos(j*1.9),sin(j*.7),sin(j*2.4)).normalized()*r*(.56+.13*(j%5))
   line(b+v*(1-o*o),b+v*(1-o*o-.17),.047,Color(col,o))

func refresh(g,dt):
 ticks+=dt
 var aim=g.forward()
 var side=Vector3.RIGHT.rotated(U,g.angle)
 shift_age+=dt
 var moving=g.speed.length() if g.previous&B.SPRINT else 0.
 var fly=1.-smoothstep(.46,1.26,shift_age)
 slide=lerpf(slide,maxf(fly,clampf((moving-7.)*.23,0.,1.)),minf(1.,dt*10.))
 var here=shift_from.lerp(g.p,smoothstep(.0,.177,shift_age))
 var sky_duel=preface!=null and !g.li
 if sky_duel:
  here=preface.lens.center(g,dt)
  side=Vector3.RIGHT.rotated(U,preface.lens.yaw)
 var follow=clampf((g.target()-g.p).length()*.112,.36,1.0) if g.phase==B.DUEL else .66
 var offset=(1.84-1.74*slide)*follow+g.charge*.078
 var pivot=here+U*(.38+1.69*slide)+side*offset
 var desired=pivot-aim*(zoom+slide*1.6-(.48 if g.vision else 0)-.35*g.charge)
 if !sky_duel and desired.length()>24.77 and g.phase!=B.WON:
  var v=(desired-g.p).normalized()
  var h=g.p.dot(v)
  desired=g.p+v*(sqrt(maxf(h*h+24.77*24.77-g.p.length_squared(),.01))-h)
 shake=maxf(0,shake-dt)
 camera.position=desired+Vector3(sin(ticks*146),cos(ticks*94),0)*shake*.27
 camera.rotation=Vector3(g.elevation-(.069 if sky_duel else .184)*slide,g.angle+offset*.038,0)
 zoom_kick=lerpf(zoom_kick,0.,minf(1,dt*12))
 camera.fov=52.5+minf(g.speed.length(),32.)*.36+maxf(0,g.cooldown[4]-1.85)*25-zoom_kick-g.focus_time*9.-g.charge*6.4+g.volley*8.
 tailor.move(g,ticks,dt)
 hero.position+=here-g.p
 if sky_duel:
  hero.rotation.y+=angle_difference(g.angle,preface.lens.yaw)
 camera.fov+=tailor.flick*1.54-tailor.push*1.89-tailor.weight*.94
 var lift=cuts.sky_lift()
 camera.fov+=lift*7.4
 camera.rotation.x+=lift*.083
 camera.position+=aim*(tailor.push*.083-tailor.flick*.062)
 # Keep the lens over the rear shoulder even on a dash or at the shield.
 if !study:
  var back=Z.rotated(U,g.angle)
  var rel=camera.position-hero.position
  var depth=maxf(.84,rel.dot(back))
  var arm=back*depth+side*clampf(rel.dot(side),-depth*.80,depth*.80)+U*rel.y
  if !sky_duel and (hero.position+arm).length()>24.82 and g.phase!=B.WON:
   var proj=hero.position.dot(arm.normalized())
   var safe=sqrt(maxf(.01,proj*proj+24.82*24.82-hero.position.length_squared()))-proj
   arm=arm.limit_length(maxf(.12,safe))
  camera.position=hero.position+arm
 tailor.attach(dt)
 if sky_duel:
  preface.lens.set_boom(self,g,dt)
  preface.lens.wings(self,g,dt)
 elif not preface:wings.apply(self,g,dt,hero.position)
 else:
  for root in wings.roots:root.hide()
 if study:
  study.frame(camera,hero)
  if !study.fx:
   tailor.silk.set_shader_parameter("power",0.)
   tailor.silk.set_shader_parameter("fire",0.)
 foe.visible=(g.phase==B.DUEL or preface!=null) and not study
 if preface:
  preface.animate(self,g,dt)
 if foe.visible and not preface:
  foe.position=g.enemy+U*sin(ticks*3)*.07
  foe.rotation.y=atan2(g.enemy.x-g.p.x,g.enemy.z-g.p.z)
  var charge=1.-g.warning/g.windup if g.warning>0 else 0.
  craft.animate(foe,ticks,g.lunge*39,-charge,g.stagger*2.1)
  foe.rotation.z=.104*sin(ticks*2.9)+charge*.33
  foe.rotation.x+=.38*charge-.33*g.lunge
 blood=clampf(g.t*2.3,0,1) if g.phase==B.BURST else (0.0 if g.phase==B.DUEL else 1.0)
 if g.phase==B.WON: blood=maxf(0,1-g.t)
 sky.set_shader_parameter("clock",ticks)
 sky.set_shader_parameter("crimson",blood)
 sky.set_shader_parameter("eye",float(g.vision))
 sky.set_shader_parameter("impact",g.hit)
 sky.set_shader_parameter("cut",float(g.phase in [B.GAP,B.WON]))
 spheres.set_shader_parameter("blood",1.0 if g.phase==B.WON else blood)
 spheres.set_shader_parameter("clock",ticks)
 back_rays[0].visible=blood<.4 and not preface
 back_rays[1].visible=blood>=.4 and not preface
 ships.visible_instance_count=0 if blood>.72 or study or preface else 32
 lotus.node.hide()
 jade_material.set_shader_parameter("clock",ticks)
 hero.visible=not (study and study.index==8) and not (preface and preface.mode=="portrait" and preface.inspect==1)
 var lod=close_blade if study and (study.index==8 or study.distance<3.5) else flight_blade
 if swords.mesh!=lod:swords.mesh=lod
 swords.visible_instance_count=36
 if study:
  if study.index==8:
   swords.visible_instance_count=1
   var pose=Basis(Z,-1.048)*Basis(U,.11+.18*sin(ticks*.72))
   var center=hero.position+U*.16-Z*.071
   swords.set_instance_transform(0,Transform3D(pose,center-pose.y*.25))
  elif study.index!=7 and (not study.fx or study.index not in [1,2,5]):
   swords.visible_instance_count=0
 sparks.visible_instance_count=130 if reduced else 320
 # Formation coordinates and sword trails share the active camera.
 glyph.visible=g.phase==B.GAP or (g.phase==B.SEARCH and (g.vision or g.ready))
 glyph.scale=Vector3.ONE*(5.65 if g.phase==B.GAP else 2.5)
 glyph.rotate_object_local(U,dt*.33)
 strokes.clear_surfaces()
 strokes.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 fog_count=0
 flare_count=0
 var x=camera.global_basis.x
 var y=camera.global_basis.y
 summit.hide()
 view_dir=camera.global_basis.z
 eye_pos=camera.position
 if not preface or !g.li:wings.radiance(self)
 cuts.flow.start(self)
 if preface and preface.hide_blades(g):swords.visible_instance_count=0
 elif not study or study.fx or study.index==7: cuts.begin(self,g,dt,side,aim)
 if preface:preface.draw_magic(self,g,dt)
 # The rim is shaded inside dome.gdshader, including distant shields.
 # Draw at least one triangle even between attacks.
 var safe_anchor=eye_pos-view_dir
 line(safe_anchor,safe_anchor+y*.001,.0001,Color(jade,.009))
 if foe.visible and not preface:
  var c=ice if g.chilled>0 else (brass if g.stagger>.05 else crimson)
  glow(g.enemy,c,4.6,.38)
  for idx in 7:
   var rot=ticks*2.3+idx*2.4
   var path=g.enemy+U*(.11+.26*cos(rot))
   for i in range(1,9):
    var k=i/8.
    var a=rot-k*1.41
    var at=g.enemy+(x*cos(a)+view_dir*sin(a))*(.53+k*.76)+U*(.34-k*2.23+.23*sin(a*2.3))
    line(path,at,.065*(1.-k*.65),Color(c,.43*(1.-k*.67)),.87)
    path=at
  if g.warning>0: cuts.pressure(self,g)
  if g.chilled>0 and g.chilled<1.52:
   for j in 6: circle(g.enemy,x,y,1.29,.013,Color(ice,minf(.77,g.chilled)),j*PI/3+ticks*.42,.68,11)
 if g.warning>0 and not preface:
  var m=g.mark
  var u=g.warning/g.windup
  var origin=g.enemy if g.phase==B.DUEL else m+U*12
  var signal_col=brass if g.warning<=.47 else crimson
  var normal=camera.global_basis.z
  for j in 4:
   circle(m,x,y,g.radius()*u,.011,Color(signal_col,.77),j*PI*.5+.13,1.18,19)
  circle(m-U*.89,x,normal,g.radius(),.027,Color(crimson,.55),PI,PI,47)
  circle(m-U*.89,x,normal,g.radius(),.014,Color(crimson,.41),0,PI,47)
  line(origin,m,.019,Color(crimson,.79),1)
  glow(origin,crimson,3,.95)
  for i in 4:
   var b=m.lerp(origin,clampf(1-pow(1-u,3),0,1))
   circle(b,x,y,1.05+i*.27,.042,Color(crimson,.67),ticks*7+i*PI/2,1.39,14)
 if glyph.visible:
  var p=glyph.position
  if g.phase==B.GAP:
   for i in 28:
    var v=glyph.basis*Z.rotated(U,i*TAU/28)
    line(p+v,p+v-B.RIFT*6,.065,jade)
    bolt(p+v,p+v*1.49,ice,.026,i)
  else:
   glow(p,brass,3.6,.93)
   circle(p,x,y,2.74,.066,jade,0,TAU*g.scan)
   for i in 7:
    var v=x*sin(i*TAU/7)+y*cos(i*TAU/7)
    bolt(p+v,p+v*4.05,brass,.036,i)
 for i in range(marks.size()-1,-1,-1):
  var f=marks[i]
  f[3]+=dt
  if f[3]>=f[4]: marks.remove_at(i)
  elif not study or study.fx: spell(f,g)
 cuts.flow.end()
 strokes.surface_end()
 for j in range(fog_count,fogs.size()): fogs[j].hide()
 for j in range(flare_count,bursts.size()): bursts[j].hide()
