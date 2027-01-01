extends "res://social/panel.gd"

func _ready():
	session=preload("session.gd").new()
	build_demo()
	build()
	reset_view()

func build_demo():
	get_window().content_scale_size=Vector2i(1280,768)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_stretch=Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	var backdrop_image=Sprite2D.new()
	backdrop_image.texture=preload("res://portraits/art/rowan.png")
	backdrop_image.position=Vector2(640,384)
	backdrop_image.scale=Vector2.ONE*0.83
	backdrop_image.modulate=Color("918696")
	add_child(backdrop_image)

func control(k):
	match k:
		KEY_1,KEY_2,KEY_3: session.actor=k-KEY_1
		KEY_T: session.period=(session.period+1)%Session.HOURS.size()
		KEY_C: session.sky=(session.sky+1)%3
		KEY_N: session.day+=1
		KEY_K: session.won=true
		KEY_R: session=preload("session.gd").new()
		KEY_ESCAPE: pass
		_: return
	reset_view()

func heading():
	var minute=Session.HOURS[session.period]
	var sky=["Cerah","Hujan","Badai"][session.sky]
	ink("ROWAN    /    9.6",32,42,20,GOLD,SERIF)
	for i in 3:
		var x=269+i*148
		buttons[KEY_1+i]=Rect2(x-12,0,140,66)
		var active=session.actor==i
		ink("%d   %s"%[i+1,Session.People[Session.IDS[i]].name],x,41,19,accent if active else DIM)
		if active: fill(x-8,63,118,3,accent)
	ink("Hari %d     •     %02d.%02d     •     %s"%[session.day,minute/60,minute%60,sky],900,41,20,GOLD)

func footer():
	ink("T   Waktu      C   Cuaca      N   Hari baru      K   Raja tumbang      R   Reset",542,744,17,DIM)
