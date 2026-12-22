extends SceneTree
# Isolate a single exchange in four takes. Defer normal ranged spells so
# the difference between eating, blocking and dodging the palm stays visible.
func _initialize():run.call_deferred()
func run():
 var a=preload("res://passage.tscn").instantiate()
 root.add_child(a)
 a.set_process(false)
 a.set_process_input(false)
 a.audit=false
 for way in ["hit","escape","ward","step"]:
  a.guided=false
  a.start_route(true)
  var g=a.g
  g.delay=20.
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  var countdown=0
  for i in 380:
   a.hold=false
   var speed=.74 if i>31 else 1.
   a.tap=0
   if g.t>1.03 and g.sword_hits<3:a.tap=g.SWORD
   if g.reply>0. and g.reply<.518:
    if way=="ward" and g.scores[1]==0:a.tap=g.RAIN
    if way=="step" and g.cooldown[4]<=0.:a.tap=g.DASH
   if way=="escape" and g.grip>0. and g.grip<.281:a.tap=g.DASH
   if g.riposte>0.:a.tap=g.SWORD
   if g.reply>0. or a.court.combat.clash_fx.palm>=0.:speed=.55
   a._process(speed/30.)
   await process_frame
   if g.escapes or g.slams or g.returns:
    countdown+=1
    if countdown>32:break
  print(way," parry ",g.parries," connected ",g.counter_hits," hp ",g.hp," defenses ",g.answered," ripostes ",g.returns," escapes ",g.escapes," slams ",g.slams," casts ",g.scores)
  a.menu()
 a.shutdown()
