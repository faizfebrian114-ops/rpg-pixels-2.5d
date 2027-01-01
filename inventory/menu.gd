extends Control
const GOLD = Color("edc47d")
const IVORY = Color("f9edd3")
const DIM = Color("c0b398")
const LINE = Color("75593b")
const RARITY = {"Common":Color("dbccb2"),"Uncommon":Color("8ed2a3"),"Rare":Color("85bff4"),"Epic":Color("ce94ff"),"Legendary":Color("ffac54")}
const LABELS = {"hp":"HP","sp":"Stamina","attack":"Serang","def":"Pertahanan","block":"Hemat blok"}
const GRID = Vector2(222,83)
const GEAR = [Vector2(30,83),Vector2(30,120),Vector2(30,157),Vector2(30,194),Vector2(30,231),Vector2(164,83),Vector2(164,120),Vector2(164,157),Vector2(164,194)]
const EMPTY = ["Kpl","Baju","Kaki","Tgn","Boot","Utama","Perisai","Leher","Jari"]
var world
var bag
var shop := ""
var stock := []
var icons := {}
var cursor := Vector2.ZERO
var selected := 0
var drag := -1
var confirm := ""
var pending := ""
var note := ""
var buttons := {}

func setup(scene):
	world = scene
	bag = world.pack
	bag.changed.connect(queue_redraw)
	process_mode = PROCESS_MODE_ALWAYS
	size = Vector2(640,384)
	hide()

func open(vendor := "", assortment:Array = []):
	if world.hero.stats.hp<=0 or get_tree().paused: return
	world.hero.guard = false
	world.hero.queued = ""
	shop = vendor
	stock.clear()
	if shop:
		for item in bag.catalog.values():
			if item.vendor==shop and (assortment.is_empty() or item.id in assortment): stock.append(item.id)
		stock.sort_custom(func(a,b): return bag.catalog[a].buy<bag.catalog[b].buy)
	selected = 30 if shop else maxi(0,bag.cells.find_custom(func(c): return not c.is_empty()))
	confirm = ""
	note = ""
	drag = -1
	get_tree().paused = true
	show()
	queue_redraw()

func close():
	hide()
	get_tree().paused = false

func rect(i):
	if i<30: return Rect2(GRID+Vector2(i%6,i/6)*39,Vector2(36,36))
	if shop: return Rect2(36+41*((i-30)%4),94+46*((i-30)/4),36,36)
	return Rect2(GEAR[i-30],Vector2(34,34))

func hit():
	for i in 30+(stock.size() if shop else 9):
		if rect(i).has_point(cursor): return i
	return -1

func item_id(i):
	if i<0: return ""
	if i<30: return bag.cells[i].get("id","")
	return stock[i-30] if shop else bag.gear.get(bag.SLOTS[i-30],"")

func action():
	var id = item_id(selected)
	if not id: return ""
	if shop: return "Beli" if selected>=30 else ("Jual" if bag.catalog[id].sell else "")
	if selected>=30: return "Lepas"
	if bag.catalog[id].slot: return "Pasang"
	if world.get("housing") and id in world.housing.MEALS: return "Gunakan"
	return "Gunakan" if bag.catalog[id].restore else ""

func execute(cmd):
	var id = item_id(selected)
	note = ""
	if cmd in ["Pasang","Lepas","Gunakan","Beli","Jual"] and cmd!=action(): return
	match cmd:
		"Tutup": close()
		"Urutkan": bag.sort_items()
		"Pisah":
			if not bag.split(selected): note = "Perlu tumpukan dan satu slot kosong."
		"Pasang": bag.equip(selected)
		"Lepas":
			if not bag.unequip(bag.SLOTS[selected-30]): note = "Tas penuh."
		"Gunakan":
			if world.get("housing") and id in world.housing.MEALS:
				if world.housing.use(id,selected): note="Bonus aktif · "+world.housing.EFFECTS[id][2]
			elif not bag.consume(selected,world.hero.stats): note = "Tidak perlu pemulihan."
		"Jual","Beli","Buang","Baru","Muat","Lanjut":
			confirm = cmd
			pending = id
		"Simpan": note = world.save_game()
		"Batal": confirm = ""
		"Ya":
			var request = confirm
			confirm = ""
			if pending!=id: return
			match request:
				"Beli":
					if bag.gold<bag.catalog[id].buy: note = "Emas tidak cukup."
					elif not bag.buy(shop,id): note = "Tas penuh."
					else: note = bag.catalog[id].title+" dibeli."
				"Jual":
					if bag.sell(selected,id): note = bag.catalog[id].title+" terjual."
				"Buang":
					if bag.take(selected,id): world.pouch(world.hero.position,{id:1},true)
				"Baru","Muat","Lanjut": note = world.resume_game(request=="Baru")
		"Cadangan":
			confirm = ""
			note = world.resume_game(false,true)
	queue_redraw()

func _input(e):
	if not visible:
		if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_I and not get_tree().paused:
			open()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_I]:
			if confirm: execute("Batal")
			else: close()
		elif confirm and e.keycode==KEY_ENTER: execute("Ya")
	if not e is InputEventMouse: return
	cursor = e.position
	queue_redraw()
	var i = hit()
	if e is InputEventMouseMotion: return
	if not e is InputEventMouseButton: return
	if not e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT and drag>=0:
			if i>=0 and i<30 and i!=drag:
				bag.move(drag,i)
				selected = i
			drag = -1
		return
	for name_key in buttons:
		if buttons[name_key].has_point(cursor) and e.button_index==MOUSE_BUTTON_LEFT:
			if (name_key in ["Batal","Ya","Cadangan"])==(confirm!=""): execute(name_key)
			return
	if confirm or i<0: return
	selected = i
	note = ""
	if not item_id(i): return
	if e.button_index==MOUSE_BUTTON_RIGHT: execute(action())
	elif e.button_index==MOUSE_BUTTON_LEFT and i<30:
		if e.shift_pressed: execute("Pisah")
		else: drag = i

func box(r,bg,edge=LINE):
	draw_rect(r,bg)
	draw_rect(r,edge,false,1)

func text(s,x,y,px=11,color=IVORY,width=-1):
	var font = ThemeDB.fallback_font
	while width>0 and px>8 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>width: px -= 1
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_CENTER if width>0 else HORIZONTAL_ALIGNMENT_LEFT,width,px,color)

func button(cmd,x,y,w,hot=false):
	var r = Rect2(x,y,w,24)
	buttons[cmd] = r
	box(r,Color("68462c") if r.has_point(cursor) else (Color("385049") if hot else Color("302722")),GOLD if hot or r.has_point(cursor) else LINE)
	text(cmd,x,y+16,11,IVORY,w)

func icon(id,p):
	if not icons.has(id): icons[id] = load(bag.catalog[id].icon)
	draw_texture_rect(icons[id],Rect2(p,Vector2(28,28)),false)

func portrait():
	var pose = world.hero.pose
	var sheet = pose.wardrobe.get(pose.WALK,pose.WALK)
	draw_texture_rect_region(sheet,Rect2(82,103,64,96),Rect2(0,0,32,48))
	if pose.defended: draw_texture_rect_region(pose.shield.texture,Rect2(114,135,48,48),Rect2(0,0,24,24))
	if pose.armed:
		draw_set_transform(Vector2(90,158),-0.48,Vector2(2,2))
		draw_texture(pose.sword.texture,Vector2(-6,-28))
		draw_set_transform(Vector2.ZERO)
	var h = world.hero
	text("HP  %d   ·   SP  %d"%[h.stats.maximum,h.stats.max_sp],65,215,10,GOLD,96)
	for j in 3:
		text(["Serang","Pertahanan","Biaya blok"][j],71,232+15*j,10,DIM)
		text(str(int([h.attack,h.defense,h.guard_cost][j])),139,232+15*j,11,IVORY)

func detail(index):
	var id = item_id(index)
	if not id: return
	var item = bag.catalog[id]
	var color = RARITY[item.rarity]
	icon(id,Vector2(523,88))
	text(item.title,465,137,14,color,144)
	text(item.rarity+"  ·  "+item.category,465,155,10,DIM,144)
	draw_line(Vector2(477,167),Vector2(597,167),LINE)
	text(item.description,465,187,10,IVORY,144)
	var mods = item.mods if item.slot else item.restore
	var y = 209
	for k in mods:
		text("+%d  %s"%[mods[k],LABELS[k]],465,y,12,Color("a8d9b0"),144)
		y += 17
	if world.get("housing") and id in world.housing.MEALS:
		var effect=world.housing.EFFECTS[id]
		text(effect[2],465,232,10,GOLD,144)
		text("Durasi %d jam"%[effect[1]/60],465,247,10,DIM,144)
	if item.slot: text(item.slot,465,248,10,DIM,144)
	text(("Beli   %d"%item.buy if shop and index>=30 else "Jual   %d"%item.sell)+" emas",465,267,11,GOLD,144)

func _draw():
	buttons.clear()
	draw_rect(Rect2(0,0,640,384),Color("080709ad"))
	box(Rect2(12,12,616,360),Color("121518"),GOLD)
	box(Rect2(16,16,608,352),Color("1d1b1b"))
	for x in [16,624]:
		for y in [16,368]: draw_colored_polygon(PackedVector2Array([Vector2(x-4,y),Vector2(x,y-4),Vector2(x+4,y),Vector2(x,y+4)]),GOLD)
	text("ROWAN    /    "+("PASAR" if shop else "BEKAL"),29,41,12,GOLD)
	text("Pandai Besi  ·  Bara" if shop=="Bara" else ("Toko Umum  ·  Sari" if shop else "Perlengkapan"),200,43,18,IVORY,240)
	text("%d  emas"%bag.gold,479,41,13,GOLD,80)
	button("Tutup",563,23,51)
	draw_line(Vector2(28,53),Vector2(612,53),LINE)
	for col in [[24,180,"DAGANGAN" if shop else "PETUALANG"],[215,244,"TAS     %d / 30"%(30-bag.cells.count({}))],[464,149,"RINCIAN"]]:
		box(Rect2(col[0],61,col[1],222),Color("15171a"),Color("43382f"))
		text(col[2],col[0],76,10,GOLD,col[1])
	if not shop: portrait()
	var hover = hit() if not confirm else -1
	for i in 30+(stock.size() if shop else 9):
		var r = rect(i)
		var id = item_id(i)
		var color = RARITY[bag.catalog[id].rarity] if id else Color("433a33")
		box(r,color.darkened(0.76) if id else Color("211f20"),GOLD if i in [selected,hover] else color.darkened(0.38) if id else color)
		if i==selected: draw_rect(r.grow(1),GOLD,false,1)
		if id:
			icon(id,r.get_center()-Vector2(14,14))
			if i<30 and bag.cells[i].qty>1:
				draw_rect(Rect2(r.end-Vector2(14,13),Vector2(14,13)),Color("14120fea"))
				text(str(bag.cells[i].qty),r.end.x-14,r.end.y-2,10,IVORY,14)
			if i>=30 and shop: text(str(bag.catalog[id].buy),r.position.x,r.end.y+9,9,GOLD,36)
		elif i>=30: text(EMPTY[i-30],r.position.x,r.position.y+21,9,DIM,34)
	detail(hover if item_id(hover) else selected)
	if not shop:
		button("Simpan",25,293,60)
		button("Muat",90,293,54)
		button("Lanjut",149,293,56)
		button("Baru",210,293,48)
	button("Urutkan",270,293,65)
	if selected<30 and item_id(selected):
		if bag.cells[selected].qty>1: button("Pisah",341,293,53)
		if not shop and bag.catalog[item_id(selected)].category!="Quest": button("Buang",400,293,57)
	if action(): button(action(),466,293,145,true)
	text(note if note else "Klik untuk memilih    ·    Klik kanan untuk aksi cepat    ·    Seret untuk memindah",25,338,11,GOLD if note else DIM,590)
	text("Esc   Kembali     /     Permainan dijeda",25,357,10,DIM,590)
	if drag>=0 and item_id(drag): icon(item_id(drag),cursor-Vector2(14,14))
	if confirm:
		buttons.clear()
		draw_rect(Rect2(0,0,640,384),Color("040305bb"))
		box(Rect2(159,136,322,112),Color("211e1c"),GOLD)
		var question = "Mulai lagi? Simpanan lama tetap ada." if confirm=="Baru" else "Muat simpanan terakhir?"
		if confirm in ["Jual","Beli","Buang"]:
			var item = bag.catalog[pending]
			question = confirm+" 1 × "+item.title
			if confirm!="Buang": question += " · %d emas"%(item.buy if confirm=="Beli" else item.sell)
		text(question,167,171,14,IVORY,306)
		text("Perubahan yang belum disimpan akan hilang." if confirm in ["Baru","Muat","Lanjut"] else "Konfirmasi tindakan",167,190,11,DIM,306)
		if confirm=="Muat":
			button("Batal",174,205,90)
			button("Cadangan",270,205,100)
			button("Ya",376,205,90,true)
		else:
			button("Batal",200,205,110)
			button("Ya",330,205,110,true)
