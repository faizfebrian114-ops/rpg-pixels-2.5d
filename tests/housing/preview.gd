extends Node2D

var save_path = "user://housing95_preview.dat"
const ROOMS = [
	["Adventurer House","pine","table","chest","Lantai kayu","Jamuan sederhana"],
	["Elysia","ivory","prayer","lilies","Buku doa","Lili putih"],
	["Scarlett","scarlet","command","armor","Meja komando","Zirah & pedang"],
	["Selene","violet","research","crystal","Meja riset","Ramuan & kristal"]
]
const GOLD = Color("f3c57a")
const PAPER = Color("f9eed8")
const MUTED = Color("a2baba")
const MINT = Color("93e2c4")
var model = preload("state.gd").new()
var room: Node2D
var player: CharacterBody2D
var index := 0
var menu := ""
var cursor := 0
var deposit := true
var message := ""
var stations = {"Tidur":Vector2(-66,-63),"Peti":Vector2(-65,-32),"Meja":Vector2(48,-68),"Kalender":Vector2(-10,-108)}
var art := {}

func _ready():
	texture_filter = TEXTURE_FILTER_NEAREST
	add_child(model.clock)
	var bg = ColorRect.new()
	bg.color = Color("101b22")
	bg.size = Vector2(640,384)
	bg.z_index = -20
	add_child(bg)
	for key in ["crystal","potions","banner","bench","pine","ivory","scarlet","violet","table","prayer","command","research","chest","calendar","lilies","armor","rest"]:
		art[key] = load("res://tests/housing/art/"+key+".png")
	for id in model.MEALS+["apple"]:
		art[id] = load(model.bag.catalog[id].icon)
	_show_room(0)

func _prop(key,foot,width,depth):
	var s = Sprite2D.new()
	s.texture = art[key]
	s.offset.y = -s.texture.get_height()*0.5
	s.position = foot
	room.add_child(s)
	VillageArt.cast(s)
	if width: VillageArt.block(room,foot-Vector2(0,depth/2.0),Vector2(width,depth))

func _show_room(n):
	if room: room.free()
	index = n
	menu = ""
	message = ""
	room = Node2D.new()
	room.position = Vector2(225,331)
	room.scale = Vector2(2,2)
	room.z_index = -5
	room.y_sort_enabled = true
	add_child(room)
	var spec = ROOMS[n]
	VillageArt.draw_at(room,"planks",Vector2(0,-25),-3)
	VillageArt.draw_at(room,"buildings/timber_walls",Vector2(0,-25),-2)
	VillageArt.draw_at(room,"buildings/timber_front",Vector2.ZERO,2)
	for x in [-100,100]: VillageArt.block(room,Vector2(x,-68),Vector2(10,96))
	for y in [-119,-20]: VillageArt.block(room,Vector2(0,y),Vector2(192,10))
	_prop(spec[1],stations.Tidur,33,42)
	_prop(spec[2],stations.Meja,50,30)
	_prop(spec[3],stations.Peti if n<2 else Vector2(-29,-29),25,15)
	match n:
		0:
			_prop("calendar",stations.Kalender,0,0)
			_prop("lilies",Vector2(75,-30),22,12)
		1:
			_prop("bench",Vector2(47,-29),42,14)
			_prop("lilies",Vector2(-14,-96),20,12)
		2:
			_prop("banner",Vector2(-15,-88),16,8)
			_prop("chest",Vector2(67,-32),26,14)
		3:
			_prop("potions",Vector2(-12,-84),38,16)
			_prop("tea",Vector2(72,-32),20,10)
			room.modulate = Color("c2b0ed")
	VillageArt.light(room,Vector2(34,-87),0.32)
	if n==0:
		player = preload("res://village/player/Player.tscn").instantiate()
		player.get_node("Camera2D").enabled = false
		player.position = Vector2(-13,-52)
		room.add_child(player)

func _near():
	if index: return ""
	var best = ""
	var distance = 38.0
	for key in stations:
		var d = player.position.distance_to(stations[key])
		if d<distance:
			distance = d
			best = key
	return best

func _process(dt):
	if not index:
		model.stats.regenerate(dt*model.regen)
		if menu=="" and player.moving: message = ""
	queue_redraw()

func _open(key):
	menu = key
	cursor = 0
	message = ""
	deposit = true
	player.set_physics_process(menu=="")

func _rows():
	var rows = []
	var cells = model.bag.cells if deposit else model.chest.cells
	for i in cells.size():
		if not cells[i].is_empty(): rows.append(i)
	return rows

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	var k = event.keycode
	if k>=KEY_1 and k<=KEY_4:
		_show_room(k-KEY_1)
		return
	if index: return
	if k==KEY_ESCAPE:
		_open("")
	elif menu=="":
		match k:
			KEY_E: _open(_near())
			KEY_B: _open("Peti")
			KEY_M: _open("Meja")
			KEY_R: _open("Tidur")
			KEY_C: _open("Kalender")
			KEY_T:
				model.clock.jump(60)
				message = "Waktu maju satu jam"
			KEY_F2:
				var f = FileAccess.open(save_path,FileAccess.WRITE)
				message = "Gagal menyimpan"
				if f:
					f.store_var(model.capture())
					f.flush()
					if f.get_error()==OK: message = "Prototipe tersimpan"
			KEY_F3:
				var f = FileAccess.open(save_path,FileAccess.READ)
				message = "Prototipe dimuat" if f and model.restore(f.get_var(false)) else "Simpanan tidak tersedia"
	elif k==KEY_TAB and menu=="Peti":
		deposit = not deposit
		cursor = 0
		message = ""
	elif k in [KEY_UP,KEY_DOWN]:
		var count = _rows().size() if menu=="Peti" else model.MEALS.size()
		cursor = posmod(cursor+(1 if k==KEY_DOWN else -1),maxi(count,1))
		message = ""
	elif k in [KEY_ENTER,KEY_E]:
		if menu=="Peti":
			if _rows().is_empty(): return
			message = "Barang dipindahkan" if model.transfer(deposit,_rows()[cursor]) else "Tujuan penuh"
			cursor = clampi(cursor,0,maxi(0,_rows().size()-1))
		elif menu in ["Meja","Tidur"]:
			var id = "rest" if menu=="Tidur" else model.MEALS[cursor]
			message = model.EFFECTS[id][0]+"  •  Bonus aktif" if model.use(id) else "Persediaan habis"
			if id=="rest":
				_open("")
				message = "Bangun dengan segar"

func label(x,y,value,size=12,color=PAPER):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(value),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func panel(x,y,w,h):
	var rect = Rect2(x,y,w,h)
	draw_rect(rect,Color("192b33"))
	draw_rect(rect,Color("866e48"),false,1)

func icon(id,x,y):
	var tex = art[id]
	var scale_factor = minf(30.0/tex.get_width(),24.0/tex.get_height())
	var size = Vector2(tex.get_size()*scale_factor).round()
	draw_texture_rect(tex,Rect2(Vector2(x,y)-size/2,size),false)

func _draw():
	var c = model.clock
	var spec = ROOMS[index]
	draw_rect(Rect2(5,4,438,33),Color("101b22f0"))
	label(14,26,spec[0],18,GOLD)
	label(224,24,"Rumah Lv. 1" if not index else "Studi interior",12,MUTED)
	label(463,24,"%s   •   Hari %d   %s"%[c.weekday(c.elapsed_minutes),c.day,c.time_text(c.elapsed_minutes)],12,GOLD)
	draw_line(Vector2(12,37),Vector2(628,37),Color("866e48"))
	panel(454,47,176,279)
	label(15,348,"1  Rumah      2  Elysia      3  Scarlett      4  Selene",13,GOLD)
	if index:
		label(467,72,"RUANG PRIBADI",13,GOLD)
		label(467,100,spec[4])
		label(467,120,spec[5])
		label(467,169,"Syarat kunjungan",13,GOLD)
		for i in 3: label(467,197+i*22,["Undangan aktif","Minimal teman","Pemilik bersedia"][i],12,MUTED)
		label(467,305,"Akses terkunci",13)
		label(15,372,"Galeri desain   •   Karakter pemain tetap di luar.",12,MUTED)
		return
	label(466,69,"HP  %d / %d"%[model.stats.hp,model.stats.maximum],13)
	label(466,90,"Stamina  %d / %d"%[roundi(model.stats.stamina),roundi(model.stats.max_sp)],12)
	label(466,110,"Serangan  %d"%model.attack,12)
	label(466,135,"BONUS AKTIF",12,GOLD)
	if model.until.is_empty(): label(466,161,"Belum ada bonus",12,MUTED)
	var y = 155
	for id in model.until:
		icon(id,478,y)
		var left = model.until[id]-floori(c.elapsed_minutes)
		label(497,y,"%s   %d:%02d"%[model.EFFECTS[id][0],left/60,left%60],11,MINT)
		label(497,y+13,model.EFFECTS[id][2],11)
		y += 36
	label(15,372,"B  Peti     M  Makan     R  Tidur     C  Kalender     T  +1 jam     F2  Simpan     F3  Muat",12,MUTED)
	if menu: _modal()
	else:
		var near = _near()
		draw_rect(Rect2(5,301,227,25),Color("101b22f0"))
		label(15,318,message if message else ("E   •   "+near if near else "WASD   Bergerak     E   Gunakan"),12,MINT)

func _modal():
	draw_rect(Rect2(0,38,450,294),Color(0,0,0,0.55))
	panel(39,49,370,270)
	label(55,77,menu,17,GOLD)
	label(305,76,"Esc   Kembali",12,MUTED)
	if menu=="Kalender":
		for i in 7:
			label(57+i*48,120,model.clock.calendar.weekdays[i].left(3),12,MUTED)
			for week in 4:
				var day = week*7+i+1
				label(60+i*48,150+week*40,day,15,GOLD if (model.clock.day-1)%28+1==day else PAPER)
		label(54,303,"Siklus 28 hari   •   Hari ke-%d"%model.clock.day,12,MINT)
		return
	if menu=="Tidur":
		icon("rest",81,134)
		label(110,137,"Beristirahat sampai pukul 06.00",14)
		label(56,183,"Regenerasi stamina +15% selama 8 jam.",13,MINT)
		label(56,297,"Enter   Tidur",13)
		return
	var storage = menu=="Peti"
	var rows = _rows() if storage else model.MEALS
	var cells = model.bag.cells if deposit else model.chest.cells
	label(55,101,("Tas → Peti" if deposit else "Peti → Tas")+"     Tab   Balik arah" if storage else "Pilih hidangan   •   Bonus sejenis diperbarui",12,MUTED)
	var start = maxi(cursor-3,0)
	if rows.is_empty(): label(56,150,"Kosong")
	for i in range(start,mini(rows.size(),start+4)):
		var y = 128+36*(i-start)
		var id = cells[rows[i]].id if storage else rows[i]
		if i==cursor: draw_rect(Rect2(48,y-16,352,32),Color("345055"))
		icon(id,71,y)
		label(94,y+4,model.EFFECTS[id][0] if id in model.EFFECTS else model.bag.catalog[id].title,13)
		label(197,y+4,"×%d"%(cells[rows[i]].qty if storage else model.bag.count(id)),12,GOLD)
		if not storage: label(242,y+4,model.EFFECTS[id][2],12,MINT)
	var tip = "Pindahkan satu barang" if storage else "Durasi %d jam"%[model.EFFECTS[rows[cursor]][1]/60]
	label(55,275,message if message else tip,12,MINT)
	label(55,301,"↑ ↓   Pilih      Enter   Konfirmasi",12)
