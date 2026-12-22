extends "res://scripts/ink.gd"
const STILL=preload("res://art/decision.jpg")
const POSTER=preload("res://art/hero8.jpg")
const CARDS=[Rect2(114,477,504,128),Rect2(662,477,504,128)]
const rose=Color("ffa2cc")
const lavender=Color("e2d0ff")

func title():
 box(0,0,1280,720,ink)
 draw_texture_rect(POSTER,Rect2(0,0,1280,720),false)
 for j in 200:
  box(j*5,0,5.4,720,Color(ink,.89*(1.-smoothstep(184.,840.,j*5.))))
 for j in 49:
  box(0,720-j*4,1280,4.4,Color(ink,.89-j*.018))
 for j in 78:
  draw_circle(Vector2(fposmod(j*37.+clock*6.,1210.),649.-fposmod(j*21.+clock*(8+j%9),629.)),.5+j%3*.51,Color(gold,.42))
 write("凡 人 修 仙 传    /    慕 兰 赌 战",96,103,19,gold,true)
 box(96,128,49,2,gold)
 write("师恩",86,256,116,paper,true)
 write("照影",317,256,116,gold,true)
 write("云露问心   ·   凌虚御剑   ·   血罗罩破阵",96,327,23,paper,true)
 write("神识一试，抑或替师父讨回这一战？",97,370,18,pale)
 button(major,"从头入阵","ENTER",true)
 write("先过云露一关，方可入阵破罩",96,521,17,pale)
 write("H   换装 · "+("玄甲" if owner_game.realm.armored else "元婴服"),95,591,16,jade)
 write("非官方同人 · 个人非商用 · 源码版",95,676,14,pale)
 write("M  静音      F11  全屏      Esc  退出",1216,676,15,pale,false,2)

func veil():
 for j in 48:
  var a=.9*pow(1.-j/48.,1.3)
  box(0,j*4,1280,4.1,Color(ink,a))
  box(0,716-j*4,1280,4.1,Color(ink,a))

func decision(game):
 draw_texture_rect(STILL,Rect2(0,0,1280,720),false)
 for j in 92:
  box(0,720-j*4,1280,4.15,Color(Color("0a0712"),.98*(1.-smoothstep(17.,92.,j))))
 var pulse=.5+.5*sin(clock*1.9)
 var accent=Color("f1cf96")
 mid("云露神识外放，你如何应对？",459,29,paper,true)
 for s in [-1,1]:
  draw_line(Vector2(640+s*207,449),Vector2(640+s*366,449),Color(accent,.6),1.)
  lozenge(640+s*207,449,3.5,accent)
 for j in 2:
  var r=CARDS[j]
  var sel=game.choice==j
  var tone=accent if sel else Color("d9cdda")
  draw_rect(r,Color("291c2dee") if sel else Color("100e1bef"))
  draw_rect(r,Color(tone,.81+.18*pulse if sel else .41),false,1.6 if sel else 1.)
  if sel:
   draw_rect(r.grow(-5),Color(accent,.24),false,1.)
   for side in [-1,1]:lozenge(r.get_center().x+side*r.size.x*.5,r.get_center().y,6.5,tone)
  var center=r.get_center().x
  write("1    神识比拼" if not j else "2    直接斗法",center,538,30,tone,true,1)
  write("凝神挡下三重神识，接续正篇" if not j else "以韩立迎战，可按 O 化形李化元",center,579,17,paper,false,1)
 mid("←  →   选择             Enter   确认             鼠标左键   选择",670,16,Color("d5c9ce"))
 mid("非官方粉丝二创，视频素材版权归原权利人",707,13,Color("b0a5b4"))

func mind(game):
 draw_texture_rect(STILL,Rect2(0,0,1280,720),false)
 veil()
 box(0,0,1280,720,Color("0d071b",.39))
 var center=Vector2(640,353)
 var f=game.sync_ratio()
 var r=206.-f*157.
 var within=absf(f-.68)<=.14
 var c=jade if within else rose
 var locked=game.backlash>0.
 draw_circle(center,77.,Color(ink,.79))
 for i in 12:
  var a=i*TAU/12.+clock*.19
  draw_arc(center,99.,a,a+.49,14,Color(gold,.21),44.,true)
  for radius in [77.,121.]:
   draw_arc(center,radius,a,a+.49,16,gold,1.45,true)
  var q=center+Vector2.from_angle(a+.245)*99.
  lozenge(q.x,q.y,3.,gold)
 if not locked:
  draw_arc(center,r,0.,TAU,100,Color(c,.18),10.,true)
  draw_arc(center,r,0.,TAU,100,c,2.6,true)
  for j in 8:
   var pt=center+Vector2.from_angle(clock*1.54+j*PI*.25)*r
   lozenge(pt.x,pt.y,5.,c)
 mid("合 欢 宗     /     云 露",77,18,gold,true)
 mid("神 识 交 锋",131,39,paper,true)
 mid("凝神" if locked else ("出手" if within else "静候"),344,24,c,true)
 mid("F",387,28,paper,true)
 for j in 3:lozenge(584+j*56,558,10.,jade if j<game.seals else Color("695d73"))
 mid("时机未到，稳住心神" if locked else "光环收至金色范围时，按 F 或鼠标左键",622,22,paper,true)
 mid("已挡下   %d / 3    重神识"%game.seals,668,16,gold)

func ending(game,g):
 box(0,0,1280,720,Color.BLACK)
 var a=smoothstep(.06,.71,game.timer)
 if g.phase==B.BURST:
  mid("你击杀了合欢老魔的师弟。",325,41,Color(paper,a),true)
  mid("合欢老魔联合其余两大修士，将您击败。",401,33,Color(gold,smoothstep(.42,1.26,game.timer)),true)
 else:
  mid("生死道消",380,80,Color(Color("c76458"),a),true)
 if game.yun_cleared:mid("云 露 关 已 破     ·     旧 梦 初 醒",506,19,Color(jade,smoothstep(.74,1.4,game.timer)),true)
 mid(("Enter   回归正篇，随众入阵" if game.yun_cleared else "Enter   重选")+"       R   再战       Esc   返回标题",654,17,Color(pale,smoothstep(1.2,1.95,game.timer)))

func standings(g):
 veil()
 write("李化元" if g.li else "韩立",43,52,27,paper,true)
 write("一刻结丹巅峰" if g.li else "元婴初期",154,51,16,gold)
 for j in 2:
  var v=g.hp if not j else g.qi
  meter(45,65+j*18,201,v/100.,Color("e97669") if not j else (gold if g.li else jade))
  write(str(floori(v)),258,74+j*18,14,paper)
  write("气血" if not j else "灵力",296,74+j*18,14,pale)
 write("云  露",552,48,30,paper,true)
 write("元婴中期",654,46,16,rose,true)
 meter(438,62,404,g.life/B.MAX_HP,Color("ec649f"))
 for s in [-1,1]:lozenge(640+209*s,65,5,gold)
 mid("%d  /  3050"%roundi(g.life),92,15,pale)
 write(("旧 梦    /    月 下 花 海" if g.li else "阵 前    /    天 一 城"),1233,52,19,gold,true,2)
 write("相距 %d 米    ·    %d 米/秒"%[roundi(g.p.distance_to(g.enemy)),roundi(g.speed.length())],1235,88,15,pale,false,2)
 if !g.li:
  var n=owner_game.realm.cuts.flights.size()
  write(("在身 " if g.deployed else "收起 ")+"%02d    在途 %02d"%[36-n,n],1235,120,16,jade,false,2)
  write("半血 · 中距移形" if g.life<=B.MAX_HP*.5 else "近距移形",1235,150,15,rose,false,2)
 if g.frost_penalty>0.:write("回灵 −90%%    %d 秒"%ceili(g.frost_penalty),44,151,15,lavender)
 if g.note_time>0.:mid(g.note,159,22,gold,true)

func emblem(p,idx,c):
 if owner_game.mode!="duel" or !owner_game.g.li:
  super.emblem(p,idx,c)
  return
 if idx==0:
  draw_line(p+Vector2(-11,11),p+Vector2(12,-12),c,3.,true)
  draw_line(p+Vector2(-12,1),p+Vector2(-1,12),c,2.,true)
  lozenge(p.x+10,p.y-10,4,c)
 elif idx==2:
  draw_arc(p+Vector2(0,-6),7,.36,4.81,16,c,2.,true)
  draw_arc(p+Vector2(0,7),7,-2.7,1.8,16,c,2.,true)
  lozenge(p.x+6,p.y-6,4,c)
 elif idx==4:
  for j in 3:draw_arc(p+Vector2(-6+j*6,1),11,-1.78,1.04,14,c,1.6,true)
 else:
  draw_arc(p,15.,0.,TAU,32,c,1.3,true)
  for j in 8:
   var d=Vector2.UP.rotated(PI*j/4.)
   draw_line(p+d*7,p+d*12,c,2.,true)
  if idx==3:draw_rect(Rect2(p-Vector2.ONE*4.,Vector2.ONE*8.),c,false,1.8)
  else:draw_circle(p,4,c)
func fight_panel(game,g):
 if g.apex>0.:
  box(0,0,1280,45,Color("030713"))
  box(0,675,1280,45,Color("030713"))
  write("黄 枫 谷    /    一 刻 结 丹 巅 峰",42,30,15,gold,true)
  mid("万    剑    归    一" if g.apex<2.94 else "斩",636,35,gold,true)
  write("收剑后复归韩立" if g.waiting_swap else "李 化 元    ·    问 剑",1237,705,15,paper,true,2)
  return
 standings(g)
 if g.li:
  write("牌印" if g.unlocked() else "剑势",45,121,16,gold)
  for j in (6 if g.unlocked() else 3):lozenge(102+j*24,115,7,gold if j<(g.stacks if g.unlocked() else g.edge) else Color("4c5156"))
  write("O   复归韩立",1235,155,16,paper,false,2)
  meter(45,168,201,g.will*.01,gold)
  write("T   万剑归一    "+("可施放" if g.will>=100. else "%d%%"%int(g.will)),45,197,16,gold if g.will>=100. else pale)
  if g.zone>.05:write("护身金轮   %.1f"%g.zone,1234,125,16,gold,false,2)
 else:write("O   化形李化元　·　月下花海",44,122,18,gold,true)
 var c=game.realm.camera
 var close=g.li and (g.enemy.distance_to(g.p)<4.3 or g.dragon>0. or g.bound>0. or owner_game.court.magic.close_time>=.62 or owner_game.court.magic.pending_break)
 var framed=false
 if !close and not c.is_position_behind(g.enemy):
  var v=c.unproject_position(g.enemy)
  if Rect2(18,104,1245,475).has_point(v):
   framed=true
   for j in 4:draw_arc(v,31.,j*PI*.5+.49,j*PI*.5+1.08,8,jade if g.locked else rose,1.78,true)
   if g.li:write("%.0f 米"%g.p.distance_to(g.enemy),v.x,v.y-74,15,paper,false,1)
 if !framed and !g.li:
  var local=c.to_local(g.enemy)
  var d=Vector2(local.x,-local.y)
  if d.length()<.04:d=Vector2.RIGHT
  d=d.normalized()
  var point=Vector2(640.,353.)+d/maxf(absf(d.x)/534.,absf(d.y)/193.)
  var wing=d.orthogonal()*6.
  draw_colored_polygon(PackedVector2Array([point+d*13.,point+wing-d*6.,point-wing-d*6.]),gold)
  write("云露",point.x,point.y+28.,15,rose,true,1)
 for num in numbers:
  if not c.is_position_behind(num[0]):
   var at=c.unproject_position(num[0])
   var side=1. if at.x<965. else -1.
   var drift=(num[3]-38.)*.8
   write("−%d"%num[1],at.x+side*((162 if close else 81)+drift),at.y-17-num[2]*99+drift*.79,28,Color(gold,1.-num[2]))
 var tip="近身剑积印   ·   Q 祭牌   ·   R 合围后接右键金蛟" if g.li else ""
 if !g.li and g.rain_return>0.:
  tip="飞剑回环" if game.realm.cuts.flights.has(0) and game.realm.cuts.flights[0].landed else "三十六剑齐出"
 if g.li and !g.unlocked():tip="左键近身剑   ·   命中三次祭出麻将法器     %d / 3"%g.edge
 if g.li and g.will>=100.:tip="剑意已满   ·   收招后按 T 万剑归一"
 if g.shield>0:tip="花障减伤   ·   金蛟或合围破障" if g.li else "花障减伤   ·   乾蓝冰焰可穿透"
 if g.bound>0:
  box(439,515,402,67,Color("071322da"))
  tip="云露撑开花障　 %.1f 秒内按右键　金蛟破阵"%g.bound
  meter(489,526,302,g.bound/2.58,rose)
 if game.court.magic.pending_break:tip="金 蛟 破 障"
 if g.retaliation>0.:tip="花潮反震   ·   E 闪避"
 if not g.locked:tip="F 重新追踪云露"
 if g.warning>0:
  box(463,516,354,63,Color("071322bb"))
  tip=g.TECH[g.attack%4]+("   ·   A 或 D 配合 E 闪避" if g.exposed() else "   ·   已避开")
  meter(509,526,262,g.warning/g.windup,rose)
 if g.snared>0:tip="魅丝缠身   ·   E 解开"
 if g.li and g.riposte>0.:
  tip="破绽已现　 ·　 左键回身刺"
  meter(509,526,262,g.riposte/g.OPENING,gold)
 if g.reply>0.:
  box(439,515,402,67,Color("13091cce"))
  meter(489,526,302,g.reply/g.REPLY,rose)
  tip="云露架剑　·　横移脱身" if g.threatened() else "已避开掌劲　·　等待破绽"
  if g.threatened() and g.cooldown[4]<=0.:tip="云露架剑　·　E 踏风闪身"
  if g.li and g.zone>0.:tip="金牌护身　·　准备回刺"
  elif g.li and g.cooldown[1]<=g.reply and g.qi>=20. and g.threatened():tip+="　或 Q 格挡"
 if g.grip>0.:
  box(439,515,402,67,Color("190923ed"))
  meter(489,526,302,g.grip/g.GRIP_TIME,Color("df85ff"))
  tip="摄魂牵引　·　掌劲将至"
  if g.cooldown[4]<g.grip:tip="摄魂牵引　·　E 闪身挣脱"
  if g.li and g.cooldown[1]<g.grip and g.qi>=20.:tip+="　或 Q 破缚"
 mid(tip,567,18,rose if g.warning>0 or g.reply>0. or g.grip>0. else paper)
 for i in 5:
  var names=g.TITLES if g.li else B.NAMES
  var cd=g.cooldown[i]
  var cost=g.FEES[i] if g.li else B.COST[i]
  var at=640+(i-2)*112
  if !g.li:compass(g,true,i,at,cd,g.qi<cost or (i==3 and g.hp<=10),["左键","Q","右键","R","E"][i],names[i])
  else:
   var p=Vector2(at,627)
   var color=gold if g.qi>=cost and (g.unlocked() or i not in [1,3]) else Color("77736d")
   draw_circle(p,29,Color("081421df"))
   draw_arc(p,28,-PI*.5,-PI*.5+TAU*clampf(1.-cd/g.SPANS[i],.01,1.),44,color,1.84,true)
   if cd>.01:write("%.1f"%cd,at,633,16,paper,false,1)
   else:emblem(p,i,color)
   var label="回身刺" if i==0 and g.riposte>0. else names[i]
   write(["左键","Q","右键","R","E"][i]+" "+label,at,684,15,gold if label=="回身刺" else paper,false,1)
 write(("已锁定" if g.auto_aim else "F 追踪")+"    Esc 暂停",43,679,15,jade if g.auto_aim else gold)
 write("空格 上升    Shift 下降",1232,679,15,pale,false,2)
 var state="牌印" if g.li else "雷翼与飞剑"
 write("C  "+("收起" if g.deployed else "展开")+state,1232,650,15,jade if g.deployed else gold,false,2)

func _draw():
 var game=owner_game
 if not game:return
 if game.mode not in game.SUITE:
  super._draw()
  return
 var g=game.g
 match game.mode:
  "film" when game.story_card:chapter_card(game.movie_id,game.timer)
  "film":
   box(0,0,1280,38,Color(ink,.64))
   box(0,685,1280,35,Color(ink,.64))
   write(game.TAGS[game.movie_id],35,705,16,gold)
   write("非官方粉丝二创，视频素材版权归原权利人",30,28,14,pale)
   write("空格 / Enter   跳到抉择" if game.movie_id==0 else "空格 / Enter   跳过本段",1247,705,15,paper,false,2)
  "choice":decision(game)
  "mind":mind(game)
  "duel":fight_panel(game,g)
  "outcome":ending(game,g)
 if game.hold:
  box(0,0,1280,720,Color("050d17e9"))
  mid("暂  歇",199,48,gold,true)
  var text_lines=["神识比拼   光环进入金色范围按 F，挡下三重神识后入阵。","斗法   鼠标转向，F 锁定，WASD 飞行，空格升，Shift 降，E 雷遁。","C 收展翅膀和环绕法宝，收起后减速。O 切换韩立与李化元。","近身剑三击解锁 Q 祭牌、R 合围。右键唤金蛟破障，剑意满按 T。"]
  text_lines.append("第三剑被架住时，横移、E 闪避或 Q 格挡，左键回刺。被牵住时按 E 或 Q。")
  for i in text_lines.size():mid(text_lines[i],274+44*i,18,paper)
  mid("Esc  继续       Backspace  回标题       M  静音",556,19,jade)
