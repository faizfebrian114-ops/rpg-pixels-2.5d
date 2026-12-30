extends Node2D

const Portrait = preload("res://portraits/portrait.gd")
const SERIF = preload("res://portraits/DejaVuSerif.ttf")
const GOLD = Color("f3d399")
const IVORY = Color("fff4e0")
const PANEL = Color("101326f5")
const TITLES = ["PENDETA ROWAN", "KAPTEN PENJAGA", "ALKEMIS"]
const MOODS = [
	["Normal","Malu","Senang","Merona","Romantis","Terkejut","Gugup","Panik","Sedih"],
	["Normal","Malu","Senang","Marah","Romantis","Serius","Kesal","Percaya diri","Cemburu"],
	["Normal","Menggoda","Senyum","Serius","Romantis","Terkejut","Kedip","Percaya diri","Sedih"]
]
const LINES = [
	["Duduklah sebentar. Aku perlu memeriksa tanganmu.", "Jangan menatapku begitu… Aku jadi lupa di mana kutaruh perbannya.", "Sudah bisa ditekuk lagi? Syukurlah!", "Kau… menyimpan bunga yang kuselipkan di perban itu?", "Besok, mampirlah lagi. Kau tak perlu terluka dulu untuk menemuiku.", "Kau sudah bisa berdiri?", "Tunggu, aku tadi menakar tiga tetes… atau empat?", "Jangan diminum! Itu cairan pembersih luka!", "Aku masih menyiapkan dua cangkir teh setiap pagi. Padahal dia sudah pergi."],
	["Patroli terakhir sudah kembali. Bagaimana jalan di utara?", "Aku menunggu laporanmu. Siapa bilang aku menunggumu?", "Ha! Kau masih ingat sandi lama kita!", "Ada jejak baru di gerbang. Jangan tinggalkan posmu.", "Kalau kau mau berjalan bersamaku, giliran jagaku berakhir saat lonceng berbunyi.", "Periksa jejak di sebelah barat. Aku akan menjaga gerbang.", "Sudah berapa kali kubilang, ketuk dulu sebelum masuk!", "Tiga anak panah. Tiga sasaran. Sekarang giliranmu.", "Rupanya kau juga mengajak dia melihat matahari terbenam."],
	["Coba lihat botol ini di bawah cahaya lentera.", "Kau terus menatapku. Perlu kubuatkan ramuan keberanian?", "Ternyata kau juga bisa membuatku kehilangan kata-kata!", "Jangan cabut sumbatnya. Satu tetes saja bisa membekukan seluruh ruangan.", "Bintang pertama sudah muncul. Temani aku di balkon, ya?", "Segelnya terbuka sendiri?", "Satu rahasia kecil. Kau bisa menjaganya, kan?", "Beri aku satu malam. Besok kau akan tahu nama penulisnya.", "Tulisan tangan ini… aku tak menyangka akan melihatnya lagi."]
]
var portrait := Portrait.new()
var frame := Node2D.new()
var hud := Node2D.new()
var index := 0
var auto := false
var clock := 0.0
var fade: Tween
var buttons := {}
var pending := -1

func _ready():
	var window := get_window()
	window.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	window.content_scale_size = Vector2i(1280,720)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var street := Sprite2D.new()
	street.texture = preload("res://portraits/art/rowan.png")
	street.scale = Vector2(1280,720) / Vector2(street.texture.get_size())
	street.position = Vector2(640,360)
	street.modulate = Color("9999ad")
	add_child(street)
	add_child(frame)
	frame.add_child(portrait)
	add_child(hud)
	hud.draw.connect(_paint)
	select(0)

func select(slot:int):
	clock = 0
	pending = posmod(slot,27)
	if fade:
		fade.kill()
	var changed := portrait.actor != pending / 9
	if not portrait.animated:
		_show_pending()
		frame.modulate = Color.WHITE
		return

	if changed:
		fade = create_tween()
		if portrait.actor >= 0:
			fade.tween_property(frame,"modulate",Color(0.7,0.72,0.8,0),0.15)
		else:
			frame.modulate.a = 0
		fade.tween_callback(_show_pending)
		fade.tween_property(frame,"modulate",Color.WHITE,0.23)
	else:
		frame.modulate = Color.WHITE
		_show_pending()

func _show_pending():
	index = pending
	var id := index / 9
	portrait.present(id,index%9)
	_layout()

func _layout():
	var id := portrait.actor
	if id < 0:
		return
	var zoom := 0.72 if hud.visible else 0.45
	frame.scale = Vector2.ONE * zoom
	frame.position = Vector2(640 - Portrait.BRIDGE[id].x * zoom, 12)
	hud.queue_redraw()

func _process(delta):
	if auto:
		clock += delta
		if clock >= 3.6:
			select(index+1)

func _label(s:String,x:float,y:float,sz:int,col:Color,font:Font=ThemeDB.fallback_font):
	hud.draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,col)

func _button(action:String,title:String,x:int,y:int,width:int,on:bool):
	var box := Rect2(x,y,width,36)
	buttons[action] = box
	hud.draw_rect(box, Color("423043") if on else PANEL)
	hud.draw_rect(box,GOLD if on else Color("846744"),false,1)
	hud.draw_string(ThemeDB.fallback_font,Vector2(x,y+24),title,HORIZONTAL_ALIGNMENT_CENTER,width,16,GOLD if on else IVORY)

func _paint():
	var id := index / 9
	var mood := index % 9
	for i in 3:
		_button(str(i),Portrait.IDS[i].capitalize(),32+116*i,26,110,id==i)
	_button("motion","Animasi " + ("aktif" if portrait.animated else "mati"),1000,26,138,portrait.animated)
	_button("auto","Auto",1146,26,96,auto)
	var panel := Rect2(74,504,1132,190)
	hud.draw_rect(panel,PANEL)
	hud.draw_rect(panel,GOLD,false,2)
	hud.draw_rect(panel.grow(-6),Color("836541"),false,1)
	_label(Portrait.IDS[id].capitalize(),114,552,32,GOLD,SERIF)
	_label(TITLES[id],287,550,15,Color("c6b697"))
	_label("%02d  /  27" % (index+1),1080,549,16,GOLD)
	hud.draw_line(Vector2(115,566),Vector2(1165,566),Color("836541"))
	for x in [85,1195]:
		for y in [515,683]:
			var c := Vector2(x,y)
			var u := Vector2.RIGHT * (1 if x < 640 else -1)
			var v := Vector2.DOWN * (1 if y < 600 else -1)
			hud.draw_polyline(PackedVector2Array([c+u*64,c+u*23,c+v*23,c+v*43]),GOLD,1.2,true)
			hud.draw_colored_polygon(PackedVector2Array([c+u*6,c+v*6,c-u*6,c-v*6]),GOLD)
	_label(LINES[id][mood],114,605,23,IVORY)
	for i in 9:
		_button("m"+str(i),MOODS[id][i],102+116*i,632,110,i==mood)
	_button("hide","Sembunyi  [H]",822,521,132,false)
	_button("next","Lanjut   ›",960,521,100,true)

func _action(key:String):
	match key:
		"auto":
			auto = not auto
			clock = 0
			hud.queue_redraw()
		"motion":
			portrait.animated = not portrait.animated
			select(pending)
		"hide":
			hud.visible = not hud.visible
			_layout()
		"next": select(pending+1)
		"back": select(pending-1)
		_:
			if key.begins_with("m"):
				select(pending/9*9 + key.right(1).to_int())
			else:
				select(key.to_int()*9)

func _unhandled_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not hud.visible:
			_action("hide")
			return
		for key in buttons:
			if buttons[key].has_point(event.position):
				_action(key)
				return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_RIGHT, KEY_SPACE, KEY_ENTER: _action("next")
			KEY_LEFT: _action("back")
			KEY_H: _action("hide")
			KEY_A: _action("motion")
			KEY_ESCAPE: get_tree().quit()
