extends Node2D
const GOLD = Color("f3c57a")
const PAPER = Color("f9eed8")
const MUTED = Color("a2baba")
const MINT = Color("93e2c4")
var model
var menu := ""
var cursor := 0
var deposit := true
var message := ""
var art := {}

func _open(key):
	menu=key
	cursor=0
	message=""
	deposit=true

func _rows():
	var rows = []
	var cells = model.bag.cells if deposit else model.chest.cells
	for i in cells.size():
		if not cells[i].is_empty(): rows.append(i)
	return rows

func handle(k):
	if k==KEY_TAB and menu=="Peti":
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
	if not art.has(id): art[id]=load(model.bag.catalog[id].icon)
	var tex = art[id]
	var scale_factor = minf(30.0/tex.get_width(),24.0/tex.get_height())
	var size = Vector2(tex.get_size()*scale_factor).round()
	draw_texture_rect(tex,Rect2(Vector2(x,y)-size/2,size),false)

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
		label(346 if storage else 197,y+4,"×%d"%(cells[rows[i]].qty if storage else model.bag.count(id)),12,GOLD)
		if not storage: label(242,y+4,model.EFFECTS[id][2],12,MINT)
	var tip = "Pindahkan satu barang" if storage else "Durasi %d jam"%[model.EFFECTS[rows[cursor]][1]/60]
	label(55,275,message if message else tip,12,MINT)
	label(55,301,"↑ ↓   Pilih      Enter   Konfirmasi",12)
