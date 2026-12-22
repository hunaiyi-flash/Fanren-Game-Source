extends SceneTree
func _initialize():
 var out=FileAccess.open("res://GODOT-LICENSE.txt",FileAccess.WRITE)
 out.store_line(Engine.get_license_text())
 for entry in Engine.get_copyright_info():
  out.store_line(entry.name)
  for part in entry.parts:
   out.store_line("  "+", ".join(part.files))
   out.store_line("  "+"\n  ".join(part.copyright))
   out.store_line("  "+part.license)
 var texts=Engine.get_license_info()
 for id in texts:
  out.store_line("\n"+id+"\n"+texts[id])
 out.close()
 quit()
