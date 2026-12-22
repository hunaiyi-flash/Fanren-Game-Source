extends Control
const B=preload("res://scripts/battle.gd")
const cover=preload("res://art/hero.jpg")
const paper=Color("fff5de")
const gold=Color("e9c587")
const pale=Color("b6c8cb")
const jade=Color("91f4db")
const red=Color("ff897c")
const ink=Color("0b141a")
const major=Rect2(94,422,256,58)
var owner_game
var serif=SystemFont.new()
var sans=SystemFont.new()
var numbers=[]
var mouse=Vector2.ZERO
var clock=0.0
func _ready():
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=MOUSE_FILTER_IGNORE
 serif.font_names=PackedStringArray(["KaiTi","STKaiti","FangSong","SimSun","Microsoft YaHei"])
 sans.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])

func box(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)

func write(t,x,y,sz,c=paper,style=false,a=0,shade=true):
 var font=serif if style else sans
 var pos=Vector2(x,y)
 if a!=0: pos.x-=round(font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*(.5 if a==1 else 1.0))
 if shade: draw_string_outline(font,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color(.009,.025,.039,.71))
 draw_string(font,pos,t,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)

func mid(t,y,sz,c=paper,style=false): write(t,640,y,sz,c,style,1)

func lozenge(x,y,r,col):
 draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),col)

func button(r,t,key,primary):
 var active=r.has_point(mouse)
 draw_rect(r,Color("f9de9f") if active else (gold if primary else Color("10191fec")))
 draw_rect(r,gold if primary else Color(gold,.55),false,1.2)
 var c=ink if primary or active else paper
 write(t,r.position.x+22,r.get_center().y+8,23,c,true,0,false)
 write(key,r.end.x-18,r.get_center().y+6,14,c,false,2,false)

func title():
 box(0,0,1280,720,ink)
 draw_texture_rect(cover,Rect2(28,0,1280,720),false,Color(1.24,1.2,1.16))
 for i in 184:
  box(i*5,0,5.3,720,Color(Color("080f14"),smoothstep(144.,51.,float(i))))
 for i in 58:
  box(0,720-3*i,1280,3.2,Color(ink,.76*pow(1.-float(i)/58,2)))
 for i in 58:
  var xy=Vector2(68+fmod(53.8*i+12*sin(clock*.41+i),1100),687-fmod(i*218.+clock*(7+i%5),663.))
  draw_circle(xy,.6+(i%4)*.36,Color(gold,.24+.18*sin(i+clock)))
 box(94,99,57,1,gold)
 write("凡 人 修 仙 传    /    慕 兰 赌 战",168,105,18,gold,true)
 write("血罗罩",86,264,122,paper,true)
 box(473,165,40,82,Color("a0382a"))
 draw_rect(Rect2(476,168,34,76),Color("f3c5a8"),false,1)
 write("破",493,199,25,paper,true,1,false)
 write("阵",493,231,25,paper,true,1,false)
 write("阵 前 斗 法    ·    韩 立",98,320,25,gold,true)
 write("展风雷双翅，驭三十六剑破血牢。",96,366,18,pale)
 button(major,"入 阵", "ENTER",true)
 write("H    换装     /     "+("玄甲" if owner_game.realm.armored else "元婴服"),94,675,15,gold)
 write("M  "+("开启声音" if owner_game.mute else "静音")+"       F11  全屏       Esc  退出",1212,675,15,pale,false,2)

func meter(x,y,w,amount,col):
 box(x-1,y-1,w+2,8,Color("05090ac9"))
 box(x,y,w,6,Color("313238"))
 box(x,y,w*clampf(amount,0,1),6,col)
 box(x,y,w*clampf(amount,0,1),1,Color(paper,.58))

func emblem(p,idx,c):
 if idx in [0,1]:
  var n=1 if idx==0 else 3
  for j in n:
   var a=.57 if n==1 else (j-1)*.46
   var up=Vector2.UP.rotated(a)
   var side=up.orthogonal()
   var q=p+side*(0 if n==1 else (j-1)*5.)
   var h=16 if n==1 else 12
   draw_colored_polygon(PackedVector2Array([q+up*h,q+side*2-up*4,q-up*7,q-side*2-up*4]),c)
   draw_line(q-up*4-side*4,q-up*4+side*4,c,1.42,true)
   draw_line(q-up*4,q-up*12,c,1.6,true)
 elif idx==2:
  var pts=PackedVector2Array()
  for xy in [[7,-16],[-9,2],[-1,2],[-6,16],[11,-4],[3,-4]]:
   pts.append(p+Vector2(xy[0],xy[1]))
  draw_colored_polygon(pts,c)
 elif idx==3:
  for j in 8:
   var d=Vector2.UP.rotated(j*PI/4.)
   var b=d.orthogonal()*2.9
   var points=PackedVector2Array([p+d*2.,p+d*9.+b,p+d*16.,p+d*9.-b,p+d*2.])
   draw_colored_polygon(points.slice(0,4),Color(c,c.a*.42))
   draw_polyline(points,c,1.13,true)
  draw_circle(p,3.,c)
 elif idx==4:
  for s in [-1,1]:
   for j in 4:
    var q=p+Vector2(2*s,2+j*3)
    draw_colored_polygon(PackedVector2Array([q,q+Vector2(s*(16-j*2),-14+j*2),q+Vector2(s*(9-j*2),-4+j),q+Vector2(0,3)]),c)
 elif idx==5:
  for s in [-1,1]:
   draw_arc(p+Vector2(0,s*8),16,-s*PI*.5-1.07,-s*PI*.5+1.07,19,c,1.52,true)
  draw_circle(p,4,c)
 else:
  draw_circle(p,8,c)
  draw_arc(p,13,-1.4,3.5,25,c,1.42,true)
  lozenge(p.x+9,p.y+9,3,c)

func compass(g,duel,i,x,cd,off,key,title):
 var symbol=i if duel else [5,6,4][i]
 var c=[gold,jade,Color("ffe071"),Color("9bddff"),Color("90edff"),gold,jade][symbol]
 var at=Vector2(x,636)
 var full=cd<=0 and not off
 var hot=g.charge>0 and symbol==1
 var factor=1.-cd/(B.CD[i if duel else 4])
 if hot:factor=g.charge/B.FOCUS_SPAN
 draw_circle(at,30,Color("050e14d7"))
 draw_arc(at,29,-PI,PI,55,Color(gold,.38),1.,true)
 draw_arc(at,25,-PI,PI,51,Color(pale,.21),1.,true)
 draw_arc(at,27,-PI*.5,-PI*.5+TAU*clampf(factor,.005,1),55,Color(c,.87 if full else .5),2.4 if hot else 1.48,true)
 if cd>.01:
  write("%.1f"%cd,x,642,17,pale,false,1)
 else: emblem(at,symbol,Color(c,1. if full else .4))
 lozenge(x,606,3.3,c if full else pale)
 write(key+"  "+("聚剑" if hot else title),x,694,16,paper if full else pale,false,1)

func draw_status(g):
 for i in 32:
  var a=.72*pow(1-i/32.,1.55)
  box(0,i*4,1280,4.1,Color(ink,a))
  box(0,716-i*4,1280,4.1,Color(ink,a))
 write("韩立",43,52,26,paper,true)
 write("元婴初期",109,51,14,gold)
 for i in 2:
  var v=g.hp if i==0 else g.qi
  meter(45,65+i*18,193,v/100,Color("eb6c54") if i==0 else Color("49d4bf"))
  write(str(floori(v+.00001)),247,74+i*18,14,paper)
  write("气血" if i==0 else "灵力",287,74+i*18,13,pale)
 if g.frost_penalty>0.:
  box(42,101,234,27,Color("081828bd"))
  meter(45,128,224,g.frost_penalty/B.EXHAUSTION,Color("5acfff"))
  write("灵力恢复 −90%%     %d 秒"%ceili(g.frost_penalty),52,121,15,Color("a2eaff"))
 elif g.phase==B.DUEL:
  write("R  乾蓝冰焰   −10 气血  −30 灵力",44,120,14,Color("a2eaff"))
 if g.phase==B.DUEL:
  mid("黑袍血尸" if g.life>B.MAX_HP*.5 else "黑袍血尸  ·  狂化",47,27,paper,true)
  meter(440,62,400,g.life/B.MAX_HP,Color("dc463a"))
  for dx in [-1,1]:
   draw_line(Vector2(640+dx*204,65),Vector2(640+dx*251,65),Color(gold,.62),1.)
   lozenge(640+dx*207,65,4,gold)
   lozenge(640+dx*252,65,1.8,gold)
  lozenge(640,65,4,gold)
  mid("%d   /   %d"%[roundi(g.life),roundi(B.MAX_HP)],91,15,paper)
  if g.chain>=2: write(str(g.chain)+"  连击",45,164,21,gold,true)
 elif g.phase==B.SEARCH:
  mid("血罗罩　·　寻隙",52,26,gold,true)
  meter(508,69,264,g.scan,gold)
 elif g.phase==B.GAP:
  mid("缺口闭合    %.1f 秒"%g.window,55,25,jade)
  meter(508,69,264,g.window/8,jade)
 write("壹    /    阵 前 赌 战" if g.phase==B.DUEL else "贰    /    破 罩 脱 身",1230,51,19,gold,true,2)
 write("青雷珠  ×  "+str(g.beads),1230,84,16,paper,false,2)
 if g.phase==B.DUEL:
  var count=owner_game.realm.cuts.flights.size()
  write("在身 %02d    在途 %02d"%[36-count,count],1230,117,16,jade,false,2)
 var tag="已追踪目标" if g.auto_aim else "F  追踪目标"
 write(tag,44,652,17,jade)
 write("H  换装    Tab  操作    Esc  暂停",44,684,15,pale)
 write("空格 ↑    Ctrl ↓    Shift 加速",1235,684,15,pale,false,2)
 write("W A S D   御空",1235,652,16,paper,false,2)
 var duel=g.phase==B.DUEL
 var names=B.NAMES if duel else ["灵眼","青雷珠","雷遁"]
 var keys=["左键","Q","右键","R","E"] if duel else ["V","G","E"]
 for i in names.size():
  var x=640+(i-(names.size()-1)*.5)*109
  var cd=g.cooldown[i] if duel else (g.cooldown[4] if i==2 else 0.0)
  var off=(duel and (g.qi<B.COST[i] or (i==3 and g.hp<=B.FROST_BLOOD))) or (!duel and i==1 and (!g.ready or g.beads==0))
  compass(g,duel,i,x,cd,off,keys[i],names[i])

func draw_aim(g):
 var cam=owner_game.realm.camera
 var goal=g.target()
 var d=goal.distance_to(g.p)
 if g.phase==B.DUEL or (g.phase==B.SEARCH and (g.vision or g.ready)) or g.phase==B.GAP:
  var behind=cam.is_position_behind(goal)
  var v=cam.unproject_position(goal) if !behind else Vector2(640,350)
  if behind or not Rect2(48,68,1184,540).has_point(v):
   var x=105 if (goal-g.p).dot(cam.global_basis.x)<0 else 1175
   write("◀  F" if x==105 else "F  ▶",x,350,21,gold,false,1)
  else:
   var c=jade if g.locked else gold
   var tag=("%.0f 米"%d)
   if g.phase==B.SEARCH and abs(g.p.y-goal.y)>5: tag+=("  ↑" if goal.y>g.p.y else "  ↓")
   write(tag,v.x,clampf(v.y-74,107,528),15,c,false,1)
   if g.phase==B.DUEL:
    for j in 4:
     draw_arc(v,26,j*PI/2+.54,j*PI/2+1.03,9,Color(c,.86),1.8,true)
 draw_circle(Vector2(640,360),2.2,Color(paper,.85))
 for num in numbers:
  if !cam.is_position_behind(num[0]):
   var pos=cam.unproject_position(num[0])
   if num[1]==B.FROST_DAMAGE:
    write("−%d"%roundi(num[1]),pos.x+106,pos.y-48-num[2]*89,39,Color(Color("bcfaff"),1.-num[2]*.76),false,0,true)
   else:
    write(str(num[1]),pos.x+42+num[3],pos.y-24-num[2]*89,25 if num[1]<50 else 32,Color(paper if num[1]<50 else gold,1-num[2]),true,0,num[2]<.45)
 var tip=""
 if g.t<2.6: tip="按住左键御剑　·　点按 Q 剑雨　·　长按 Q 齐射"
 if g.t>3. and g.t<8. and not g.warning and g.frost_casts==0: tip="R 冰花索敌　·　削去半血　·　回灵减速 30 秒"
 if g.frost_time>0.:tip="乾蓝冰焰　·　追踪中"
 elif g.chilled>0.:tip="冰封后接右键神雷"
 if g.charge>0:
  tip="聚剑　·　蓄满后自动齐射"
  meter(533,535,214,g.charge/B.FOCUS_SPAN,jade)
 if g.phase==B.SEARCH:
  tip="按住 V 开启明清灵眼　·　按 F 对准裂隙"
  if g.vision and not g.ready: tip="稳住灵眼，辨认金纹" if g.locked else "按 F 转向裂隙"
  if g.ready: tip="按 F 对准　·　按 W 接近至八米内" if d>8 else "按 G 祭出青雷珠"
 if g.phase==B.GAP: tip="松开方向键，按 E 雷遁穿过缺口"
 if !g.locked and g.phase==B.DUEL and g.frost_time<=0: tip="按 F 或左键追踪黑袍人" if d<40 else "按 F 或左键对准后按 W 靠近"
 if g.warning>0:
  var inside=g.exposed()
  var name=["血刃","血鞭","血雾弹"][g.attack%3] if g.phase==B.DUEL else "血煞"
  tip=name+"将至　·　按 A 或 D 横移，配合 E 雷遁" if inside else "已离开落点"
  if inside and g.warning<=.47 and g.phase==B.DUEL and g.cooldown[4]<=0:
   tip="此刻按 E 雷遁，飞剑将自动反击"
  meter(520,534,240,g.warning/g.windup,gold if g.warning<=.47 else (red if inside else jade))
 if g.note_time>0 and g.phase!=B.GAP: mid(g.note,159,24,gold,true)
 if !tip.is_empty():
  for n in 16:
   box(640-17*(n+1),545,17.3,36,Color(ink,.73*(1.-pow(n/16.,3.))))
   box(640+17*n,545,17.3,36,Color(ink,.73*(1.-pow(n/16.,3.))))
  mid(tip,570,18,red if g.warning>0 and g.exposed() else paper)

# No external video needed. The same input events advance a card or a clip.
const STORY=[
 ["天一城","董萱儿与韩立刚说上几句，云露便在一旁开了口。","一股神识压了过来。韩立要接下试探，还是直接斗法？"],
 ["神识交锋","第三重神识消散，合欢老魔出面叫停。","阵前战鼓已响，韩立随众人赶往边界。"],
 ["十人赌战","天南十位元婴修士分赴十座光罩。","韩立入阵时，一名黑袍法士已等候多时。"],
 ["隔阵相望","白光遮住了阵外的人影。","韩立察觉不到对手的呼吸，只闻到一丝血腥气。"],
 ["阵前交手","黑袍翻卷，一道血刃破空而来。","韩立祭出青竹蜂云剑，封住来路。"],
 ["十罩尽赤","十具血尸同时自爆，白色光罩尽数染赤。","韩立被困血罗罩，必须尽快寻出破绽。"]
]
func chapter_card(id,t):
 var entry=STORY[id]
 draw_texture_rect(cover,Rect2(0,0,1280,720),false)
 box(0,0,1280,720,Color(ink,.65))
 write("慕 兰 赌 战",100,147,18,gold,true)
 box(100,170,56,2,gold)
 write(entry[0],94,293,64,paper,true)
 write(entry[1],100,385,25,paper)
 write(entry[2],100,438,23,pale)
 write("Enter   继续",1182,629,17,paper,false,2)
 box(100,652,1080,2,Color(gold,.24))
 box(100,652,1080*clampf(t/owner_game.CARD_TIME,0.,1.),2,gold)

func _draw():
 var game=owner_game
 if !game: return
 var g=game.g
 if game.mode=="menu":
  title()
  return
 if game.mode=="study":
  game.realm.study.paint(self)
  if game.hold:
   mid("观摩暂停　·　按空格继续",376,25,jade)
  return
 if game.mode=="clip" and game.story_card:
  chapter_card(4+game.clip,game.timer)
 elif game.mode=="clip":
  box(0,0,1280,31,Color.BLACK)
  box(0,673,1280,47,Color.BLACK)
  write("第 205 集    /    "+("阵前相逢" if game.clip==0 else "血尸自爆"),32,703,15,gold)
  write("Enter  跳过",1244,703,15,paper,false,2)
 elif game.mode=="probe":
  mid("十罩尽赤　·　试破禁制",87,27,gold,true)
  box(0,557,1280,163,Color(ink,.78))
  mid("韩立",595,21,gold,true)
  mid(game.relics[game.relic]+"也破不开此罩……" if game.relic<4 else "连辟邪神雷也无效，只有试试青雷珠了。",642,27,paper,true)
  write("Enter  跳过",1236,692,15,pale,false,2)
 elif game.mode=="fight":
  if g.phase==B.BURST: mid("十尸同爆",520,44,red,true)
  elif g.phase==B.WON or g.phase==B.LOST:
   var ok=g.phase==B.WON
   box(0,0,1280,720,Color("040c14a9"))
   mid("慕 兰 赌 战     /     血 罗 罩",187,19,gold,true)
   mid("破 罩 而 出" if ok else "气 血 耗 尽",298,78,paper,true)
   mid("斗法 %.1f 秒      最高连击 %d      闪避 %d 次      反击 %d 次"%[g.duration,g.best,g.dodged,g.countered],359,21,pale)
   mid("十座光罩尽化血牢。身后，还有同道未曾脱困。" if ok else "红线锁定的是蓄力那一刻的位置，横移便可避开。",427,23,gold,true)
   mid("Enter  再战一次        Esc  返回标题" if ok else "Enter  从此段重试        Esc  返回标题",535,19,paper)
   mid("非官方粉丝二创，视频素材版权归原权利人",669,14,pale)
  else:
   draw_status(g)
   draw_aim(g)
 if game.hold:
  box(0,0,1280,720,Color("070e16e8"))
  mid("暂  歇",125,47,gold,true)
  var rows=["移动鼠标调整视角　·　滚轮调远近　·　F 重新追踪","W A S D 飞行　·　空格上升　·　Ctrl 下降　·　Shift 加速","左键御剑　·　点按 Q 剑雨，长按齐射　·　R 乾蓝冰焰接右键神雷","乾蓝冰焰耗 10 气血和 30 灵力，削敌最大气血的一半，回灵减慢 90% 持续 30 秒","方向键配合 E 雷遁，躲开红色预警圈","按住 V 观纹　·　八米内 G 破罩　·　松开方向键按 E 出罩","H 切换服装　·　M 静音　·　F11 全屏"]
  for i in rows.size(): mid(rows[i],190+i*48,19,paper)
  mid("Esc  继续        Backspace  返回标题",590,22,jade)
 if game.mute: write("静音",1222,123,14,pale,false,2)
