extends Node2D
const TITLES = ["Ancient Ruins","Forgotten Hall","Throne Room","The Fallen King","Portal Rowan"]
var cam = Camera2D.new()
var stage
var tab = -1
var ui = CanvasLayer.new()
var hint = Label.new()
var audio = AudioStreamPlayer.new()
var score = AudioStreamPlayer.new()
var king
var portal
var tracking := false
var zoomed := false

func _ready():
	add_child(cam)
	cam.make_current()
	add_child(ui)
	ui.add_child(hint)
	hint.position = Vector2(0,356)
	hint.size.x = 640
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",11)
	hint.add_theme_constant_override("outline_size",5)
	hint.modulate = Color("ffe0a3")
	add_child(audio)
	add_child(score)
	score.stream = preload("res://review71/crypt.ogg")
	score.volume_db = -6
	score.play()
	select(0)

func select(n):
	if stage: stage.free()
	tab = n
	tracking = false
	stage = preload("res://review71/stage.gd").new()
	add_child(stage)
	stage.build(mini(2,n))
	king = stage.king
	portal = stage.portal
	if king:
		king.cycle = n==3
		king.started.connect(pose)
		king.visible = n!=4
		if n==4: stage.hero.position = Vector2(201,86)
		if n>=3: stage.hero.process_mode = Node.PROCESS_MODE_DISABLED
		if n==3: stage.hero.hide()
	score.stream_paused = n==0
	focus()

func focus():
	cam.zoom = Vector2.ONE*(2 if zoomed else 1)
	cam.position = [Vector2(0,-42),Vector2(0,-32),Vector2(0,-57),Vector2(0,-40),Vector2(209,-27)][tab] if zoomed else [Vector2(0,-8),Vector2.ZERO,Vector2.ZERO,Vector2(0,8),Vector2(88,0)][tab]
	cam.reset_smoothing()

func pose(index):
	if index==1 and stage.effects:
		audio.stream = preload("res://review71/awaken.ogg")
		audio.play()

func _input(e):
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode>=KEY_1 and e.keycode<=KEY_5:
		select(e.keycode-KEY_1)
		return
	match e.keycode:
		KEY_H: ui.visible = not ui.visible
		KEY_Z:
			zoomed = not zoomed
			focus()
		KEY_V:
			stage.effects = not stage.effects
			if king: king.effects = stage.effects
			if portal: portal.effects = stage.effects
		KEY_SPACE:
			if king: king.running = not king.running
			if portal: portal.running = not portal.running
		KEY_S:
			if tab in [3,4]:
				king.rate = .25 if king.rate==1 else 1.
				portal.speed = king.rate
		KEY_E:
			if tab==4: portal.activate(not portal.active)
		KEY_LEFT,KEY_RIGHT:
			if tab==3:
				king.cycle = false
				king.select(king.clip+(1 if e.keycode==KEY_RIGHT else -1))
		KEY_PERIOD:
			if tab==3:
				king.running = false
				king.cursor = fposmod(floor(king.cursor)+1,king.CLIPS.values()[king.clip].size())
				king.sample()
		KEY_A:
			if tab==3: king.cycle = not king.cycle

func _process(dt):
	if tab<3:
		# Keep the initial composition until the player starts exploring.
		tracking = tracking or stage.hero.moving
		if tracking:
			var bounds = Vector2(320,192)/cam.zoom
			var limit = Vector2(483,311)-bounds
			var target = (stage.hero.position-Vector2(0,26)).clamp(-limit,limit)
			cam.position = cam.position.lerp(target,1-exp(-dt*9)).clamp(-limit,limit)
	if king:
		if tab==3:
			king.advance(dt)
			# Separate the throne study from the combat stance, with a camera cut.
			var arena = king.clip>=3
			king.position.y = 148 if arena else 0
			cam.position.y = (89 if zoomed else 100) if arena else (-40 if zoomed else 8)
		portal.advance(dt)
	var extra = "WASD   Gerak"
	if tab==3: extra = "← →  "+king.CLIPS.keys()[king.clip]+"   ·   S  "+str(king.rate)+"×   ·   V  FX"
	if tab==4: extra = "E   Nyalakan / padamkan"
	hint.text = "%d   %s     ·     1–5   Lokasi     ·     Z   Zoom     ·     %s     ·     H   UI"%[tab+1,TITLES[tab],extra]
