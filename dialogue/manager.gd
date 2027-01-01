extends CanvasLayer
const Catalog = preload("res://dialogue/catalog.gd")
const Events = preload("res://dialogue/events.gd")
const Portrait = preload("res://portraits/portrait.gd")
var sound = preload("res://dialogue/sound.gd").new()
var world
const PANEL = preload("res://dialogue/review/layout.gd")
var ui
var portrait = Portrait.new()
var frame := Node2D.new()
var places := {}
var speaker := ""
var person:Dictionary
var record:Dictionary
var lines := []
var line := []
var history := []
var choices := false
var waiting := false
var cursor := 0
var speed := 1
var auto := false
var skip := false
var seen := false
var animated := true
var debug := false
var log_open := false
var hidden := false
var special := false
var gain := 0
var elapsed := 0.0
var letters := 0.0
var old_mode
var old_stretch
var old_zoom
var player_turn := false
var closing := false
var active := false

func setup(w):
	world = w
	ui = PANEL.new()
	layer = 30
	for id in Catalog.PEOPLE:
		var place = preload("res://dialogue/workplace.gd").new()
		world.add_child(place)
		place.install(world,id,Catalog.PEOPLE[id])
		places[id] = place
	process_mode = PROCESS_MODE_ALWAYS
	scale = Vector2.ONE*0.5
	add_child(sound)
	add_child(frame)
	frame.add_child(portrait)
	portrait.set_process(false)
	add_child(ui)
	ui.bind(self)
	hide()
	set_process(false)
	set_process_input(false)

func begin(id:String, event_background:=false):
	if active or get_tree().paused or world.chart.visible or world.interior: return
	if world.hero.stats.hp<=0 or world.hero.state!=world.hero.State.MOVE: return
	ui.settings = false
	speaker = id
	person = Catalog.PEOPLE[id]
	record = world.bonds.records[id]
	lines = Events.opening(world,person,record)
	gain = 0
	ui.toast = 0
	ui.hovered = ""
	sound.cue("open")
	special = event_background
	choices = false
	log_open = false
	hidden = false
	closing = false
	skip = false
	auto = false
	if world.get("life")!=null: world.life.interrupt()
	active = true
	old_mode = get_window().content_scale_mode
	old_stretch = get_window().content_scale_stretch
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	old_zoom = world.fx.camera.zoom
	world.fx.camera.zoom = old_zoom*1.15
	world.fx.camera.force_update_scroll()
	world.get_node("UI").hide()
	world.get_node("Focus").hide()
	world.hero.guard = false
	world.hero.queued = ""
	world.hero.velocity = Vector2.ZERO
	get_tree().paused = true
	var anchor:Vector2 = Portrait.BRIDGE[person.art]
	frame.position = Vector2(430-anchor.x*0.79,13)
	frame.scale = Vector2.ONE*0.79
	portrait.animated = animated
	portrait.set_process(true)
	portrait.age = 0
	portrait.actor = -1
	show()
	set_process_input(true)
	set_process(true)
	next_line()

func next_line():
	line = lines.pop_front()
	seen = record.read.has(line[0])
	waiting = false
	elapsed = 0
	letters = 0
	if not seen: skip = false
	portrait.present(person.art,line[1])
	if gain>0 and line[0].begins_with("reply"):
		ui.toast = ui.DURATION
		sound.cue("bond")
	player_turn = line[0].begins_with("answer")
	frame.modulate = Color("918aaa") if player_turn else Color.WHITE
	history.append(("Kamu" if player_turn else person.name)+"   ·   "+line[2])
	if history.size()>60: history.pop_front()
	ui.refresh()

func reveal():
	letters = line[2].length()
	if not waiting:
		waiting = true
		elapsed = 0
		record.read[line[0]] = true
		record.events[line[0]] = true
	ui.refresh()

func advance():
	if not active or closing or choices: return
	if not skip: sound.cue("advance")
	if not waiting:
		reveal()
	elif not lines.is_empty():
		next_line()
	elif line[0].begins_with("reply"):
		close()
	else:
		choices = true
		cursor = 0
		skip = false
		ui.refresh()

func choose(index:int):
	if not choices or closing: return
	choices = false
	sound.cue("choose")
	var option = person.options[index]
	lines.append(["answer"+str(index),portrait.emotion,option[0]])
	gain = world.bonds.meet(speaker,index,world.get("visits")!=null)
	var reply = option[3]
	if person.has("heal") and index==0 and gain>0:
		var stats = world.hero.stats
		var before = stats.hp
		stats.adjust(person.heal)
		if stats.hp>before: reply += "  (+%d HP)"%(stats.hp-before)
	if world.get("visits"):
		var before_talk=record.affection
		reply+=world.visits.converse(speaker,record)
		gain+=record.affection-before_talk
	lines.append(["reply"+str(index),option[2],reply])
	next_line()

func close():
	if closing: return
	closing = true
	if animated:
		var fade = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		fade.tween_property(frame,"modulate:a",0.0,0.14)
		fade.tween_callback(finish)
	else:
		finish()

func finish():
	hide()
	active = false
	portrait.set_process(false)
	portrait.texture = null
	portrait.ink.set_shader_parameter("faces",null)
	portrait.ink.set_shader_parameter("extra",null)
	set_process_input(false)
	set_process(false)
	get_window().content_scale_mode = old_mode
	get_window().content_scale_stretch = old_stretch
	world.fx.camera.zoom = old_zoom
	world.fx.camera.force_update_scroll()
	world.get_node("UI").show()
	world.get_node("Focus").show()
	get_tree().paused = false

func _process(dt):
	if closing: return
	frame.modulate.a = smoothstep(0,0.20,portrait.age) if animated else 1.0
	if log_open or hidden or choices: return
	elapsed += dt
	if not waiting:
		letters += dt*[22,43,80][speed]
		if letters>=line[2].length() or (skip and seen): reveal()
		else: ui.refresh()
	elif (skip and seen and elapsed>0.16) or (auto and elapsed>1.3+line[2].length()*0.018):
		advance()

func command(cmd:String):
	if closing: return
	if ui.settings and cmd not in ["speed","motion","none","settings","close"]: return
	if hidden:
		hidden = false
	elif log_open:
		if cmd in ["up","down"]:
			ui.scroll = clampi(ui.scroll+(1 if cmd=="up" else -1),0,maxi(0,history.size()-9))
		else: log_open = false
	elif cmd.begins_with("option"):
		choose(cmd.right(1).to_int())
	else:
		match cmd:
			"up","down":
				if not choices: return
				ui.hovered = ""
				sound.cue("hover")
				cursor = posmod(cursor+(1 if cmd=="down" else -1),person.options.size())
			"next":
				if choices: choose(cursor)
				else: advance()
			"log":
				log_open = true
				ui.scroll = 0
			"hide": hidden = true
			"auto":
				auto = not auto
				skip = false
			"skip":
				skip = seen and not choices and not skip
				auto = false
			"speed": speed = (speed+1)%3
			"motion":
				animated = not animated
				portrait.animated = animated
			"debug": debug = not debug
			"settings":
				ui.settings = not ui.settings
			"close":
				if ui.settings: ui.settings = false
				else: close()
	ui.refresh()

func _input(e):
	get_viewport().set_input_as_handled()
	if e is InputEventMouseMotion:
		ui.hover(e.position*2)
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT: command(ui.hit(e.position*2))
		elif e.button_index==MOUSE_BUTTON_RIGHT: command("hide")
		elif log_open: command("up" if e.button_index==MOUSE_BUTTON_WHEEL_UP else "down")
	elif e is InputEventKey and e.pressed and not e.echo:
		var keys = {KEY_E:"next",KEY_ENTER:"next",KEY_SPACE:"next",KEY_ESCAPE:"close",
			KEY_G:"settings",KEY_H:"hide",KEY_L:"log",KEY_A:"auto",KEY_S:"skip",KEY_T:"speed",
			KEY_B:"motion",KEY_UP:"up",KEY_DOWN:"down",KEY_F8:"debug"}
		if keys.has(e.keycode): command(keys[e.keycode])
		elif choices and e.keycode>=KEY_1 and e.keycode<=KEY_3:
			command("option"+str(e.keycode-KEY_1))

func _exit_tree():
	if active and is_inside_tree(): finish()
