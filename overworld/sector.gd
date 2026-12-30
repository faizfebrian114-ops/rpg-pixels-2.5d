extends Node2D
const TREE = preload("res://village/environment/Tree.tscn")
const WATER = preload("res://overworld/art/water.png")
const Atlas = preload("res://overworld/atlas.gd")
var world
var atlas
var id: Vector2i
var row := -1
var next_lot := 0
var rng := RandomNumberGenerator.new()
var chests := {}

func setup(scene,index: Vector2i):
	world = scene
	atlas = world.atlas
	id = index
	rng.seed = 1009*id.x+7127*id.y+512
	y_sort_enabled = true

func block(p: Vector2,size: Vector2):
	VillageArt.block(self,p,size)
	world.mark(p,size)

func place(key: String,p: Vector2,width: int,height: int):
	if key=="gate":
		var ruins = preload("res://dungeon/ruins.gd").new()
		add_child(ruins)
		ruins.install(world,p)
		return
	var sprite := Sprite2D.new()
	if key=="chest":
		chests[p] = sprite
		sprite.texture = VillageArt.texture("opened" if world.opened_at.has(p) else "legacy/props/chest")
	elif key in ["bridge","cliff","tower","cart","rune","lodge","tent","fire","flag","column","gate"]:
		sprite.texture = world.textures[key]
	else: sprite.texture = VillageArt.texture(key)
	sprite.position = p
	add_child(sprite)
	if key=="bridge":
		sprite.z_index = -2
		for side in [-1,1]: block(p+Vector2(0,side*43),Vector2(193,11))
	else:
		sprite.offset.y = -sprite.texture.get_height()/2.0
		VillageArt.cast(sprite)
		if width: block(p-Vector2(0,height*0.5),Vector2(width,height))
		if key in ["fire","lamp"]: VillageArt.light(self,p-Vector2(0,18),0.58)

func river_band(y: int):
	var x := Atlas.river(y+8)
	if floori(x/1024)!=id.x: return
	# Each strip is owned by its center, including at a sector seam.
	for j in range(0,16,4):
		var line := Sprite2D.new()
		var v := (y+j)%448
		line.texture = WATER
		line.region_enabled = true
		line.region_rect = Rect2(0,v if v<224 else 444-v,128,4)
		line.flip_v = v>=224
		line.position = Vector2(Atlas.river(y+j+2),y+j+2)
		line.z_index = -3
		add_child(line)
	for p in atlas.bridges:
		if absf(y+8-p.y)<40: return
	block(Vector2(x,y+8),Vector2(105,16))

func build_row():
	if row==-1:
		var lots: Array = atlas.lots.get(id,[])
		for j in 3:
			if next_lot>=lots.size(): break
			var lot = lots[next_lot]
			place(lot[0],lot[1],lot[2],lot[3])
			next_lot += 1
		if next_lot<lots.size(): return
		row = 0
		return
	var y := id.y*1024+row*32
	if y<12800:
		if id.x in [5,6]:
			river_band(y)
			river_band(y+16)
		for col in 32:
			var tile := id*32+Vector2i(col,row)
			if tile.x>=400 or (tile.x<100 and tile.y<100): continue
			var p := Vector2(tile*32)+Vector2(rng.randi_range(3,29),rng.randi_range(3,29))
			if absf(p.x-Atlas.river(p.y))<82 or atlas.special.has(tile) or atlas.roads.has(tile): continue
			var zone := Atlas.region(p)
			var cover: float = atlas.density.get_noise_2dv(p)
			var rate: float = [0,0.023,0.092,0.143,0.052,0.041][zone]+cover*0.16
			var roll := rng.randf()
			if roll<0.003 and col>2 and col<29 and zone!=1:
				var clear := true
				for k in range(-3,4):
					var q := tile+Vector2i(k,0)
					if atlas.roads.has(q) or atlas.special.has(q): clear = false
				if clear and absf(p.x-Atlas.river(p.y))>175: place("cliff",p,162,49)
			elif roll<rate and not world.near_road(tile):
				var tree = TREE.instantiate()
				tree.position = p
				add_child(tree)
				var species := ["oak","maple","birch","willow","spruce","oak"] if zone!=3 else ["spruce","oak","willow","spruce"]
				tree.plant(species[rng.randi()%species.size()])
				world.mark(p-Vector2(0,8),Vector2(22,16))
			elif roll>0.984 and not world.near_road(tile):
				place("legacy/props/rocks" if rng.randf()<0.55 else "flora/stump",p,29,14)
			elif roll>0.78:
				var herb = ["flora/fern","legacy/vegetation/tall_grass","legacy/vegetation/flowers","legacy/vegetation/bush","legacy/vegetation/poppies"][rng.randi()%5]
				VillageArt.draw_at(self,herb,p,-2).material = VillageArt.WIND
	row += 1
