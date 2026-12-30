extends Node
var session
var index := 0
var switching := false

func _enter_tree():
	session = get_parent().dialogue
	session.panel_script = preload("res://dialogue/review/layout.gd")

func _ready():
	set_process_input(false)
	get_parent().ready.connect(start,CONNECT_ONE_SHOT)

func start():
	get_parent().saves.path = "user://dialogue_review.sav"
	# Register after the dialogue to intercept review shortcuts while paused.
	get_parent().move_child.call_deferred(self,-1)
	await get_tree().process_frame
	set_process_input(true)
	await visit(0)

func visit(which:int):
	if switching: return
	switching = true
	var w = get_parent()
	session.ui.settings = false
	if session.active: session.finish()
	index = which
	var id = session.places.keys()[index]
	var place = session.places[id]
	w.bonds.restore({})
	w.hero.position = place.actor.global_position+Vector2.DOWN*27
	w.fx.camera.reset_smoothing()
	for i in 14: await get_tree().process_frame
	session.begin(id)
	switching = false

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	if session.active and not session.hidden and not session.log_open and (event.keycode==KEY_G or (session.ui.settings and event.keycode==KEY_ESCAPE)):
		session.ui.settings = not session.ui.settings
		session.ui.refresh()
		get_viewport().set_input_as_handled()
		return
	if session.ui.settings and event.keycode not in [KEY_T,KEY_B]:
		get_viewport().set_input_as_handled()
		return
	if event.keycode in [KEY_F1,KEY_F2,KEY_F3]:
		session.ui.variant = event.keycode-KEY_F1
		if session.active: session.ui.refresh()
	elif event.keycode==KEY_F4 and (not session.closing or not session.active):
		visit((index+1)%3)
	else: return
	get_viewport().set_input_as_handled()
