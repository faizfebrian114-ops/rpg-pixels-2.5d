extends Node2D

const ENEMY = preload("res://combat/Enemy.tscn")
const TREE = preload("res://village/environment/Tree.tscn")
const GATE = Vector2(176,528)
const SIZE = Vector2i(1536,960)
var nav := AStarGrid2D.new()
var returning := false
var rowan: Node
var foes := []
@onready var hero = $Depth/Hero
@onready var fx = $Feedback
@onready var hud = $UI/HUD

func _ready():
	hero.fx = fx
	fx.camera = hero.get_node("Camera2D")
	fx.camera.limit_right = SIZE.x
	fx.camera.limit_bottom = SIZE.y
	fx.camera.make_current()
	hud.hero = hero
	landscape()
	build_grid()
	summon("dummy",Vector2(438,482))
	summon("bone",Vector2(812,388))
	summon("wolf",Vector2(1216,627))

func summon(key: String, p: Vector2):
	var mob = ENEMY.instantiate()
	mob.position = p
	$Depth.add_child(mob)
	mob.setup(self,key)
	foes.append(mob)

func _process(_dt):
	hud.near_gate = hero.position.distance_to(GATE)<53
	hud.zone = "I    Pelataran" if hero.position.x<585 else "II   Barak tua" if hero.position.x<1020 else "III   Rimba serigala"

func _unhandled_key_input(event: InputEvent):
	if hud.near_gate and hero.stats.hp>0 and not returning and event.pressed and event.keycode==KEY_E:
		returning = true
		call_deferred("leave")

func leave():
	if not rowan:
		get_tree().change_scene_to_file("res://PlayableVillage.tscn")
		return
	rowan.get_node("Depth/Player").add_to_group("player")
	rowan.process_mode = Node.PROCESS_MODE_INHERIT
	rowan.show()
	rowan.get_node("Focus").show()
	rowan.get_node("Depth/Player/Camera2D").make_current()
	get_tree().current_scene = rowan
	queue_free()

func build_grid(bounds := SIZE):
	nav.region = Rect2i(Vector2i.ZERO,bounds/16)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	# All arena obstacles are axis-aligned; reserve clearance around their footprints.
	for collider in find_children("*","CollisionShape2D",true,false):
		if not collider.get_parent() is StaticBody2D: continue
		var box: Rect2 = collider.shape.get_rect().grow(12)
		box.position += collider.global_position
		for x in range(maxi(0,floori(box.position.x/16)),mini(nav.region.end.x,ceili(box.end.x/16))):
			for y in range(maxi(0,floori(box.position.y/16)),mini(nav.region.end.y,ceili(box.end.y/16))):
				if box.has_point(Vector2(x*16+8,y*16+8)): nav.set_point_solid(Vector2i(x,y))

func nearest(p: Vector2) -> Vector2i:
	var center := Vector2i(p/16)
	for radius in 4:
		for x in range(-radius,radius+1):
			for y in range(-radius,radius+1):
				var q := center+Vector2i(x,y)
				if nav.region.has_point(q) and not nav.is_point_solid(q): return q
	return center

func next_step(p: Vector2, target: Vector2) -> Vector2:
	var path := nav.get_id_path(nearest(p),nearest(target),true)
	if path.size()<2: return target
	return Vector2(path[1])*16+Vector2(8,8)

func prop(key: String, p: Vector2, width: int, height := 15):
	var s := VillageArt.draw_at($Depth,key,p)
	VillageArt.cast(s)
	if width: VillageArt.block(self,p-Vector2(0,height/2.0),Vector2(width,height))

func landscape():
	for key in ["meadow","shade"]:
		var tile := VillageArt.draw_at(self,"ground/"+key,Vector2.ZERO,-6 if key=="meadow" else 3)
		tile.centered = false
		tile.offset = Vector2.ZERO
		tile.region_enabled = true
		tile.region_rect = Rect2(Vector2.ZERO,SIZE)
		tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for x in [0,1536]: VillageArt.block(self,Vector2(x,480),Vector2(64,960))
	for y in [0,960]: VillageArt.block(self,Vector2(768,y),Vector2(1536,96))
	var trail: Array[Vector2i] = []
	var road := Curve2D.new()
	for p in [Vector2(0,552),GATE,Vector2(374,520),Vector2(556,445),Vector2(768,483),Vector2(945,450),Vector2(1120,592),Vector2(1270,610),Vector2(1536,548)]:
		road.add_point(p)
	var rng := RandomNumberGenerator.new()
	rng.seed = 613
	for x in 48:
		for y in 30:
			var p := Vector2(32*x+16,32*y+16)
			if p.distance_to(road.get_closest_point(p))<rng.randf_range(36,56) or p.distance_to(Vector2(808,395))<87:
				trail.append(Vector2i(x,y))
			elif rng.randf()<0.25:
				var key = ["flora/fern","legacy/vegetation/flowers","legacy/vegetation/tall_grass"][rng.randi()%3]
				VillageArt.draw_at($Depth,key,p,-2).material = VillageArt.WIND
	$Path.set_cells_terrain_connect(trail,0,0,false)
	prop("flora/arch",GATE,0)
	for x in [-44,44]:
		VillageArt.block(self,GATE+Vector2(x,-16),Vector2(30,32))
		prop("lamp",GATE+Vector2(x*1.65,16),11)
		VillageArt.light(self,GATE+Vector2(x*1.65,-26))
	for x in [350,411,472]:
		prop("legacy/props/fence",Vector2(x,406),61,10)
	prop("weapons",Vector2(332,424),46)
	prop("legacy/props/barrel",Vector2(491,419),20)
	prop("banner",Vector2(387,423),0)
	for x in [675,736]: prop("legacy/props/fence",Vector2(x,434),61,12)
	prop("legacy/props/rocks",Vector2(897,391),46,24)
	prop("legacy/props/log",Vector2(811,536),49)
	prop("flora/stump",Vector2(1148,695),28)
	prop("legacy/props/rocks",Vector2(1282,534),49,24)
	for p in [Vector2(1021,511),Vector2(1110,460),Vector2(1325,742),Vector2(580,335),Vector2(667,589),Vector2(875,305)]:
		var bush := VillageArt.draw_at($Depth,"legacy/vegetation/bush",p,-2)
		VillageArt.cast(bush)
		VillageArt.draw_at($Depth,"flora/fern",p+Vector2(24,4),-2).material = VillageArt.WIND
		VillageArt.draw_at($Depth,"legacy/vegetation/flowers",p+Vector2(-23,6),-2).material = VillageArt.WIND
	for i in 245:
		var pos := Vector2(rng.randi_range(24,1510),rng.randi_range(55,942))
		if pos.y>310 and pos.y<790: continue
		var tree = TREE.instantiate()
		tree.position = pos
		$Depth.add_child(tree)
		tree.plant(["oak","maple","birch","spruce","willow"][rng.randi()%5])
