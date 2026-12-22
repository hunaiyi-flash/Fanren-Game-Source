extends SceneTree
const D=preload("res://scripts/duet.gd")
var tested=0
var errors=0
func check(v,m):
 tested+=1
 if not v:
  errors+=1
  push_error(m)
func _initialize():
 for route in ["li","han"]:
  for hz in [20,30,60,120]:
   var g=D.new()
   var kinds={}
   for frame in range(hz*115):
    if route=="li" and g.t>2.12 and !g.li:g.transform_form()
    var pilot=g.pilot()
    g.duel(1./hz,pilot[0],pilot[1])
    for ev in g.events:kinds[ev[0]]=1
    g.events.clear()
    if g.phase!=D.DUEL:break
   print(route," ",hz," Hz ",g.phase," duration ",g.duration," HP ",g.hp," casts ",g.scores)
   check(g.phase==D.BURST and g.life==0. and g.hp>0.,"win")
   check(g.li==(route=="li"),"form")
   if g.li:
    for v in ["steel","wheel","fist","prison","petals","change","ascend","sunder"]:check(kinds.has(v),v)
   if route=="han":check(g.frost_casts==1 and kinds.has("blade"),"Han gear")
 var g=D.new()
 for i in 4000:g.duel(.025,0,Vector3.ZERO)
 check(g.phase==D.LOST and g.attack>=4,"Yun skills")
 g=D.new()
 g.hp=62
 g.qi=41
 g.transform_form()
 check(g.li and g.hp==62 and g.qi==41,"Li")
 g.transform_form()
 check(!g.li and g.hp==62 and g.qi==41,"Han restored")
 g.transform_form()
 check(g.li and g.hp==62 and g.qi==41 and g.events.size()==3,"swap")
 g.locked=true
 g.edge=3
 g.stacks=6
 g.art(3)
 check(g.qi==7 and g.hp==62 and g.stacks==0 and g.frost_time==0 and g.pending.size()==3 and g.pending[0][2]+g.pending[1][2]+g.pending[2][2]==254.,"prison costs and seals")
 for i in 32:g.duel(.043,0,Vector3.ZERO)
 check(g.life==2796. and g.bound>2.4,"bind")
 g.qi=20
 g.art(2)
 check(g.pending[-1][2]==236. and g.bound==0.,"fist finisher")
 g=D.new()
 g.zone=.9
 g.warning=.1
 g.mark=g.p
 g.danger(.11)
 check(g.zone==0 and g.hp==100,"block")
 print("Branches ",tested," failed ",errors)
 quit(1 if errors else 0)
