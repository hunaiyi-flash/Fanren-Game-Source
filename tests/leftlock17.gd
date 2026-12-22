extends SceneTree
const B=preload("res://scripts/battle.gd")
var a
var checks=0
var errors=0

func ok(v,t):
	checks+=1
	if !v:
		errors+=1
		push_error(t)

func mouse(k,pressed):
	var e=InputEventMouseButton.new()
	e.position=Vector2(640,360)
	e.button_index=k
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func motion(rel):
	var e=InputEventMouseMotion.new()
	e.position=Vector2(640,360)
	e.relative=rel
	Input.parse_input_event(e)
	Input.flush_buffered_events()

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

func frame(keys=0,axis=Vector3.ZERO,dt=1./60.):
	a.g.duel(dt,keys,axis)
	a.dispatch(dt)
	a.realm.refresh(a.g,dt)

func _initialize(): run.call_deferred()

func run():
	a=preload("res://passage.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	await process_frame
	a.start_route()
	var g=a.g
	ok(!g.li,"default han")
	# moving mouse => free look (auto aim released), view rotates
	g.focus(true)
	ok(g.auto_aim,"initially tracking")
	motion(Vector2(100,0))
	ok(!g.auto_aim,"mouse motion releases auto aim for free look")
	# quick click: attack only, no lock
	mouse(MOUSE_BUTTON_LEFT,true)
	var v=a.human()
	ok(!g.hard_aim,"quick press does not lock yet")
	frame(v[0],v[1])
	mouse(MOUSE_BUTTON_LEFT,false)
	a.human()
	ok(!g.hard_aim and !g.auto_aim,"short click leaves free look")
	# long press (>=220ms) => fixed view + auto lock
	mouse(MOUSE_BUTTON_LEFT,true)
	OS.delay_msec(260)
	v=a.human()
	ok(g.auto_aim and g.hard_aim,"long press locks target and fixes view")
	ok(v[0]&B.SWORD,"long press still attacks")
	frame(v[0],v[1])
	ok(g.locked,"locked after long press")
	motion(Vector2(300,40))
	v=a.human()
	ok(g.auto_aim and g.hard_aim,"fixed view ignores mouse while long pressed")
	# release => free look again
	mouse(MOUSE_BUTTON_LEFT,false)
	a.human()
	ok(!g.hard_aim and !g.auto_aim,"release restores free look")
	motion(Vector2(-50,0))
	ok(!g.auto_aim,"free after release")
	# F soft lock still works
	tap(KEY_F)
	ok(g.auto_aim and !g.hard_aim,"F is soft lock")
	# --- Li form ---
	tap(KEY_O)
	ok(g.li,"morphed to li")
	g.auto_aim=false
	g.angle+=PI
	frame()
	ok(!g.locked,"li unlocked when facing away")
	mouse(MOUSE_BUTTON_LEFT,true)
	OS.delay_msec(260)
	v=a.human()
	ok(g.auto_aim and g.hard_aim,"li long press locks")
	frame(v[0],v[1])
	ok(g.locked,"li locked after long press")
	mouse(MOUSE_BUTTON_LEFT,false)
	a.human()
	ok(!g.hard_aim and !g.auto_aim,"li release restores free look")
	print("LeftLock checks ",checks," failed ",errors)
	quit(1 if errors else 0)
