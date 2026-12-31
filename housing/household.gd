extends "panel.gd"

var world
var hover := ""

func setup(w):
	world=w
	model=w.housing
	process_mode=PROCESS_MODE_ALWAYS
	art.rest=preload("art/rest.png")
	model.clock.minute_changed.connect(func(_d,_m): queue_redraw())
	model.bag.changed.connect(queue_redraw)

func request(key):
	if get_tree().paused or world.hero.stats.hp<=0 or not world.get_node("Depth/Rowan").buildings.player.inside: return
	if world.hero.state!=world.hero.State.MOVE: return
	world.hero.queued=""
	world.hero.guard=false
	world.hero.velocity=Vector2.ZERO
	world.get_node("Focus").hide()
	_open(key)
	get_tree().paused=true
	queue_redraw()

func _input(e):
	if not menu:
		if e is InputEventMouseMotion:
			var next=""
			for i in model.until.size():
				if Rect2(53+i*32,44,32,26).has_point(e.position): next=model.until.keys()[i]
			if next!=hover:
				hover=next
				queue_redraw()
		return
	get_viewport().set_input_as_handled()
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode==KEY_ESCAPE:
		world.get_node("Focus").show()
		_open("")
		get_tree().paused=false
	else: handle(e.keycode)
	queue_redraw()

func _process(_dt):
	visible=not world.chart.visible and not world.dial.opened

func _draw():
	if not model: return
	if menu:
		draw_rect(Rect2(0,0,640,384),Color("080c12c0"))
		draw_set_transform(Vector2(96,8))
		_modal()
		return
	var x=69
	for id in model.until:
		panel(x-15,44,30,26)
		icon(id,x,57)
		x+=32
	if model.until.has(hover):
		var left=model.until[hover]-floori(model.clock.elapsed_minutes)
		panel(52,74,231,26)
		label(60,92,"%s  •  %d:%02d"%[model.EFFECTS[hover][2],left/60,left%60],12,GOLD)
