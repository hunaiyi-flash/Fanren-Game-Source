extends RefCounted
# All flowing trails share a single dynamic surface. Each pair of neighboring
# segments reuses its joint orientation so the white centre line stays intact.
var batch=ImmediateMesh.new()
var material=ShaderMaterial.new()
var populated=false
var eye:Vector3
var view:Vector3
var strips=0

func setup(scene):
 material.shader=preload("res://art/stream.gdshader")
 material.render_priority=5
 material.set_shader_parameter("eddy",preload("res://art/comb.png"))
 var m=scene.obj(batch,material)
 m.extra_cull_margin=3.

func start(scene):
 populated=false
 strips=0
 batch.clear_surfaces()
 eye=scene.camera.position
 view=scene.camera.global_basis.z
 material.set_shader_parameter("clock",scene.ticks)

func end():
 if populated:batch.surface_end()

func trail(pts:PackedVector3Array,width:float,tint:Color,opacity:float,minimum=.035):
 var last=pts.size()-1
 if last<1 or opacity<.006 or width<.0001:return
 var started=false
 var prev=Vector3.ZERO
 var side=Vector3.ZERO
 var u=0.
 var p0=Vector3.ZERO
 var p1=Vector3.ZERO
 for i in range(last+1):
  var p=pts[i]
  var t=i/float(last)
  var tangent=pts[mini(last,i+1)]-pts[maxi(0,i-1)]
  var cross=tangent.cross((eye-p).normalized()).normalized()
  if cross.dot(side)<0.: cross=-cross
  if cross.is_zero_approx(): cross=side.normalized()
  var depth=(eye-p).dot(view)
  var factor=clampf(depth*.235,minimum,1.)
  var w=cross*width*factor*(1.-.64*t+.139*sin(PI*t))
  if i>0 and depth>.092 and (eye-prev).dot(view)>.092:
   # A dash can put a whole arc behind the camera. Start the surface
   # only when the first visible segment is actually emitted.
   if !started:
    started=true
    if !populated:
     populated=true
     batch.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
    strips+=1
    batch.surface_set_color(Color(tint,clampf(opacity,0.,1.)))
   var a=p0
   var b=p1
   var c=p-w
   var d=p+w
   batch.surface_set_uv(Vector2(u,0))
   batch.surface_add_vertex(a)
   batch.surface_set_uv(Vector2(u,1))
   batch.surface_add_vertex(b)
   batch.surface_set_uv(Vector2(t,0))
   batch.surface_add_vertex(c)
   batch.surface_add_vertex(c)
   batch.surface_set_uv(Vector2(t,1))
   batch.surface_add_vertex(d)
   batch.surface_set_uv(Vector2(u,1))
   batch.surface_add_vertex(b)
  side=w
  u=t
  prev=p
  p0=p-w
  p1=p+w

func arc(a:Vector3,b:Vector3,bow:Vector3,width:float,col:Color,power:float,n=7):
 if power<.014:return
 var points=PackedVector3Array()
 for i in range(n+1):
  var t=i/float(n)
  points.append(a.lerp(b,t)+bow*(4.*t*(1.-t)))
 trail(points,width,col,power)
