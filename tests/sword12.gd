extends SceneTree
const D=preload("res://scripts/duet.gd")
var n=0
var failed=0
func test(ok,what):
 n+=1
 if not ok:
  failed+=1
  push_error(what)

func _initialize():
 for hz in [20,30,60,120]:
  var dt=1./hz
  for way in ["wait","sidestep","block","walk","late","morph","ice","expiry"]:
   var g=D.new()
   g.transform_form()
   g.delay=25.
   # Hold an actual input through the three cuts, including both approach phases.
   for f in range(3*hz):
    g.duel(dt,D.SWORD,Vector3.ZERO)
    if g.reply>0.:break
   test(g.parries==1 and g.sword_hits==3 and g.life==2990.,"three contacts including parry")
   test(g.edge==3 and g.armed==false and g.threatened(),"unlock on blade catch")
   var aim=g.counter_end
   var old=g.life
   var hp=g.hp
   if way=="morph":g.transform_form()
   if way=="ice":g.hurt(3,100.,6)
   if way=="block":g.duel(dt,D.RAIN,Vector3.ZERO)
   if way=="expiry" or way=="sidestep":g.duel(dt,D.DASH,Vector3.ZERO)
   if way=="walk":
    for frame in int(.57*hz):g.duel(dt,0,Vector3.RIGHT)
   for frame in hz:
    if g.reply<=0.:break
    g.duel(dt,D.RAIN if way=='late' and g.reply<=dt else 0,Vector3.ZERO)
   test(g.reply==0. and aim==g.counter_end,"committed direction")
   if way in ["morph","wait"]:
    test(g.hp==hp-11. and g.counter_hits==1 and g.riposte<=0.,"palm connects even after swap")
    for i in hz:g.duel(dt,0,Vector3.ZERO)
    test(g.hp==hp-19. and g.counter_hits==1 and g.slams==1,"unanswered squeeze after one palm hit")
   elif way=="ice":
    test(g.hp==hp and g.riposte==0. and g.counter_hits==0,"freezing interrupts palm")
   elif way=="expiry":
    for i in roundi(1.21*hz):g.duel(dt,0,Vector3.ZERO)
    test(g.hp==hp and g.riposte==0.,"window expires")
   else:
    test(g.answered==1 and g.hp==hp and g.riposte>1.,"clean defense "+way)
    if way in ["late","block"]:test(g.zone==0. and g.scores[1]==1,"single tap consumes ward")
    if way=="sidestep":test(g.cooldown[4]>1. and not g.threatened(),"short side step")
    for f in hz:
     g.duel(dt,D.SWORD,Vector3.ZERO)
     if g.returns:break
    test(g.returns==1 and g.sword_hits==4 and g.riposte==0. and g.life<=old-49.,"one riposte "+way)
  var a=D.new()
  a.transform_form()
  a.delay=8.
  a.duel(dt,D.SWORD,Vector3.ZERO)
  a.duel(dt,D.DASH,Vector3.RIGHT)
  for i in hz:a.duel(dt,0,Vector3.ZERO)
  test(a.life==D.MAX_HP and a.sword_hits==0,"dash cancels approach")
  var b=D.new()
  for f in range(hz*85):
   if b.t>2.12 and not b.li:b.transform_form()
   var input=b.pilot()
   b.duel(dt,input[0],input[1])
   b.events.clear()
   if b.phase!=D.DUEL:break
  print(hz," Hz. parries ",b.parries," defense ",b.answered," returns ",b.returns," dragon ",b.rewards," T ",b.apex_hits)
  test(b.life==0. and b.apex_hits>=1 and b.rewards>=1 and b.parries>=1 and b.returns>=1,"guide demonstrates all exchanges")
 print("Sword checks ",n," failed ",failed)
 quit(1 if failed else 0)
