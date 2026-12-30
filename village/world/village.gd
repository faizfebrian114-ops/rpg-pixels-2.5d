extends Node2D

const HOUSE = preload("res://village/buildings/House.tscn")
const TREE = preload("res://village/environment/Tree.tscn")
const ITEM = preload("res://village/interaction/Interactive.tscn")
const CHEST = preload("res://village/interaction/Chest.tscn")
const PROP = "legacy/props/"
const HERB = "legacy/vegetation/"
const LOTS = [
	[43,44,"guild","Guild Petualang"],[56,41,"inn","Tavern Lentera"],
	[32,50,"smith","Pandai Besi & Senjata"],[51,55,"shop","Toko Serba Ada"],
	[24,37,"home","Rumah Nara"],[65,51,"home","Rumah Karsa"],
	[35,63,"home","Rumah Tani"],[59,70,"home","Rumah Rami"],[76,33,"home","Pondok Rimba"]]
var reserved: Array[Rect2] = []
var homes := []
var exclusions: Array[Rect2] = []
var rng := RandomNumberGenerator.new()
@onready var depth := $Depth

func prop(key: String, pos: Vector2, width: int, height := 14):
	var s := VillageArt.draw_at(depth,key,pos)
	VillageArt.cast(s)
	if width:
		VillageArt.block(self,pos-Vector2(0,height/2.0),Vector2(width,height))
		reserved.append(Rect2(pos-Vector2(width/2.0+22,50),Vector2(width+44,85)))
	return s

func interact(key: String, pos: Vector2, title: String, response: String, size := Vector2(16,10)):
	var item = ITEM.instantiate()
	item.position = pos
	depth.add_child(item)
	item.setup(key,title,response,size)
	reserved.append(Rect2(pos-Vector2(54,60),Vector2(108,120)))
	return item

func plant(species: String, p: Vector2):
	var tree = TREE.instantiate()
	depth.add_child(tree)
	tree.position = p
	tree.plant(species)
	reserved.append(Rect2(p-Vector2(38,37),Vector2(76,74)))
	return tree

func lots():
	return LOTS

func village():
	for lot in lots():
		var p := Vector2(lot[0]*32+16,lot[1]*32)
		var house
		match lot[2]:
			"church","guard","alchemy": house = preload("res://village/buildings/studio.gd").new()
			"raid": house = preload("res://village/buildings/hall.gd").new()
			_: house = HOUSE.instantiate()
		house.position = p
		depth.add_child(house)
		house.build(lot[2],lot[3])
		homes.append(house)
		if lot[2] in ["guard","alchemy"]: exclusions.append(Rect2(p+Vector2(-220,-270),Vector2(440,415)))
		if lot[2]=="church": exclusions.append(Rect2(p+Vector2(-285,-630),Vector2(480,680)))
		if lot[2]=="raid": exclusions.append(Rect2(p+Vector2(-298,-423),Vector2(596,470)))
		reserved.append(Rect2(p-Vector2(154,185),Vector2(308,265)))
		for side in [-1,1]:
			for j in 3:
				var flower = VillageArt.draw_at(depth,["flora/fern",HERB+"flowers",HERB+"poppies"][j],p+Vector2(side*(36+12*j),10+j*3))
				if lot[2] in ["guard","alchemy","church"]: house.flowers.append(flower)
		if lot[2]=="home":
			prop(PROP+"barrel",p+Vector2(85,18),20)
	# Square and traders
	interact(PROP+"well",Vector2(1530,1464),"Sumur Rowan","Airnya jernih dan sejuk.",Vector2(51,30))
	interact("board",Vector2(1301,1490),"Baca papan desa","Rowan  ·  Barat: pandai besi    Timur laut: tavern & hutan    Selatan: ladang",Vector2(51,10))
	interact("guard",Vector2(1457,1436),"Bicara · Jaga","Cari panji rusa biru untuk masuk Guild Petualang.")
	interact("host",Vector2(1860,1345),"Bicara · Ina","Masuklah. Perapian masih hangat.")
	interact("smith",Vector2(967,1634),"Bicara · Bara","Tungku sudah panas. Rak senjata ada di dalam.")
	interact("merchant",Vector2(1694,1796),"Bicara · Sari","Kubis dari ladang barat baru datang pagi ini.")
	interact("board",Vector2(2290,1544),"Baca penunjuk","Hutan di timur. Cari celah di utara gerbang batu.",Vector2(48,10))
	interact("board",Vector2(1508,3100),"Jalan ke pesisir","Perbatasan selatan · Wilayah pesisir belum dibuka.",Vector2(48,10))
	prop("kiln",Vector2(890,1607),66,42)
	VillageArt.light(self,Vector2(889,1570))
	prop("anvil",Vector2(924,1642),28)
	prop("weapons",Vector2(1104,1618),48)
	prop("stall",Vector2(1496,1770),72,34)
	prop(PROP+"crate",Vector2(1550,1783),28,22)
	prop("bar",Vector2(1682,1340),62,25)
	prop(PROP+"barrel",Vector2(1901,1326),22)
	prop(PROP+"barrel",Vector2(1925,1335),22)
	prop(PROP+"crate",Vector2(1590,1450),29,24)
	prop("stall",Vector2(1648,1448),72,32)
	for p in [Vector2(1344,1435),Vector2(1616,1618),Vector2(1762,1330),Vector2(1580,1784),Vector2(1001,1624)]:
		prop("lamp",p,10,9)
		VillageArt.light(self,p-Vector2(0,42),0.38)
	var maple = plant("maple",Vector2(1220,1448))
	if not exclusions.is_empty(): maple.position = Vector2(1094,1448)
	plant("orchard",Vector2(1515,1639))
	var birch = plant("birch",Vector2(1557,1373))
	if not exclusions.is_empty(): birch.position = Vector2(1711,1404)
	for i in 3:
		prop(PROP+"fence",Vector2(1220+62*i,1655),61,8)
	# Forest gateway and a narrow, unpaved spur to the old cache.
	prop("flora/arch",Vector2(2448,1615),0)
	for side in [-1,1]:
		VillageArt.block(self,Vector2(2448+44*side,1599),Vector2(34,34))
		plant("spruce",Vector2(2448+side*103,1552))
	reserved.append(Rect2(2324,1432,240,245))
	reserved.append(Rect2(2450,1310,95,210))
	reserved.append(Rect2(2450,1250,206,123))
	var chest = CHEST.instantiate()
	chest.position = Vector2(2590,1310)
	depth.add_child(chest)
	prop("flora/stump",Vector2(2533,1351),27)
	plant("willow",Vector2(2639,1416))

func farm():
	reserved.append(Rect2(628,1840,340,440))
	for row in 7:
		for col in 10:
			var foot := Vector2(650+col*30,1910+row*36)
			VillageArt.draw_at(depth,"legacy/terrain/soil",foot,-3)
			var crop := VillageArt.draw_at(depth,"wheat" if row<4 else "cabbage",foot+Vector2(rng.randi_range(-3,3),-4))
			crop.material = VillageArt.WIND
	for i in 5:
		prop(PROP+"fence",Vector2(663+i*62,1869),61,8)
		if i!=3:
			prop(PROP+"fence",Vector2(663+i*62,2160),61,8)
	for j in 2:
		for i in 4:
			plant("orchard",Vector2(655+i*93,2260+j*91+rng.randi_range(-10,10)))

func free_spot(p: Vector2) -> bool:
	if $Terrain.paths.has(Vector2i(p/32)):
		return false
	for area in reserved:
		if area.has_point(p):
			return false
	return true

# Preserve the seed sequence and the original reservations even for culled
# props. Otherwise enlarging a building moves trees across the entire village.
func excluded(p:Vector2) -> bool:
	for box in exclusions:
		if box.has_point(p): return true
	return false

func scatter():
	for i in 1950:
		var p := Vector2(rng.randi()%3200,rng.randi()%3200)
		var forest := p.x>2180 or p.y<920 or p.x<460 or p.y>2510
		if not forest and rng.randf()<0.77:
			continue
		if free_spot(p):
			var trees := ["spruce","oak","spruce","birch","willow"] if forest else ["oak","orchard","birch","willow","maple"]
			var species = trees[rng.randi()%trees.size()]
			if excluded(p):
				reserved.append(Rect2(p-Vector2(38,37),Vector2(76,74)))
			else:
				plant(species,p)
	for i in 215:
		var p := Vector2(rng.randi()%3200,rng.randi()%3200)
		if free_spot(p):
			var width = 28 if i%3==0 else 42
			if excluded(p):
				reserved.append(Rect2(p-Vector2(width/2.0+22,50),Vector2(width+44,85)))
			else:
				prop(["flora/stump",PROP+"log",PROP+"rocks"][i%3],p,width)
	for i in 2550:
		var p := Vector2(rng.randi()%3200,rng.randi()%3200)
		if free_spot(p):
			var key = [HERB+"poppies",HERB+"flowers","flora/fern",HERB+"tall_grass",HERB+"bush","flora/fern"][i%6]
			for j in rng.randi_range(1,3):
				var foot := p+Vector2(j*12,j*4)
				if not excluded(foot) and not $Terrain.paths.has(Vector2i(foot/32)):
					VillageArt.draw_at(depth,key,foot).material = VillageArt.WIND

func _ready():
	rng.seed = 319
	VillageArt.block(self,Vector2(1600,0),Vector2(3200,72))
	VillageArt.block(self,Vector2(1600,3200),Vector2(3200,6))
	for x in [0,3200]:
		VillageArt.block(self,Vector2(x,1600),Vector2(8,3200))
	village()
	farm()
	scatter()
