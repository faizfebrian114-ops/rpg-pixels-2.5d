extends Node2D
const SERIF=preload("res://portraits/DejaVuSerif.ttf")
const GOLD=Color("edc784")
const PAPER=Color("fff1d8")
const EDGE=Color("896843")
var background=Node2D.new()
var text=Label.new()
var buttons={}

const Session=preload("session.gd")
const Portrait=preload("res://portraits/portrait.gd")
const NAMES={"talk":"Mengobrol","gift":"Berikan hadiah","walk":"Jalan bersama","meal":"Makan bersama","date":"Ajak berkencan"}
const ITEMS={"bread":"Roti gandum","apple":"Apel","gauntlets":"Sarung tangan besi","orc_material":"Besi orc"}
const ACCENTS=[Color("acdff6"),Color("ffaf8e"),Color("d7bafa")]
const DIM=Color("c4bfd0")
var session=Session.new()
var portrait=Portrait.new()
var gift:=false
var selected:=0
var reply:=""
var feedback:=""
var choices=[]
var accent:Color
var icons={}
var board=Node2D.new()

func _ready():
	get_window().content_scale_size=Vector2i(1280,768)
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_stretch=Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	var backdrop_image=Sprite2D.new()
	backdrop_image.texture=preload("res://portraits/art/rowan.png")
	backdrop_image.position=Vector2(640,384)
	backdrop_image.scale=Vector2.ONE*0.83
	backdrop_image.modulate=Color("918696")
	add_child(backdrop_image)
	add_child(background)
	background.draw.connect(func():
		background.draw_rect(Rect2(0,0,1280,768),Color("12112455"))
		background.draw_rect(Rect2(0,0,1280,66),Color("10101dee")))
	var frame=Node2D.new()
	add_child(frame)
	frame.position=Vector2(12,72)
	frame.scale=Vector2.ONE*0.54
	frame.add_child(portrait)
	add_child(board)
	board.draw.connect(paint)
	board.add_child(text)
	text.position=Vector2(633,235)
	text.size=Vector2(536,102)
	text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size",21)
	text.add_theme_color_override("font_color",PAPER)
	text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for key in ITEMS: icons[key]=load(session.pack.catalog[key].icon)
	reset_view()

func reset_view():
	gift=false
	selected=0
	reply=session.greeting()
	feedback=""
	refresh_view(0)

func refresh_view(mood):
	choices=Session.GIFTS if gift else session.actions()
	selected=clampi(selected,0,choices.size()-1)
	accent=ACCENTS[session.actor]
	portrait.present(session.actor,mood)
	text.text=reply
	board.queue_redraw()

func act():
	var before=session.r.affection
	var trust=session.r.trust
	var key=choices[selected]
	if not gift and key=="gift" and session.r.personal.social.last.get("gift",0)!=session.day:
		gift=true
		selected=0
		reply="Pilih satu barang dari tasmu."
		feedback=""
		refresh_view(1)
		return
	reply=session.respond("gift",key) if gift else session.respond(key)
	var a=session.r.affection-before
	var t=session.r.trust-trust
	feedback="Kedekatan +%d     Kepercayaan +%d"%[a,t] if a+t else "Hubungan tidak berubah"
	gift=false
	selected=0
	refresh_view(2 if a+t else 0)

func _input(e):
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		if e is InputEventMouseButton and (not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT): return
		for key in buttons:
			if not buttons[key].has_point(e.position): continue
			if key is int:
				selected=key
				board.queue_redraw()
				if e is InputEventMouseButton: act()
			elif e is InputEventMouseButton: control(key)
			return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_UP,KEY_DOWN:
				selected=posmod(selected+(1 if e.keycode==KEY_DOWN else -1),choices.size())
				board.queue_redraw()
			KEY_ENTER,KEY_KP_ENTER: act()
			_: control(e.keycode)

func control(k):
	match k:
		KEY_1,KEY_2,KEY_3: session.actor=k-KEY_1
		KEY_T: session.period=(session.period+1)%Session.HOURS.size()
		KEY_C: session.sky=(session.sky+1)%3
		KEY_N: session.day+=1
		KEY_K: session.won=true
		KEY_R: session=Session.new()
		KEY_ESCAPE: pass
		_: return
	reset_view()

func ink(s,x,y,px=18,col=PAPER,font=ThemeDB.fallback_font):
	board.draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func fill(x,y,w,h,color):
	board.draw_rect(Rect2(x,y,w,h),color)

func paint():
	buttons.clear()
	var r=session.r
	var person=Session.People[session.id]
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
	fill(590,94,625,580,Color("0f111df5"))
	board.draw_rect(Rect2(590,94,625,580),EDGE,false,2)
	for x in [598,1207]:
		for y in [102,666]:
			board.draw_colored_polygon(PackedVector2Array([Vector2(x-5,y),Vector2(x,y-5),Vector2(x+5,y),Vector2(x,y+5)]),GOLD)
	ink(person.name,631,157,41,GOLD,SERIF)
	ink(person.role+"    /    "+session.job[1],633,196,18,accent)
	fill(632,213,538,1,EDGE)
	ink(feedback,633,349,17,accent)
	for i in choices.size():
		var key=choices[i]
		var y=370+i*56
		var on=i==selected
		var box=Rect2(630,y,544,48)
		buttons[i]=box
		board.draw_rect(box,Color(accent,0.15) if on else Color("202331"))
		board.draw_rect(box,GOLD if on else Color("474456"),false,1)
		if gift:
			board.draw_texture(icons[key],Vector2(646,y+10))
			ink(ITEMS[key],692,y+31,19)
			ink("× %d"%session.pack.count(key),1106,y+31,19,GOLD)
		else:
			ink(Session.HELP[session.actor] if key=="help" else NAMES[key],655,y+31,20,GOLD if on else PAPER)
			if r.personal.social.last.get(key,0)==session.day: ink("Besok",1081,y+30,16,DIM)
		if on: ink("›",1146,y+32,24,GOLD)
	if gift: ink("Esc   Kembali",633,641,17,DIM)
	fill(45,548,487,126,Color("10111eee"))
	ink(r.stage,69,590,26,accent,SERIF)
	for i in 2:
		var x=70+i*230
		var value=[r.affection,r.trust][i]
		ink(["Kedekatan","Kepercayaan"][i],x,628,17)
		ink(str(value),x+154,628,17,GOLD)
		fill(x,644,188,5,Color("494454"))
		fill(x,644,1.88*value,5,[Color("f49998"),accent][i])
	fill(0,704,1280,64,Color("10111ef7"))
	ink("↑ ↓   Pilih      Enter   Konfirmasi",42,744,17,PAPER)
	ink("T   Waktu      C   Cuaca      N   Hari baru      K   Raja tumbang      R   Reset",542,744,17,DIM)
