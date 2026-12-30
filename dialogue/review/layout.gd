extends "res://dialogue/panel.gd"

# Logical canvas 1280 x 768. All three variants share dialogue state and art.
const TOOLS = ["log","auto","skip","settings","hide","close"]
const HINTS = ["Riwayat   L","Otomatis   A","Lewati teks terbaca   S","Pengaturan   G","Sembunyikan   H","Tutup   Esc"]
const DARK = Color("0d111df5")
const SHINE = Color("ffe3a4")
var variant := 0
var settings := false:
	set(value):
		settings = value
		if manager.active: manager.set_process(not value)
var body := Rect2()
var options := Rect2()
var hover_time := 0.0
const DURATION = 2.25
var toast := 0.0
var hovered := ""
var accent: Color
var shade := GradientTexture2D.new()

func bind(session):
	super.bind(session)
	process_mode = PROCESS_MODE_ALWAYS
	text.add_theme_constant_override("line_spacing",3)
	text.add_theme_font_size_override("font_size",23)
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("07091833"),Color("060817f5")])
	shade.width = 512
	shade.height = 8

func backdrop():
	background.draw_rect(Rect2(0,0,1280,768),Color("0b0c1a55"))
	shade.fill_from = Vector2(1,0) if variant==2 else Vector2.ZERO
	shade.fill_to = Vector2(0,1) if variant==1 else Vector2.ZERO if variant==2 else Vector2.RIGHT
	background.draw_texture_rect(shade,Rect2(0,0,1280,768),false)

func refresh():
	var m = manager
	accent = [Color("93d6e4"),Color("fa947c"),Color("cfadff")][m.person.art]
	if m.hidden or m.log_open: settings = false
	var long_line = m.line[2].length()>61
	var scale_factor := 0.57
	var center := 325
	match variant:
		0:
			body = Rect2(624,127,591,504 if m.choices else 307)
			options = Rect2(661,358,517,62)
		1:
			center = 478 if m.choices else 620
			scale_factor = 0.60
			body = Rect2(0,585,1280,183)
			options = Rect2(804,297,437,65)
		2:
			center = 954 if long_line else 901
			scale_factor = 0.56 if long_line else 0.61
			body = Rect2(49,143 if m.choices else 356,563 if long_line else 500,227 if long_line else 200)
			options = Rect2(65,body.end.y+23,body.size.x-32,61)
	if m.hidden:
		center = 640
		scale_factor = 0.49
	m.frame.scale = Vector2.ONE*scale_factor
	m.frame.position = Vector2(center-512*scale_factor,8)
	super.refresh()
	text.visible = not m.log_open and not settings
	text.position = body.position+Vector2(38,105)
	text.size = Vector2(body.size.x-76,body.size.y-115)
	if variant==1:
		text.position = Vector2(98,658)
		text.size = Vector2(1075,90)

func _process(dt):
	if not manager.active: return
	if toast>0 and not (manager.log_open or settings or manager.hidden):
		toast = maxf(0,toast-dt)
		queue_redraw()
	if hover_time<0.48:
		hover_time += dt
		queue_redraw()

func hover(p:Vector2):
	pointer = p
	var cmd = command_at(p)
	if cmd!=hovered:
		if cmd!="": manager.sound.cue("hover")
		hovered = cmd
		hover_time = 0
		queue_redraw()

func command_at(p:Vector2) -> String:
	for key in buttons:
		if buttons[key].has_point(p): return key
	return ""

func hit(p:Vector2) -> String:
	var key = command_at(p)
	if key=="settings" or (settings and key==""):
		settings = not settings
		refresh()
		return "none"
	if key=="skip" and (manager.choices or not manager.seen): return "none"
	if key!="": return key
	return "none" if manager.choices else "next"

func gem(p:Vector2,r:float,c:Color):
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r,0),p+Vector2(0,r),p-Vector2(r,0)]),c)

func line(a:Vector2,b:Vector2,c:=EDGE,weight:=1.0):
	draw_line(a,b,c,weight,true)

func frame_box(rect:Rect2,fill:Color,edge:Color,cut:=12):
	var points = PackedVector2Array()
	var a = rect.position
	var b = rect.end
	for v in [Vector2(a.x+cut,a.y),Vector2(b.x-cut,a.y),Vector2(b.x,a.y+cut),Vector2(b.x,b.y-cut),Vector2(b.x-cut,b.y),Vector2(a.x+cut,b.y),Vector2(a.x,b.y-cut),Vector2(a.x,a.y+cut)]:
		points.append(v)
	draw_colored_polygon(points,fill)
	points.append(points[0])
	draw_polyline(points,edge,1.4,true)

func trim(p:Vector2,dir:float):
	for side in [-1,1]:
		var start = p+Vector2(side*11,0)
		line(start,p+Vector2(side*97,0),GOLD)
		line(start,p+Vector2(side*29,dir*5),GOLD)
		line(p+Vector2(side*29,dir*5),p+Vector2(side*55,0),GOLD)
		gem(p+Vector2(side*98,0),2,GOLD)
	gem(p,9,GOLD)
	gem(p,6,DARK)
	gem(p,4,accent)

func tool_icon(key:String,p:Vector2,c:Color):
	draw_set_transform(p)
	match key:
		"log":
			draw_arc(Vector2.ZERO,10,-PI*0.8,PI*1.02,32,c,2,true)
			line(Vector2(-10,-9),Vector2(-10,-3),c,2)
			line(Vector2(-10,-3),Vector2(-4,-3),c,2)
			line(Vector2(0,-6),Vector2.ZERO,c,2)
			line(Vector2.ZERO,Vector2(5,3),c,2)
		"auto","skip":
			for x in ([-10,0] if key=="skip" else [-5]):
				draw_colored_polygon(PackedVector2Array([Vector2(x,-8),Vector2(x+11,0),Vector2(x,8)]),c)
			if key=="auto": draw_arc(Vector2.ZERO,13,0,TAU,40,c,1.4,true)
		"settings":
			for i in 3:
				var y = i*7-7
				line(Vector2(-10,y),Vector2(10,y),c,1.6)
				draw_circle(Vector2(4 if i==1 else -4,y),2.8,c)
		"hide":
			for j in [-1,1]:
				draw_arc(Vector2(0,j*8),15,-j*PI/2-1,-j*PI/2+1,20,c,1.8,true)
			draw_circle(Vector2.ZERO,4,c)
		"close":
			for i in [-1,1]: line(Vector2(-8,-8*i),Vector2(8,8*i),c,2)
	draw_set_transform(Vector2.ZERO)

func controls():
	var x = 940 if variant!=2 else 40
	for dx in [0,156]: frame_box(Rect2(x+dx,28,147,48),DARK,EDGE,9)
	for i in TOOLS.size():
		var k = TOOLS[i]
		var box = Rect2(x+2+48*i+(12 if i>=3 else 0),30,47,44)
		buttons[k] = box
		var disabled = k=="skip" and (not manager.seen or manager.choices)
		var active = (k=="auto" and manager.auto) or (k=="skip" and manager.skip)
		var col = Color("766f68") if disabled else GOLD
		if k==hovered or active:
			draw_circle(box.get_center(),19,Color("754932").lerp(Color("996338"),minf(hover_time*6,1)))
			col = SHINE
		tool_icon(k,box.get_center(),col)
		if k==hovered and hover_time>=0.4:
			var tx = clampi(box.get_center().x-112,15,1040)
			frame_box(Rect2(tx,84,224,38),DARK,EDGE,5)
			draw_string(ThemeDB.fallback_font,Vector2(tx,109),HINTS[i],HORIZONTAL_ALIGNMENT_CENTER,224,16,PAPER)


func answers():
	for i in 3:
		var box = options
		box.position.y += i*(box.size.y+12)
		var key = "option"+str(i)
		buttons[key] = box
		var active = key==hovered if hovered.begins_with("option") else i==manager.cursor
		var color = Color("393144") if active else Color("111421f7")
		if key==hovered: color = color.lerp(Color("56404a"),minf(hover_time*7,1))
		frame_box(box,color,SHINE if active else EDGE,9)
		var p = box.position+Vector2(30,box.size.y/2)
		gem(p,17,GOLD if active else EDGE)
		gem(p,15,DARK)
		label(str(i+1),p.x-5,p.y+6,16,GOLD)
		var title = manager.person.options[i][0]
		var px = 20
		while ThemeDB.fallback_font.get_string_size(title,0,-1,px).x>box.size.x-76: px-=1
		label(title,p.x+27,p.y+7,px,SHINE if active else PAPER)
		if active: gem(Vector2(box.end.x-14,p.y),4,accent)

func _draw():
	buttons.clear()
	var m = manager
	if m.log_open:
		super._draw()
		return
	if settings:
		frame_box(Rect2(388,222,504,320),DARK,GOLD)
		label("Pengaturan dialog",430,287,30,GOLD,SERIF)
		button("speed","Kecepatan teks   ·   "+["Pelan","Sedang","Cepat"][m.speed],Rect2(430,321,420,50))
		button("motion","Animasi   ·   "+("Aktif" if m.animated else "Nonaktif"),Rect2(430,385,420,50))
		button("settings","Kembali",Rect2(430,455,420,48))
		return
	var who = "Kamu" if m.player_turn else m.person.name
	var role = "Petualang" if m.player_turn else m.person.role
	if variant==1:
		draw_rect(body,DARK)
		line(body.position,Vector2(1280,585),GOLD,2)
		trim(Vector2(640,585),1)
		label(who,96,635,36,SHINE,SERIF)
		label(role.to_upper(),120+SERIF.get_string_size(who,0,-1,36).x,631,15,accent)
	else:
		frame_box(body,DARK,GOLD,18)
		frame_box(body.grow(-6),Color.TRANSPARENT,Color("66503c"),15)
		trim(Vector2(body.get_center().x,body.position.y),1)
		var p = body.position+Vector2(37,60)
		label(who,p.x,p.y,39,SHINE,SERIF)
		label(role.to_upper(),p.x+SERIF.get_string_size(who,0,-1,39).x+21,p.y-4,15,accent)
		line(p+Vector2(2,19),Vector2(body.end.x-39,p.y+19))
		gem(p+Vector2(2,19),4,GOLD)
		if variant==0: trim(Vector2(body.get_center().x,body.end.y),-1)
	if m.choices: answers()
	elif m.waiting:
		var p = body.end-Vector2(42,36)
		gem(p,8,GOLD)
		gem(p,4,DARK)
	controls()
	if m.debug:
		label("Afeksi %d   ·   %s"%[m.record.affection,m.line[0]],480,48,18)

	if toast>0: draw_bond()

func draw_bond():
	var age := DURATION-toast
	var alpha := smoothstep(0,0.19,age)*smoothstep(0,0.35,toast) if manager.animated else 1.0
	var rise := 9*(1-smoothstep(0,0.32,age)) if manager.animated else 0.0
	draw_set_transform(Vector2(760,468+rise))
	frame_box(Rect2(0,0,320,54),Color(DARK,alpha*0.94),Color(GOLD,alpha))
	label("Makin dekat dengan "+manager.person.name,57,34,18,Color(PAPER,alpha))
	var size := 1+0.18*sin(PI*minf(age/0.5,1)) if manager.animated else 1.0
	draw_set_transform(Vector2(790,495+rise),0,Vector2.ONE*size)
	var rose := Color(Color("ff869a"),alpha)
	for x in [-5,5]: draw_circle(Vector2(x,-4),6,rose,true,-1,true)
	draw_colored_polygon(PackedVector2Array([Vector2(-10,-1),Vector2(0,-5),Vector2(10,-1),Vector2(0,10)]),rose)
	draw_set_transform(Vector2.ZERO)
