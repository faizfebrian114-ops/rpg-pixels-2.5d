extends Node2D

const GOLD = Color("ebc37e")
const PAPER = Color("fff1cb")
const INK = Color("171719f2")
const TIMES = [1,2,4,8,12]
var world
var clock
var opened := false
var sleeping := false
var index := 0

func setup(w):
	world=w
	clock=w.clock
	process_mode = PROCESS_MODE_ALWAYS
	world.weather.changed.connect(func(_id): queue_redraw())
	clock.minute_changed.connect(func(_day,_minute): queue_redraw())
	queue_redraw()

func request(sleep_mode:bool):
	var hero = world.hero
	if opened or get_tree().paused or world.chart.visible or world.interior: return
	if hero.state!=hero.State.MOVE or hero.stats.hp<=0: return
	if not world.safe(hero.position):
		world.notice="Tunggu di tempat aman di Rowan."
		world.left=2
		return
	if sleep_mode and not world.get_node("Depth/Rowan").buildings.player.inside: return
	hero.guard=false
	hero.queued=""
	hero.velocity=Vector2.ZERO
	opened=true
	sleeping=sleep_mode
	index=0
	get_tree().paused=true
	queue_redraw()

func amount() -> float:
	return clock.until_morning() if sleeping else TIMES[index]*60.0

func finish(confirmed:bool):
	if confirmed:
		if sleeping: world.housing.use("rest")
		else: clock.jump(amount())
	opened=false
	get_tree().paused=false
	queue_redraw()

func _input(event):
	if not opened:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_T and not get_tree().paused:
			request(false)
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	if not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: finish(false)
		KEY_ENTER,KEY_KP_ENTER: finish(true)
		KEY_LEFT,KEY_RIGHT:
			if not sleeping:
				index=posmod(index+(1 if event.keycode==KEY_RIGHT else -1),TIMES.size())
				queue_redraw()

func text(s:String,p:Vector2,px:int,color:Color=PAPER):
	var font=ThemeDB.fallback_font
	p.x-=roundf(font.get_string_size(s,0,-1,px).x/2)
	draw_string(font,p,s,0,-1,px,color)

func panel(box:Rect2):
	draw_rect(box,INK)
	draw_rect(box,GOLD,false,1)
	for x in [box.position.x,box.end.x]:
		draw_rect(Rect2(x-1,box.position.y-1,3,3),GOLD)

func _draw():
	if not clock: return
	panel(Rect2(217,7,206,34))
	var p := Vector2(235,24)
	if clock.phase==3:
		draw_circle(p,8,Color("ccdfff"))
		draw_circle(p+Vector2(3,-3),7,Color("171719"))
	else:
		draw_circle(p,5,GOLD)
		for i in 8:
			var dir = Vector2.RIGHT.rotated(i*PI/4)
			draw_line(p+dir*7,p+dir*9,GOLD)
	text(clock.time_text(clock.elapsed_minutes),Vector2(272,29),15)
	draw_line(Vector2(297,13),Vector2(297,35),Color("826342"))
	text("%s · Hari %d"%[clock.weekday(clock.elapsed_minutes),clock.day],Vector2(360,21),11)
	text(clock.calendar.phases[clock.phase]+" · "+world.weather.RULES.data[world.weather.current].label+" · [T]",Vector2(360,34),10,GOLD)
	if not opened: return
	draw_rect(Rect2(0,0,640,384),Color("070a1199"))
	panel(Rect2(164,109,312,166))
	text("Tidur sampai pagi" if sleeping else "Tunggu di Rowan",Vector2(320,140),18,GOLD)
	text("Regen stamina +15% · 8 jam" if sleeping else "‹       %d jam       ›"%TIMES[index],Vector2(320,177),16)
	var end:float=clock.elapsed_minutes+amount()
	text("%s   •   Hari %d   •   %s"%[clock.weekday(end),floori(end/1440)+1,clock.time_text(end)],Vector2(320,203),13)
	draw_line(Vector2(190,220),Vector2(450,220),Color("826342"))
	text("Enter   Tidur      Esc   Batal" if sleeping else "← →   Pilih      Enter   Tunggu      Esc   Batal",Vector2(320,250),11,GOLD)
