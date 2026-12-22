extends RefCounted
# Inspection uses the live actor and the same action state machine as combat.
const LABEL=["凌空","并指引剑","剑雨","乾蓝冰焰","辟邪神雷","三式御剑","风雷翅","三十六剑","青竹蜂云剑"]
const PERIOD=[4.3,2.41,1.62,1.71,1.42,2.454,1.91,12.,9.]
const SCORE=[[],[[.27,"gather"],[1.09,"volley"]],[[.24,"rain"]],[[.25,"ice"]],[[.25,"volt"]],[[.2,"blade",0],[.61,"blade",1],[1.08,"blade",2]],[[.25,"dash"]],[],[]]
var turn=.55
var pitch=.023
var distance=2.03
var lift=.213
var slow=.46
var frozen=false
var fx=true
var index=0
var elapsed=0.
var at=0
var clean=false
var drag=false

func frame(cam,hero):
 var center=hero.position+Vector3.UP*lift+Vector3.FORWARD*.071
 cam.fov=38.
 cam.position=center+Vector3.BACK.rotated(Vector3.RIGHT,-pitch).rotated(Vector3.UP,turn)*distance
 cam.look_at(center,Vector3.UP)

func choose(game,i):
 var next=posmod(i,LABEL.size())
 if next!=index:
  if next==8:
   turn=.0
   lift=.16
   pitch=.0
   distance=1.54
  elif next==7:
   turn=.24
   lift=.12
   pitch=.19
   distance=6.18
  elif next==3:
   turn=-1.02
   lift=.422
   pitch=.084
   distance=2.69
  elif index>=7 or index==3:
   turn=.55
   lift=.213
   pitch=.023
   distance=2.03
 index=next
 elapsed=0.
 at=0
 frozen=false
 game.realm.marks.clear()
 game.realm.tailor.reset()
 game.g.cooldown[4]=0.
 game.g.charge=0.
 game.g.volley=0.
 game.realm.shift_age=3.
 game.realm.wings.open=0.

func update(game,dt):
 if frozen: dt=0.
 dt*=slow
 elapsed+=dt
 if elapsed>PERIOD[index]: choose(game,index)
 var g=game.g
 var stage=game.realm
 var score=SCORE[index]
 while at<score.size() and elapsed>=score[at][0]:
  var beat=score[at]
  var action=beat[1]
  var part=beat[2] if beat.size()>2 else 0
  if action=="dash":g.cooldown[4]=2.25
  var cue=[action,g.p,g.p if action=="dash" else g.enemy,0,part,[.23,.263,.32][part]]
  stage.event(cue)
  game.sound(["blade","sweep","lance"][part] if action=="blade" else action)
  at+=1
 g.cooldown[4]=maxf(0.,g.cooldown[4]-dt)
 g.charge=elapsed-.27 if index==1 and at==1 else 0.
 g.volley=maxf(0.,1.62-elapsed) if index==1 and at==2 else 0.
 stage.refresh(g,dt)

func input(game,e):
 if e is InputEventMouseButton:
  if e.button_index==MOUSE_BUTTON_LEFT: drag=e.pressed
  if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
   distance=clampf(distance+(-.156 if e.button_index==MOUSE_BUTTON_WHEEL_UP else .156),.941,8.1)
 if e is InputEventMouseMotion and drag:
  turn-=e.relative.x*.008
  pitch=clampf(pitch+e.relative.y*.007,-.73,.73)
 if not (e is InputEventKey and e.pressed and !e.echo): return
 match e.keycode:
  KEY_ESCAPE,KEY_P: game.menu()
  KEY_LEFT: choose(game,index-1)
  KEY_RIGHT: choose(game,index+1)
  KEY_SPACE: frozen=!frozen
  KEY_UP: lift=minf(.62,lift+.119)
  KEY_DOWN: lift=maxf(-.56,lift-.119)
  KEY_T: slow=1. if slow<.99 else .32
  KEY_H: game.realm.change_attire()
  KEY_X: fx=!fx
  KEY_TAB: clean=!clean

func paint(ui):
 if clean: return
 ui.box(0,0,1280,4,ui.ink)
 ui.box(0,0,1280*elapsed/PERIOD[index],4,ui.gold)
 ui.write("韩  立    /    "+("玄甲" if ui.owner_game.realm.armored else "元婴服"),47,58,20,ui.gold,true)
 ui.write(LABEL[index],43,121,47,ui.paper,true)
 ui.write("%02d    ───    %02d"%[index+1,LABEL.size()],49,158,16,ui.pale)
 ui.write("←  →   切换招式",49,204,16,ui.paper)
 ui.write(("定格" if frozen else "%.2f ×"%slow)+"     /     "+("灵光开" if fx else "灵光关"),1234,56,16,ui.gold,false,2)
 for j in 24:ui.box(0,720-j*4,1280,4,Color(ui.ink,.87*(1-j/24.)))
 ui.mid("拖动旋转   ·   滚轮缩放   ·   ↑ ↓ 调整高度   ·   空格定格   ·   T 变速   ·   X 灵光   ·   H 换装   ·   Tab 隐藏界面   ·   Esc 返回",689,16,ui.paper)
