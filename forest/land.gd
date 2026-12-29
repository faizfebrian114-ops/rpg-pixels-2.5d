extends RefCounted
const TREE = preload("res://village/environment/Tree.tscn")
var w
var rng := RandomNumberGenerator.new()
var paths := []
var tiles: Array[Vector2i] = []
var reserved := []

func route(points: Array,width: int):
	var curve := Curve2D.new()
	for p in points: curve.add_point(p)
	paths.append(curve)
	for x in 72:
		for y in 45:
			var pos := Vector2(16+x*32,16+y*32)
			if pos.distance_to(curve.get_closest_point(pos))<width+rng.randf_range(-12,12):
				tiles.append(Vector2i(x,y))

func prop(key: String,x: int,y: int,width: int,height := 16):
	var p := Vector2(x,y)
	reserved.append(p)
	if key.begins_with("@"):
		var s := Sprite2D.new()
		s.texture = load("res://forest/art/"+key.substr(1)+".png")
		w.get_node("Depth").add_child(s)
		s.position = p
		s.offset.y = -s.texture.get_height()*0.5
		VillageArt.cast(s)
		VillageArt.block(w,p-Vector2(0,height*0.5),Vector2(width,height))
		if key=="@fire": VillageArt.light(w,p-Vector2(0,16),0.9)
		return s
	w.prop(key,p,width,height)

func clear(p: Vector2) -> bool:
	for path in paths:
		if p.distance_to(path.get_closest_point(p))<99: return true
	for zone in w.zones:
		if p.distance_to(zone.center)<160: return true
	for r in reserved:
		if p.distance_to(r)<79: return true
	return false

func build(scene):
	w = scene
	rng.seed = 5277
	for key in ["meadow","shade"]:
		var ground := VillageArt.draw_at(w,"ground/"+key,Vector2.ZERO,-6 if key=="meadow" else 3)
		ground.centered = false
		ground.offset = Vector2.ZERO
		ground.region_enabled = true
		ground.region_rect = Rect2(Vector2.ZERO,w.BOUNDS)
		ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for x in [0,2304]: VillageArt.block(w,Vector2(x,720),Vector2(64,1440))
	for y in [0,1440]: VillageArt.block(w,Vector2(1152,y),Vector2(2304,80))
	route([Vector2(0,528),Vector2(350,528),Vector2(520,470),Vector2(735,536),Vector2(970,664),Vector2(1190,690),Vector2(1330,816),Vector2(1530,930),Vector2(1730,952),Vector2(1930,1110),Vector2(2110,1050)],50)
	route([Vector2(1190,690),Vector2(1370,638),Vector2(1460,504),Vector2(1640,410),Vector2(1900,382),Vector2(2032,270)],43)
	route([Vector2(536,477),Vector2(610,331),Vector2(784,293)],21)
	w.get_node("Path").set_cells_terrain_connect(tiles,0,0,false)
	prop("flora/arch",176,528,0)
	for x in [132,220]: VillageArt.block(w,Vector2(x,512),Vector2(28,32))
	prop("lamp",256,558,12)
	prop("board",423,453,24)
	prop("legacy/props/log",608,616,54)
	prop("flora/stump",784,419,24)
	prop("legacy/props/rocks",1030,553,54)
	prop("legacy/props/log",1184,808,59)
	prop("board",1280,656,20)
	prop("@tent",1505,820,92,46)
	prop("@tent",1640,855,93,47)
	prop("@fire",1610,995,28)
	prop("legacy/props/crate",1423,853,28)
	prop("legacy/props/barrel",1401,861,20)
	prop("@lodge",1960,999,116,65)
	prop("@flag",1874,996,19)
	prop("@fire",2010,1162,31)
	prop("weapons",2068,1007,48)
	for x in [1830,1891,1952]: prop("legacy/props/fence",x,1225,60,10)
	prop("@gate",2032,270,132,40)
	for p in [Vector2(1530,349),Vector2(1660,312),Vector2(1722,485),Vector2(1868,278),Vector2(1917,466),Vector2(2129,352)]:
		prop("@column",p.x,p.y,38,20)
		prop("legacy/props/rocks",p.x-27,p.y+6,35)
	w.chest = VillageArt.draw_at(w.get_node("Depth"),"legacy/props/chest",w.CHEST)
	VillageArt.cast(w.chest)
	VillageArt.block(w,w.CHEST-Vector2(0,7),Vector2(30,14))
	for i in 1420:
		var p := Vector2(rng.randi_range(24,2280),rng.randi_range(46,1430))
		if clear(p): continue
		var tree = TREE.instantiate()
		w.get_node("Depth").add_child(tree)
		tree.position = p
		tree.plant(["oak","birch","willow","maple","spruce","spruce"][rng.randi()%6])
	for i in 1550:
		var p := Vector2(rng.randi_range(24,2280),rng.randi_range(46,1430))
		if Vector2i(p/32) in tiles: continue
		var key = ["flora/fern","legacy/vegetation/tall_grass","legacy/vegetation/bush","legacy/vegetation/flowers"][rng.randi()%4]
		VillageArt.draw_at(w.get_node("Depth"),key,p,-2).material = VillageArt.WIND
