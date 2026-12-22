extends SceneTree
const B=preload("res://scripts/battle.gd")
const Guide=preload("res://scripts/guide.gd")
var count=0
var failures=0
func check(v,desc):
 count+=1
 if not v:
  push_error(desc)
  failures+=1

func _initialize():
 for hz in [20,30,60,120]:
  var g=B.new()
  var events={}
  for i in 150*hz:
   var v=Guide.input_for(g)
   g.step(1.0/hz,v[0],v[1])
   for ev in g.events: events[ev[0]]=true
   g.events.clear()
   if g.phase==B.BURST and g.t>=1: g.begin_search()
   if g.phase in [B.WON,B.LOST]: break
  print("guide hz=",hz," phase=",g.phase," time=",g.duration," HP=",g.hp," hits=",g.best," dodges=",g.dodged)
  check(g.phase==B.WON and g.beads==0,"win by normal inputs")
  for k in ["blade","ice","volt","rain","dash","rage","explode","found","open","exit","gather","volley"]:
   check(events.has(k),k)
 var q=B.new()
 for i in 6:q.step(.032,B.GATHER,Vector3.ZERO)
 check(q.charge>0 and q.qi==100.,"charge before cost")
 q.step(.032,0,Vector3.ZERO)
 check(q.charge==0 and q.qi==76 and q.pending[0][2]==96,"tap sends rain")
 q=B.new()
 for i in 18:q.step(.05,B.GATHER,Vector3.ZERO)
 check(q.discharge==1 and q.charge==0 and q.life==B.MAX_HP,"charged shot has travel")
 q.warning=.74
 for i in 6:q.step(.05,B.GATHER,Vector3.ZERO)
 check(q.stun>0 and q.warning==0 and q.life==B.MAX_HP-174,"charged shot interrupts enemy")
 for i in 132:q.step(.05,B.GATHER,Vector3.ZERO)
 check(q.discharge==1,"one volley per hold")
 q=B.new()
 for i in 6:q.step(.05,B.GATHER,Vector3.ZERO)
 q.step(.03,B.GATHER|B.DASH,Vector3.RIGHT)
 check(q.charge==0 and q.pending.is_empty() and q.qi==100,"dash cancels charge")
 q=B.new()
 q.qi=8
 q.step(.05,B.GATHER,Vector3.ZERO)
 check(q.charge==0 and q.cooldown[1]==0,"insufficient mana cancels charge")
 var s=B.new()
 s.step(.8,B.FROST,Vector3.ZERO)
 check(s.frost_time>0. and s.qi==70 and s.hp==90 and s.t<=.05,"instant flower + dt cap")
 s.step(.03,B.FROST,Vector3.ZERO)
 check(s.qi>70 and s.qi<70.02,"cooldown and frost recovery")
 while s.frost_time>0: s.step(.02,0,Vector3.ZERO)
 check(s.chilled>2. and s.life==1525,"ice hit and freeze")
 s.step(.03,B.VOLT,Vector3.ZERO)
 check(s.chilled==0 and s.life==B.MAX_HP-1525,"lightning telegraphs before damage")
 for i in 4: s.step(.03,0,Vector3.ZERO)
 check(s.stun>0 and s.life==B.MAX_HP-1660,"ice and thunder")
 s.qi=0
 s.step(.03,B.RAIN,Vector3.ZERO)
 check(s.cooldown[1]==0,"no mana")
 s=B.new()
 s.step(.02,B.SWORD,Vector3.ZERO)
 check(s.life==B.MAX_HP and s.pending.size()==1,"sword in flight")
 for i in 6: s.step(.05,0,Vector3.ZERO)
 check(s.life==B.MAX_HP-14 and s.pending.is_empty(),"sword reaches target")
 for i in 20: s.step(.05,B.SWORD,Vector3.ZERO)
 check(s.life==B.MAX_HP-14-17-36,"three different cuts")
 s=B.new()
 s.warning=.31
 s.attack=1
 s.mark=s.p
 s.step(.03,B.DASH,Vector3.RIGHT)
 for i in 10: s.step(.04,0,Vector3.ZERO)
 check(s.hp==100 and s.countered==1 and s.pending.size()==1,"timed escape")
 for i in 12: s.step(.04,0,Vector3.ZERO)
 check(s.life==B.MAX_HP-65 and s.stun>0,"counter follow-up")
 s=B.new()
 s.warning=.59
 s.attack=1
 s.mark=s.p
 s.step(.03,B.DASH,Vector3.RIGHT)
 for i in 19: s.step(.04,0,Vector3.ZERO)
 check(s.hp==100 and s.countered==0,"early dodge")
 s=B.new()
 for i in 1500: s.step(.05,0,Vector3.ZERO)
 check(s.phase==B.LOST and s.hp==0,"idle death")
 s=B.new()
 s.begin_search(true)
 s.step(.05,B.PEARL,Vector3.ZERO)
 check(s.beads==1 and s.phase==B.SEARCH,"no pearl without seeing")
 s.focus(true)
 for i in 33: s.step(.05,B.EYE,Vector3.ZERO)
 s.step(.05,B.PEARL,Vector3.ZERO)
 check(s.ready and s.phase==B.SEARCH,"must get closer")
 s.p=B.RIFT*21
 s.step(.05,0,Vector3.ZERO)
 s.step(.05,B.PEARL,Vector3.ZERO)
 check(s.phase==B.GAP and s.beads==0,"open")
 for i in 165: s.step(.05,0,Vector3.ZERO)
 check(s.phase==B.SEARCH and s.beads==1 and not s.ready,"window expired and refunded")
 print("Checks: ",count," failed: ",failures)
 quit(1 if failures else 0)
