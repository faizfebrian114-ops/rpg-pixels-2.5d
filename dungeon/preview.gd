extends Node2D
var king = preload("res://dungeon/king.gd").new()
var clip := 0
var time := 0.0
var speed := 1.0
var playing := true
var zoom := 2
var auto := true
var head = Label.new()
var status = Label.new()

func label(node,y,px):
	add_child(node)
	node.position = Vector2(0,y)
	node.size.x = 640
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",px)
	node.modulate = Color("f0d5a1")

func _ready():
	add_child(king)
	label(head,8,16)
	label(status,325,12)
	var keys = Label.new()
	label(keys,353,11)
	keys.text = "← →   Pose     Spasi   Jeda     S   ¼×     Z   Zoom     V   Efek     A   Otomatis     .   Frame"

func _draw():
	draw_rect(Rect2(0,0,640,384),Color("111218"))
	for y in 5:
		for x in 10:
			draw_texture(preload("res://dungeon/art/stone.png"),Vector2(x*64,y*64+34),Color("596079"))
	for i in 7:
		draw_texture(preload("res://dungeon/art/wall.png"),Vector2(i*96,34),Color("90879a"))
	for x in [34,543]:
		draw_texture_rect(preload("res://dungeon/art/banner.png"),Rect2(x,38,63,95),false)
		draw_texture_rect(preload("res://dungeon/art/fire.png"),Rect2(x,169,68,126),false)
	draw_rect(Rect2(0,319,640,65),Color("111218"))
	for y in [33,319]: draw_line(Vector2(0,y),Vector2(640,y),Color("c69a53"))

func select(n):
	clip = posmod(n,king.CLIPS.size())
	time = 0

func _input(e):
	if not e is InputEventKey or not e.pressed or e.echo: return
	match e.keycode:
		KEY_LEFT,KEY_RIGHT:
			select(clip+(1 if e.keycode==KEY_RIGHT else -1))
			auto = false
		KEY_SPACE: playing = not playing
		KEY_S: speed = 0.25 if speed==1 else 1.0
		KEY_Z: zoom = 1 if zoom==2 else 2
		KEY_V: king.effects = not king.effects
		KEY_A: auto = not auto
		KEY_PERIOD:
			playing = false
			time = floor(time)+1

func _process(dt):
	if playing: time += dt*speed*(6 if clip==0 else 9 if clip==1 else 10)
	if time>=king.CLIPS.values()[clip].size():
		if auto: select(clip+1)
		else: time = 0
	king.scale = Vector2.ONE*zoom
	king.position = Vector2(299,307 if zoom==2 else 243)
	king.sample(clip,int(time))
	head.text = "THE FALLEN KING     /     "+king.CLIPS.keys()[clip]
	status.text = "%02d / 10     ·     Frame %02d     ·     %d×     ·     %.2f×     ·     FX %s     ·     %s"%[clip+1,king.step+1,zoom,speed,"ON" if king.effects else "OFF","AUTO" if auto else "LOOP"]
