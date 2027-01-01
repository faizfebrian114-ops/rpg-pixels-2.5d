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
const NAMES={"finish":"Nikmati waktu bersama","cancel":"Batalkan perjalanan","sweet":"Katakan aku merindukanmu","talk":"Mengobrol","gift":"Berikan hadiah","walk":"Jalan bersama","meal":"Makan bersama","date":"Ajak berkencan"}
const ITEMS={"bread":"Roti gandum","apple":"Apel","gauntlets":"Sarung tangan besi","orc_material":"Besi orc"}
const ACCENTS=[Color("acdff6"),Color("ffaf8e"),Color("d7bafa")]
const DIM=Color("c4bfd0")
var world
var session
var old_mode
var old_stretch
var portrait=Portrait.new()
var gift:=false
var selected:=0
var first:=0
var reply:=""
var feedback:=""
var choices=[]
var accent:Color
var icons={}
var board=Node2D.new()

func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	build()
	hide()
	set_process_input(false)
	portrait.set_process(false)

func begin(key):
	if get_tree().paused or world.chart.visible or world.interior: return
	if world.hero.stats.hp<=0 or world.hero.state!=world.hero.State.MOVE: return
	session=preload("live.gd").new()
	session.bind(world,key)
	old_mode=get_window().content_scale_mode
	old_stretch=get_window().content_scale_stretch
	get_window().content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_stretch=Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	world.life.interrupt()
	world.hero.guard=false
	world.hero.queued=""
	world.hero.velocity=Vector2.ZERO
	world.get_node("UI").hide()
	world.get_node("Focus").hide()
	get_tree().paused=true
	show()
	set_process_input(true)
	portrait.set_process(true)
	reset_view()

func close():
	hide()
	set_process_input(false)
	portrait.set_process(false)
	get_window().content_scale_mode=old_mode
	get_window().content_scale_stretch=old_stretch
	world.get_node("UI").show()
	world.get_node("Focus").show()
	get_tree().paused=false

func build():
	add_child(background)
	background.draw.connect(func():
		background.draw_rect(Rect2(0,0,1280,768),Color("12112499" if world else "12112455"))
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

func reset_view():
	gift=false
	selected=0
	reply=session.greeting()
	feedback=""
	refresh_view(0)

func refresh_view(mood):
	first=0
	buttons.clear()
	choices=session.gifts() if gift else session.actions()
	if gift:
		for key in choices:
			if not icons.has(key): icons[key]=load(session.pack.catalog[key].icon)
	selected=clampi(selected,0,choices.size()-1)
	accent=ACCENTS[session.actor]
	portrait.present(session.actor,mood)
	text.text=reply
	board.queue_redraw()

func act():
	var before=session.r.affection
	var trust=session.r.trust
	var key=choices[selected]
	if world and key=="talk":
		var id=session.id
		close()
		world.dialogue.begin(id)
		return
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

func move_selection(step):
	selected=posmod(selected+step,choices.size())
	first=clampi(first,maxi(0,selected-4),selected)
	board.queue_redraw()

func _input(e):
	if world: get_viewport().set_input_as_handled()
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			move_selection(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1)
			return
		if e is InputEventMouseButton and (not e.pressed or e.button_index!=MOUSE_BUTTON_LEFT): return
		for key in buttons:
			if not buttons[key].has_point(e.position*2 if world else e.position): continue
			if key is int:
				selected=key
				board.queue_redraw()
				if e is InputEventMouseButton: act()
			elif e is InputEventMouseButton: control(key)
			return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_UP,KEY_DOWN:
				move_selection(1 if e.keycode==KEY_DOWN else -1)
			KEY_ENTER,KEY_KP_ENTER: act()
			_: control(e.keycode)

func control(k):
	if k==KEY_ESCAPE:
		if gift: reset_view()
		else: close()

func ink(s,x,y,px=18,col=PAPER,font=ThemeDB.fallback_font):
	board.draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func fill(x,y,w,h,color):
	board.draw_rect(Rect2(x,y,w,h),color)

func paint():
	buttons.clear()
	var r=session.r
	var person=Session.People[session.id]
	heading()
	fill(590,94,625,580,Color("0f111df5"))
	board.draw_rect(Rect2(590,94,625,580),EDGE,false,2)
	for x in [598,1207]:
		for y in [102,666]:
			board.draw_colored_polygon(PackedVector2Array([Vector2(x-5,y),Vector2(x,y-5),Vector2(x+5,y),Vector2(x,y+5)]),GOLD)
	ink(person.name,631,157,41,GOLD,SERIF)
	ink(person.role+"    /    "+session.job[1],633,196,18,accent)
	fill(632,213,538,1,EDGE)
	ink(feedback,633,349,17,accent)
	for i in range(first,mini(choices.size(),first+5)):
		var key=choices[i]
		var y=370+(i-first)*56
		var on=i==selected
		var box=Rect2(630,y,544,48)
		buttons[i]=box
		board.draw_rect(box,Color(accent,0.15) if on else Color("202331"))
		board.draw_rect(box,GOLD if on else Color("474456"),false,1)
		if gift:
			board.draw_texture_rect(icons[key],Rect2(646,y+10,28,28),false)
			ink(ITEMS.get(key,session.pack.catalog[key].title),692,y+31,19)
			ink("× %d"%session.pack.count(key),1106,y+31,19,GOLD)
		else:
			ink(Session.HELP[session.actor] if key=="help" else NAMES[key],655,y+31,20,GOLD if on else PAPER)
			if r.personal.social.last.get(key,0)==session.day:
				ink("Tanpa poin" if key=="talk" else "Besok",1021,y+30,16,DIM)
		if on: ink("›",1146,y+32,24,GOLD)
	if choices.size()>5: ink("%d / %d"%[selected+1,choices.size()],1096,349,16,GOLD)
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
	footer()

func footer():
	ink("Esc   Kembali" if gift else "Esc   Tutup",1060,744,17,DIM)
	if gift: ink("Satu hadiah per hari untuk setiap orang",425,744,17,DIM)
	elif "meal" in choices: ink("Makan bersama menggunakan 1 roti",425,744,17,DIM)
	elif session.r.personal.social.has("outing"): ink("Tutup menu untuk melanjutkan perjalanan",425,744,17,DIM)

func heading():
	var c=world.clock
	ink("ROWAN",32,42,20,GOLD,SERIF)
	ink(world.hud.zone,220,41,19,accent)
	var weather=world.weather.RULES.data[world.weather.current].label
	ink("Hari %d     •     %s     •     %s"%[c.day,c.time_text(c.elapsed_minutes),weather],900,41,20,GOLD)
