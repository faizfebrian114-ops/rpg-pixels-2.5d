extends Node2D
const GOLD = Color("edc784")
const PAPER = Color("fff1d8")
const INK = Color("10101df5")
const EDGE = Color("896843")
const SERIF = preload("res://portraits/DejaVuSerif.ttf")
var manager
var buttons := {}
var scroll := 0
var pointer := Vector2(-1,-1)
var background := Node2D.new()
var text := Label.new()

func bind(session):
	manager = session
	manager.add_child(background)
	manager.move_child(background,0)
	background.draw.connect(backdrop)
	add_child(text)
	text.position = Vector2(110,571)
	text.size = Vector2(1050,88)
	text.add_theme_font_size_override("font_size",25)
	text.add_theme_color_override("font_color",PAPER)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE

func backdrop():
	if manager.special:
		background.draw_texture_rect(load("res://portraits/art/rowan.png"),Rect2(0,0,1280,768),false)
	background.draw_rect(Rect2(0,0,1280,768),Color("0b0b20a3"))

func refresh():
	visible = not manager.hidden
	manager.frame.visible = not manager.log_open
	text.visible = not manager.log_open
	text.text = manager.line[2]
	text.visible_characters = int(manager.letters)
	background.queue_redraw()
	queue_redraw()

func label(s:String,x:int,y:int,px:=20,color:=PAPER,font:Font=ThemeDB.fallback_font):
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func panel(box:Rect2):
	draw_rect(box,INK)
	draw_rect(box,GOLD,false,2)
	draw_rect(box.grow(-7),EDGE,false,1)
	for x in [box.position.x+7, box.end.x-7]:
		for y in [box.position.y+7,box.end.y-7]:
			var c = Vector2(x,y)
			draw_colored_polygon(PackedVector2Array([c+Vector2.UP*6,c+Vector2.RIGHT*6,c+Vector2.DOWN*6,c+Vector2.LEFT*6]),GOLD)

func button(cmd:String,title:String,box:Rect2,on:=false,disabled:=false):
	buttons[cmd] = box
	var marked = not disabled and (on or box.has_point(pointer))
	draw_rect(box,Color("4d3133") if marked else INK)
	draw_rect(box,GOLD if marked else EDGE,false,1.5)
	var col = Color("90877c") if disabled else (GOLD if marked else PAPER)
	draw_string(ThemeDB.fallback_font,box.position+Vector2(0,box.size.y/2+7),title,HORIZONTAL_ALIGNMENT_CENTER,box.size.x,19,col)

func hit(p:Vector2) -> String:
	for key in buttons:
		if buttons[key].has_point(p): return key
	return "none" if manager.choices else "next"

func hover(p:Vector2):
	pointer = p
	queue_redraw()

func _draw():
	buttons.clear()
	var m = manager
	if m.log_open:
		panel(Rect2(70,45,1140,665))
		label("Riwayat percakapan",110,115,35,GOLD,SERIF)
		label("↑ ↓   Gulir     ·     Klik untuk kembali",788,111,19)
		var end = m.history.size()-scroll
		var y = 166
		for item in m.history.slice(maxi(0,end-9),end):
			draw_multiline_string(ThemeDB.fallback_font,Vector2(110,y),item,HORIZONTAL_ALIGNMENT_LEFT,1050,19,2,PAPER)
			y += 59
		return
	panel(Rect2(64,483,1152,253))
	label("Kamu" if m.player_turn else m.person.name,110,540,38,GOLD,SERIF)
	label("PETUALANG" if m.player_turn else m.person.role.to_upper(),325,537,18)
	var bond = "Afeksi  %d / 100"%m.record.affection
	if m.gain: bond += "   +%d"%m.gain
	label(bond,941,536,21,GOLD)
	draw_line(Vector2(110,555),Vector2(1170,555),EDGE,1.5)
	if m.choices:
		for i in m.person.options.size():
			button("option"+str(i),str(i+1)+"   "+m.person.options[i][0],Rect2(718,242+70*i,486,58),i==m.cursor)
	var titles = ["Riwayat","Auto","Lewati",["Pelan","Sedang","Cepat"][m.speed],"Animasi","Sembunyi","Tutup","Lanjut  ›" if m.waiting else "Tampil"]
	var keys = ["log","auto","skip","speed","motion","hide","close","next"]
	for i in keys.size():
		var on = [false,m.auto,m.skip,false,m.animated,false,false,true][i]
		if i==7 and m.choices: continue
		button(keys[i],titles[i],Rect2(108+i*134,663,126,44),on,i==2 and (not m.seen or m.choices))
	if m.debug:
		draw_rect(Rect2(16,12,1248,42),INK)
		label("%s    %s    %s    trust %d    %s"%[m.speaker,m.line[0],m.record.stage,m.record.trust,str(m.record.events)],30,40,17)
