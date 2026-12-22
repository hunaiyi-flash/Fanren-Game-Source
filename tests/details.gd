extends SceneTree
func _initialize():
 var m=preload("res://art/HanLi.glb").instantiate()
 root.add_child(m)
 m.print_tree_pretty()
 var s=m.find_children("*","Skeleton3D",true,false)[0]
 var a=m.find_children("*","AnimationPlayer",true,false)[0]
 print(s.get_bone_count()," ",a.get_animation_list())
 var mesh=m.find_children("*","MeshInstance3D",true,false)[0].mesh
 var arrays=mesh.surface_get_arrays(0)
 print(arrays[Mesh.ARRAY_COLOR][0],arrays[Mesh.ARRAY_TEX_UV][0]," ",arrays[Mesh.ARRAY_TEX_UV][18200])
 print(a.get_animation("Gather").get_track_count())
 m.free()
 quit()
