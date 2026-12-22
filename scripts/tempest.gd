extends RefCounted
# Both finishers reuse one GPU batch. Identity transforms because the shader
# builds individual world-space trajectories directly from the instance id.
const LIMIT=1856
var motes:MultiMesh
var material=ShaderMaterial.new()
var samples=PackedVector3Array()
func init(c):
 var plane=QuadMesh.new()
 material.shader=preload("res://art/tempest14.gdshader")
 plane.material=material
 motes=c.backdrop.batch(plane,LIMIT,c)
 motes.custom_aabb=AABB(Vector3(-62,-25,-62),Vector3(124,74,124))
 for i in LIMIT:motes.set_instance_transform(i,Transform3D.IDENTITY)
 samples.resize(32)
 clear()
func clear():
 motes.visible_instance_count=0
func update(g,dragon):
 clear()
 if !g.li:return
 if g.apex>.91 and g.apex<4.12:
  material.set_shader_parameter("serpent",false)
  material.set_shader_parameter("caster",g.p)
  material.set_shader_parameter("target",g.enemy)
  material.set_shader_parameter("stage",g.apex)
  motes.visible_instance_count=LIMIT
 elif dragon.age>=0. and dragon.spine.size()==62:
  samples[0]=dragon.head.position
  for i in range(1,32):samples[i]=dragon.spine[i*2-1]
  material.set_shader_parameter("serpent",true)
  material.set_shader_parameter("path",samples)
  material.set_shader_parameter("stage",dragon.age/dragon.span)
  motes.visible_instance_count=586
