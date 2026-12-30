extends Node2D
const Atlas = preload("res://overworld/atlas.gd")
const GOLD = Color("e2bf7b")
const ORIGIN = Vector2(27,26)
const SCALE = 0.83
var world

func label(p: Vector2,s: String,color := GOLD,px := 12):
	draw_string_outline(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color("151911"))
	draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,color)

func _draw():
	draw_rect(Rect2(0,0,640,384),Color("101914fb"))
	draw_rect(Rect2(18,17,350,350),GOLD,false,1)
	var colors := [Color("62502e"),Color("616237"),Color("364f3b"),Color("203c36"),Color("56372a"),Color("4c5051")]
	for y in range(0,400,5):
		for x in range(0,400,5):
			var color: Color = colors[Atlas.region(Vector2(x,y)*32)]
			draw_rect(Rect2(ORIGIN+Vector2(x,y)*SCALE,Vector2(5,5)),color)
	for road in Atlas.ROADS:
		var points := PackedVector2Array()
		for t in road: points.append(ORIGIN+Atlas.center(t)*SCALE/32)
		draw_polyline(points,Color("c5ab75"),1.15)
	for tile in world.get_node("Depth/Rowan/Terrain").paths:
		draw_rect(Rect2(ORIGIN+Vector2(tile)*SCALE,Vector2.ONE),Color("d6c191"))
	var water := PackedVector2Array()
	for y in 401: water.append(ORIGIN+Vector2(Atlas.river(y*32)/32,y)*SCALE)
	draw_polyline(water,Color("5dabb9"),4)
	for p in world.atlas.bridges:
		draw_rect(Rect2(ORIGIN+p*SCALE/32-Vector2(5,1),Vector2(10,3)),GOLD)
	for i in 6:
		var t: Vector2 = [Vector2(46,48),Vector2(114,45),Vector2(89,205),Vector2(244,175),Vector2(335,272),Vector2(353,51)][i]
		var p := ORIGIN+t*SCALE
		draw_circle(p,7,Color("1d201a"))
		label(p+Vector2(-3,4),str(i+1),GOLD,10)
		label(Vector2(395,113+i*25),str(i+1)+"    "+Atlas.NAMES[i],Color.WHITE if world.region_id==i else GOLD)
	label(Vector2(395,56),"ROWAN",GOLD,23)
	label(Vector2(395,75),"PETA WILAYAH    /    UTARA ↑",Color("b5c7bc"),11)
	var pos: Vector2 = world.hero.position/32
	var pin := ORIGIN+pos*SCALE
	draw_circle(pin,6,Color.BLACK)
	draw_circle(pin,4,Color("60ffee"))
	draw_circle(pin,9,Color.WHITE,false,1)
	label(Vector2(395,322),"●  Kamu   ·   %d, %d"%[pos.x,pos.y],Color("60ffee"))
	label(Vector2(395,348),"M   Tutup peta",Color.WHITE)
	if world.west_limit()<0:
		label(Vector2(395,264),"Rowan V3 · seberangi sungai ke barat",GOLD,11)
		return
	for person in preload("res://dialogue/catalog.gd").PEOPLE.values():
		var lot = world.get_node("Depth/Rowan").LOTS[person.lot]
		var marker = ORIGIN + Vector2(lot[0],lot[1])*SCALE
		draw_circle(marker,2.5,Color("ffacdd"))
		label(Vector2(395,263+person.art*18),"%s · %s (%d,%d)"%[person.name,person.place,lot[0],lot[1]],Color("ffcfdf"),11)
