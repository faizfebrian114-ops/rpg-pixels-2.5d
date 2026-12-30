extends Control
var zone
var retry = Button.new()

func _ready():
	mouse_filter = MOUSE_FILTER_IGNORE
	retry.text = "Retry   ·   R"
	retry.position = Vector2(249,208)
	retry.size = Vector2(142,34)
	retry.hide()
	add_child(retry)
	retry.pressed.connect(zone.retry)

func text(value,y,size,color=Color("ffe4a4")):
	var at = Vector2(0,y)
	draw_string_outline(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_CENTER,640,size,4,Color.BLACK)
	draw_string(ThemeDB.fallback_font,at,value,HORIZONTAL_ALIGNMENT_CENTER,640,size,color)

func _process(_dt):
	retry.visible = zone.hero.retry_wait
	queue_redraw()

func _draw():
	var boss = zone.boss
	if zone.hero.retry_wait:
		draw_rect(Rect2(0,0,640,384),Color("0b0609b5"))
		text("GUGUR",159,26)
		text("Kembali ke Sanctuary dengan semua barangmu",187,12)
	elif zone.victory>0:
		text("DUNGEON COMPLETED",94,23)
		text("Crypt of the Fallen King",116,14)
	elif zone.seal:
		if boss.state=="intro":
			text("The Fallen King",270,21)
			text("Enter   Lewati",290,11)
		else:
			text("The Fallen King   ·   "+boss.NAMES[boss.phase],58,13)
			draw_rect(Rect2(159,65,322,11),Color("25141b"))
			draw_rect(Rect2(161,67,318*boss.hp/1200.,7),Color("bd3932"))
			draw_rect(Rect2(159,65,322,11),Color("d6a85d"),false,1)
			for f in [.3,.65]: draw_line(Vector2(161+318*f,65),Vector2(161+318*f,76),Color("ffd470"))
