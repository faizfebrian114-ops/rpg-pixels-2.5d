extends Node2D
const Plan = preload("plan.gd")
const INK = Color("14252c")
const PAPER = Color("fff4df")
const GOLD = Color("ffcd77")
const DIM = Color("adbfbe")
const SERIF = preload("res://portraits/DejaVuSerif.ttf")
const O = Vector2(40,126)
@onready var view = get_parent().get_parent()

func label(s:String,x:float,y:float,n:=22,c:=PAPER,center:=false,font:Font=ThemeDB.fallback_font):
	if center: x-=font.get_string_size(s,0,-1,n).x/2
	draw_string(font,Vector2(x,y),s,0,-1,n,c)

func pos(tile) -> Vector2:
	return O+Vector2(tile)*6+Vector2(3,3)

func badge(s:String,p:Vector2,c:=GOLD):
	var w := ThemeDB.fallback_font.get_string_size(s,0,-1,20).x+24
	var box := Rect2(p-Vector2(w/2,17),Vector2(w,34))
	draw_rect(box,INK)
	draw_rect(box,c,false,1)
	label(s,p.x,p.y+7,20,c,true)

func route(path:PackedVector2Array,color:Color,offset:int):
	var pts := PackedVector2Array()
	for point in path: pts.append(pos(point)+Vector2.ONE*offset)
	draw_polyline(pts,Color("15222aba"),7)
	draw_polyline(pts,color,3)
	for i in range(9,pts.size(),17):
		var dir := (pts[i]-pts[i-1]).normalized()
		draw_polyline(PackedVector2Array([pts[i]-dir*7+dir.orthogonal()*4,pts[i],pts[i]-dir*7-dir.orthogonal()*4]),color,3)
	var point := pts[int(view.clock*5)%pts.size()]
	draw_circle(point,8,INK)
	draw_circle(point,6,color)

func _draw():
	var g = view.grid
	if not view.overview:
		detail(g)
		return
	var v:int = g.plan.variant
	draw_rect(Rect2(0,0,2048,126),INK)
	draw_rect(Rect2(0,126,40,1344),INK)
	draw_rect(Rect2(1576,0,472,1536),INK)
	draw_rect(Rect2(0,1470,2048,66),INK)
	label("ROWAN    /    V3      •      STUDI RUANG     09.1",41,38,18,GOLD)
	label("ABC"[v]+"    "+Plan.TITLES[v],40,94,43,PAPER,false,SERIF)
	label("256 × 224 tile    /    32 px",1160,85,24,DIM)
	label("↑  U",1500,85,25,GOLD)
	for x in range(0,257,8):
		draw_line(O+Vector2(x*6,0),O+Vector2(x*6,1344),Color("ffffff10"))
	for y in range(0,225,8):
		draw_line(O+Vector2(0,y*6),O+Vector2(1536,y*6),Color("ffffff10"))
	for d in Plan.DISTRICTS:
		var box = g.zone(d[4],d[5],d[6],d[7])
		draw_rect(Rect2(O+Vector2(box.position)*6,Vector2(box.size)*6),Color("f8e7bb58"),false,2)
	for z in Plan.EXPANSION:
		var box = g.zone(z[0],z[1],z[2],z[3])
		var r := Rect2(O+Vector2(box.position)*6,Vector2(box.size)*6)
		draw_rect(r,Color("87cf9a3f"))
		draw_rect(r,Color("99dfae"),false,2)
		label("+",r.get_center().x,r.get_center().y+10,32,Color("bcf6cb"),true)
	for area in [[62,53,"Doa"],[151,55,"Latihan"],[180,93,"Herbal"],[110,116,"Acara"],[194,175,"Bunga"]]:
		var mid := pos(g.plan.at(area[0],area[1]))
		var r := Rect2(mid-Vector2(36,16),Vector2(72,32))
		draw_rect(r,Color("263f38"))
		label(area[2],mid.x,mid.y+6,17,Color("c8e0c4"),true)
	for rect in g.pillars:
		var block := Rect2(O+Vector2(rect.position)*6,Vector2(rect.size)*6)
		draw_rect(block.grow(-3),GOLD,false,3)
	var p := pos(g.fountain)
	draw_circle(p,31,INK)
	draw_circle(p,27,Color("5ca5b2"))
	draw_circle(p,14,Color("31647a"))
	draw_circle(p,6,PAPER)
	if view.show_routes:
		for i in 4: route(g.routes[i],Color(Plan.COLORS[i]),[-6,-2,2,6][i])
		route(g.alternate,Color("c1fa87"),0)
	if view.show_routes:
		for spot in g.spots:
			var mid := pos(spot)
			draw_circle(mid,6,INK)
			draw_circle(mid,4,Color("deffab"))
	var i := 0
	for site in g.sites.values():
		i+=1
		var r := Rect2(O+Vector2(site.box.position)*6,Vector2(site.box.size)*6)
		if view.selected==i-1: draw_rect(r.grow(4),GOLD,false,3)
		draw_rect(r,INK)
		draw_rect(r.grow(-3),Color("e3dbc5") if i<=21 else Color("c0bdaa"))
		label(str(i),r.get_center().x,r.get_center().y+6,18,INK,true)
		var q := pos(site.entry)
		draw_colored_polygon(PackedVector2Array([q+Vector2(0,-7),q+Vector2(10,8),q+Vector2(-10,8)]),INK)
		draw_colored_polygon(PackedVector2Array([q+Vector2(0,-4),q+Vector2(7,6),q+Vector2(-7,6)]),GOLD)
	for d in Plan.DISTRICTS:
		badge(d[0]+"   "+d[1],pos(g.plan.at(d[2],d[3])))
	badge("Hutan   ↑",pos(Vector2i(128,5)),PAPER)
	badge("↓   Jalur dungeon",pos(Vector2i(128,219)),PAPER)
	draw_rect(Rect2(O,Vector2(1536,1344)),DIM,false,2)
	label("Lokasi",1610,88,33,PAPER,false,SERIF)
	label("Lebar × dalam",1852,86,20,DIM)
	i = 0
	for site in g.sites.values():
		var y := 147+34*i
		if i%2==0: draw_rect(Rect2(1600,y-25,420,34),Color("ffffff09"))
		if i==view.selected: draw_rect(Rect2(1600,y-25,420,34),Color("eebd6738"))
		label("%02d"%(i+1),1611,y,19,GOLD)
		label(site.title,1657,y,20)
		label("%d × %d"%[site.box.size.x,site.box.size.y],1916,y,20,DIM)
		i+=1
	label("Lintasan uji",1610,1102,29,PAPER,false,SERIF)
	for j in 5:
		var c := Color(Plan.COLORS[j]) if j<4 else Color("c1fa87")
		draw_line(Vector2(1610,1140+34*j),Vector2(1650,1140+34*j),c,4)
		label(["Patroli   •   markas – pos","Elysia   •   gereja – klinik","Scarlett   •   markas – pandai besi","Selene   •   toko – gazebo","Pasokan   •   jalur alternatif"][j],1660,1147+34*j,19)
	label("▲  Akses selatan      +  Ekspansi",1610,1347,21,GOLD)
	label("Jalan utama  %d tile"%(7 if v==2 else 6),1610,1390,21)
	label("Jalan sekunder  3–4 tile",1610,1423,21)
	label("●  24 titik aktivitas   /   3 heroine",1610,1456,21,Color("deffab"))
	label("1–3    Alternatif         Tab    Skala pemain         R    Rute         Q / E    Lokasi",40,1513,23,DIM)
	draw_line(Vector2(1310,1505),Vector2(1502,1505),GOLD,5)
	label("32 tile",1520,1513,22,GOLD)

func detail(g):
	var lot = g.sites.values()[view.selected]
	var offset := get_viewport().canvas_transform.origin
	var entry := offset+Vector2(lot.entry)*96
	for x in range(int(fmod(offset.x,96)),2048,96):
		draw_line(Vector2(x,0),Vector2(x,1536),Color("18232538"),2)
	for y in range(int(fmod(offset.y,96)),1536,96):
		draw_line(Vector2(0,y),Vector2(2048,y),Color("18232538"),2)
	draw_rect(Rect2(0,0,2048,147),INK)
	label("%02d    %s   /   %d × %d tile"%[view.selected+1,lot.title,lot.box.size.x,lot.box.size.y],53,64,37,PAPER,false,SERIF)
	label("Rencana fungsi    •    "+lot.use,53,112,26,DIM)
	label("Pintu    (%d, %d)"%[lot.entry.x,lot.entry.y],1510,86,30,GOLD)
	if entry.y>220 and entry.y<1360:
		badge("▼    Ambang 3 tile",entry+Vector2(48,-130))
	draw_rect(Rect2(0,1426,2048,110),INK)
	label("WASD   Jalan      Shift   Lari      Q / E   Lokasi      Tab   Denah",50,1494,26)
	label("Pemain  ≈ 41 px",1320,1494,25,GOLD)
	draw_line(Vector2(1660,1485),Vector2(1756,1485),GOLD,5)
	label("32 px",1780,1494,25)
