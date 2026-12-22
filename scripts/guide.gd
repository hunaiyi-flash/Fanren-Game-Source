extends RefCounted
const B=preload("res://scripts/battle.gd")
# The demonstration only uses tracking, skill buttons and movement.
static func input_for(g):
 var axis=Vector3.ZERO
 var keys=0
 if g.phase==B.DUEL:
  g.auto_aim=true
  if g.t>1.25:
   keys=B.SWORD
   if (g.t>3.44 and g.frost_casts==0) or g.frost_time>0 or g.chilled>1.47: keys=0
   if g.t>3.92 and g.frost_casts==0 and g.cooldown[2]<=0 and g.qi>=46 and g.warning<=0:
    keys|=B.FROST
   elif g.chilled>0 and g.chilled<1.39:
    keys|=B.VOLT
   elif g.cooldown[3]>2.35 and g.frost_time<=0. and g.chilled<=0 and g.qi>=48: keys|=B.RAIN
  if g.t>8.0 and g.cooldown[1]<=0 and g.qi>=24 and (g.charge>0 or g.warning<=0):
   keys=B.GATHER
  if g.warning>0 and g.warning<.42 and g.cooldown[4]<=0:
   keys|=B.DASH
   axis.x=-1 if g.p.dot(Vector3.RIGHT.rotated(Vector3.UP,g.angle))>0 else 1
 elif g.phase==B.SEARCH and g.t>.92:
  g.auto_aim=true
  var d=g.target()-g.p
  if !g.ready: keys|=B.EYE
  if g.ready:
   if d.length()>5.6: axis.z=-1
   else: keys|=B.PEARL
   axis.y=clampf(d.y*.62,-1,1)
 elif g.phase==B.GAP and g.window<6.8:
  keys=B.DASH
 return [keys,axis]
