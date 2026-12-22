extends SceneTree
# Uncut two-button demonstration. Use only actual keyboard events and the
# game's combat loop. No direct writes to health, cooldowns or attack state.
const B=preload("res://scripts/battle.gd")
func _initialize():run.call_deferred()
func key(code,pressed):
 var e=InputEventKey.new()
 e.keycode=code
 e.physical_keycode=code
 e.pressed=pressed
 Input.parse_input_event(e)
 Input.flush_buffered_events()
func tap(code):
 key(code,true)
 key(code,false)
func run():
 var game=preload("res://trial.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.mode="fight"
 game.realm.show()
 game.g.focus(true)
 var g=game.g
 var left=0
 var hits=[]
 for i in 353:
  var hp=g.life
  if i==32 or i==254:tap(KEY_R)
  if g.warning>.52 and g.warning<.81 and g.cooldown[4]<=0. and left==0 and g.phase==B.DUEL:
   key(KEY_A,true)
   tap(KEY_E)
   left=5
  game.fight(1./30.)
  if left>0:
   left-=1
   if left==0:key(KEY_A,false)
  game.hud.queue_redraw()
  if hp!=g.life:
   hits.append(g.life)
   print("Frame ",i," boss ",hp," to ",g.life," player ",g.hp," spirit ",g.qi," penalty ",g.frost_penalty)
  await process_frame
  if g.phase==B.BURST and g.t>.73:break
 if left>0:key(KEY_A,false)
 if hits!=[1525.,0.] or g.frost_casts!=2 or g.hp!=80. or g.phase!=B.BURST:
  push_error("Expected two clean hits and 20 self-damage")
  quit(1)
  return
 print("TWO FLOWERS PASS")
 game.shutdown()
