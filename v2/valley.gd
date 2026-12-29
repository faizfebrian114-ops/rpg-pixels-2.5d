extends Node2D

const SIZE = Vector2(2560,1664)
const HOMES = [Vector2(880,800),Vector2(1392,688),Vector2(560,1200),Vector2(1232,1392)]
const TREES = ["oak","birch","spruce","orchard","willow","maple"]
const V1 = "res://assets/environment/"
const PROP = V1+"props/"
const HERB = V1+"vegetation/"
const WOOD = "res://v2/flora/"
var paths := {}
var occupied: Array[Rect2] = []
var covers := {}
var roof_shadows := {}
var foot_shadow: Sprite2D
@onready var hero = $Depth/Ranger

func picture(parent: Node, file: String, foot: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load(file+".png")
	s.offset.y = -s.texture.get_height()/2.0
	s.position = foot
	parent.add_child(s)
	return s

func blanket(file: String, layer: int):
	var s := picture(self,"res://v2/ground/"+file,Vector2.ZERO)
	s.centered = false
	s.offset = Vector2.ZERO
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO,SIZE)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.z_index = layer

func obstacle(p: Vector2, size: Vector2):
	var body := StaticBody2D.new()
	body.position = p
	var hit := CollisionShape2D.new()
	hit.shape = RectangleShape2D.new()
	hit.shape.size = size
	body.add_child(hit)
	add_child(body)

func shadow(s: Sprite2D):
	var shade := Sprite2D.new()
	shade.texture = s.texture
	shade.offset = s.offset
	shade.modulate = Color(0.055,0.08,0.13,0.46)
	shade.z_index = -1
	add_child(shade)
	shade.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),s.position+Vector2(3,3))

	return shade

func prop(file: String,p: Vector2,w := 0):
	var s := picture($Depth,file,p)
	shadow(s)
	if w:
		obstacle(p-Vector2(0,6),Vector2(w,13))
		occupied.append(Rect2(p-Vector2(w/2.0+20,38),Vector2(w+40,60)))
	return s

func house(p: Vector2, kind: String):
	var file := "res://v2/buildings/"+kind+"_"
	occupied.append(Rect2(p-Vector2(150,166),Vector2(300,245)))
	for part in ["inside","walls"]:
		picture($Depth,file+part,p-Vector2(0,25)).z_index = -1
	picture($Depth,file+"front",p)
	var roof := picture($Depth,file+"roof",p)
	roof.offset.y -= 24
	roof_shadows[roof] = shadow(roof)
	if kind == "stone":
		glow(p+Vector2(0,-105))
	covers[roof] = Rect2(p-Vector2(112,165),Vector2(224,178))
	obstacle(p-Vector2(0,134),Vector2(224,52))
	for side in [-1,1]:
		obstacle(p+Vector2(104*side,-80),Vector2(16,160))
		obstacle(p+Vector2(64*side,-12),Vector2(96,24))
	if kind == "timber":
		obstacle(p+Vector2(-78,-87),Vector2(42,53))
		obstacle(p+Vector2(-69,-36),Vector2(44,22))
	else:
		obstacle(p+Vector2(72,-73),Vector2(46,69))
		obstacle(p+Vector2(0,-102),Vector2(60,20))

func route(points: Array, width: float, cells: Dictionary):
	for i in range(1,points.size()):
		var a: Vector2 = points[i-1]
		var b: Vector2 = points[i]
		for j in range(ceili(a.distance_to(b))+1):
			var c := a.move_toward(b,j)
			for x in range(-2,3):
				for y in range(-2,3):
					var q := Vector2i(c.round())+Vector2i(x,y)
					if Vector2(q).distance_to(c) <= width:
						cells[q] = true

func roads():
	route([Vector2(0,20),Vector2(11,23),Vector2(17,30),Vector2(26,29),Vector2(31,27),Vector2(39,29),Vector2(46,27),Vector2(55,30),Vector2(64,26),Vector2(79,29)],1.28,paths)
	route([Vector2(17,37),Vector2(19,33),Vector2(17,30)],0.95,paths)
	route([Vector2(27,25),Vector2(27,28)],1,paths)
	route([Vector2(43,21),Vector2(42,24),Vector2(39,29),Vector2(32,36),Vector2(32,44),Vector2(38,44),Vector2(36,51)],1.1,paths)
	route([Vector2(55,30),Vector2(56,21),Vector2(52,12),Vector2(58,0)],0.95,paths)
	var stones := {}
	route([Vector2(27,25),Vector2(27,28),Vector2(29,28),Vector2(32,27)],0.85,stones)
	route([Vector2(43,21),Vector2(42,24),Vector2(41,26)],0.84,stones)
	var dirt: Array[Vector2i] = []
	var paving: Array[Vector2i] = []
	dirt.assign(paths.keys())
	paving.assign(stones.keys())
	$Dust.set_cells_terrain_connect(dirt,0,0,false)
	$Paving.set_cells_terrain_connect(paving,1,0,false)

func free_spot(p: Vector2) -> bool:
	if paths.has(Vector2i(p/32)):
		return false
	for area in occupied:
		if area.has_point(p):
			return false
	return true

func _ready():
	seed(194)
	blanket("meadow",-3)
	$Dust.z_index = -2
	$Paving.z_index = -2
	roads()
	for i in HOMES.size():
		house(HOMES[i],["timber","stone"][i%2])
	prop(PROP+"well",Vector2(1130,824),46)
	prop(PROP+"barrel",Vector2(968,815),20)
	prop(PROP+"crate",Vector2(792,812),26)
	prop(PROP+"log",Vector2(1220,792),50)
	for p in [Vector2(743,838),Vector2(680,838),Vector2(1185,1038),Vector2(1248,1038)]:
		prop(PROP+"fence",p,61)
	for pair in [["orchard",736,788],["birch",1042,761],["maple",1273,844],["oak",782,1112],["willow",1140,1126]]:
		prop(WOOD+pair[0],Vector2(pair[1],pair[2]),22)
	prop(WOOD+"arch",Vector2(1776,962))
	for x in [1733,1819]:
		obstacle(Vector2(x,946),35*Vector2.ONE)
	occupied.append(Rect2(1696,820,160,160))
	for i in 760:
		var p := Vector2(randi()%2560,randi()%1664)
		if not free_spot(p) or Vector2(1776,1000).distance_to(p)<128 or (p.x<1500 and p.x>390 and p.y>460 and randf()<0.82):
			continue
		if p.distance_to(Vector2(1392,694)) < 195 or p.distance_to(Vector2(1110,812)) < 108:
			continue
		var tree = TREES.pick_random() if p.x<1500 else ["spruce","oak","birch","spruce","willow"].pick_random()
		var crown: Sprite2D = prop(WOOD+tree,p,22)
		crown.modulate = Color.WHITE*randf_range(0.81,1.02)
		crown.modulate.a = 1
		covers[crown] = Rect2(p-Vector2(42,94),Vector2(84,95))
	for i in 940:
		var center := Vector2(randi()%2560,randi()%1664)
		var file = [HERB+"flowers",HERB+"tall_grass",WOOD+"fern",HERB+"poppies",WOOD+"fern",HERB+"bush"].pick_random()
		for j in randi_range(1,4):
			var p := center+Vector2(randi_range(-26,26),randi_range(-15,15))
			if free_spot(p):
				picture($Depth,file,p)
	for i in 100:
		var p := Vector2(randi()%2560,randi()%1664)
		if free_spot(p):
			prop([WOOD+"stump",PROP+"rocks"].pick_random(),p,28)
	blanket("shade",2)
	for patch in [Vector2(820,809),Vector2(933,813),Vector2(1067,822),Vector2(1164,824),Vector2(747,865),Vector2(994,988),Vector2(1709,960),Vector2(1843,970)]:
		for j in 4:
			var herb = [WOOD+"fern", HERB+"flowers", HERB+"poppies", HERB+"tall_grass"][j]
			picture($Depth,herb,patch+Vector2(j*9-14,(j*13)%10))
	foot_shadow = shadow(hero.get_node("Body"))
	foot_shadow.hframes = 8
	foot_shadow.offset = Vector2(0,-24)

func glow(p: Vector2):
	var light := PointLight2D.new()
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.colors = PackedColorArray([Color.WHITE,Color.TRANSPARENT])
	ramp.fill = GradientTexture2D.FILL_RADIAL
	ramp.fill_from = Vector2(0.5,0.5)
	ramp.fill_to = Vector2(0.5,1)
	light.texture = ramp
	light.texture_scale = 2.0
	light.color = Color("ff9d48")
	light.energy = 0.62
	light.position = p
	add_child(light)


func _process(delta):
	foot_shadow.frame = hero.get_node("Body").frame
	foot_shadow.position = hero.position
	for sprite in covers:
		var inside = covers[sprite].has_point(hero.position)
		var alpha := 0.0 if roof_shadows.has(sprite) else 0.35
		sprite.modulate.a = move_toward(sprite.modulate.a,alpha if inside else 1.0,delta*6)
		if roof_shadows.has(sprite):
			roof_shadows[sprite].modulate.a = sprite.modulate.a * 0.46
