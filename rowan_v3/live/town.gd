extends "res://village/world/village.gd"
const Land = preload("land.gd")
const Plan = preload("../plan.gd")
const Service = preload("service.gd")
const LEGACY = ["guild","inn","forge","store","church","watch","lab","house1","house2"]
const KINDS = {"guild":"raid","inn":"inn","forge":"smith","store":"shop","church":"church","watch":"guard","lab":"alchemy","hall":"guild","clinic":"clinic","depot":"shop","workshop":"smith","post":"guild","player":"home"}
const ROOFS = ["f5c1a7","a9bcc7","dbc195","aed3ba","f1dacf","c6a8ad"]
var counters := {}
var staff := {}
var buildings := {}
@onready var land = $Terrain
@onready var grid = $Terrain.grid

func entry(id:String) -> Vector2:
	return Land.center(grid.sites[id].entry)-Vector2(0,16)

func district(p:Vector2) -> String:
	var cell := Vector2i((p+Vector2(8192,0))/32)
	for d in Plan.DISTRICTS:
		if grid.zone(d[4],d[5],d[6],d[7]).has_point(cell): return d[1]
	return "Desa Rowan"

func _ready():
	rng.seed = 31109
	for id in grid.sites:
		if id not in ["stable","pier","market","gazebo"]: building(id)
	for id in LEGACY: homes.append(buildings[id])
	plaza()
	market()
	garden()
	preload("res://rowan_v3/live/residents.gd").populate(self)
	landscape()

func building(id:String):
	var p := entry(id)
	var kind:String = KINDS.get(id,"home")
	var house
	match kind:
		"church","guard","alchemy": house = preload("res://village/buildings/studio.gd").new()
		"raid": house = preload("res://village/buildings/hall.gd").new()
		_: house = HOUSE.instantiate()
	house.name = id
	house.position = p
	depth.add_child(house)
	house.build(kind,grid.sites[id].title)
	buildings[id]=house
	var desk=preload("res://daily/counter.gd")
	if desk.LABELS.has(id):
		var counter=desk.new()
		depth.add_child(counter)
		counter.position=p+Vector2(47,28)
		counter.install(id)
		counters[id]=counter
	if kind in ["home","shop","guild","smith","inn","clinic"]:
		house.roof.self_modulate = Color(ROOFS[grid.sites.keys().find(id)%6])
		VillageArt.light(house,Vector2(60,-64),0.32)
	for side in [-1,1]:
		for j in 4:
			var f = VillageArt.draw_at(depth,["flora/fern",HERB+"flowers",HERB+"poppies",HERB+"bush"][j],p+Vector2(side*(53+17*j),10+j*3))
			if kind in ["guard","alchemy","church"]: house.flowers.append(f)
	prop("lamp",p+Vector2(-114,42),10,8)
	VillageArt.light(self,p+Vector2(-114,-3),0.42)
	if kind=="home":
		prop(PROP+"barrel",p+Vector2(97,38),22)
		for side in [-1,1]:
			prop(PROP+"fence",p+Vector2(side*90,111),61,7)
	match id:
		"clinic":
			service(p+Vector2(-42,-62),"Perawatan","clinic","")
			fitting(house,2,64,-37,38,63)
			fitting(house,8,-55,-103,62,49)
			VillageArt.block(house,Vector2(64,-65),Vector2(35,53))
		"elysia": fitting(house,1,55,-74,18,36)
		"scarlett": house.furniture("weapons",53,-53,48,14)
		"selene": fitting(house,9,49,-70,32,34)
		"workshop": fitting(house,7,68,-35,35,42)
		"house4","house5","house6": fitting(house,6,38,-105,41,34)
		"player":
			service(p+Vector2(40,-41),"Catat perjalanan","ledger","")
			# Use the existing bed artwork and collider.
			var bed = service(p+Vector2(-48,-67),"Tidur sampai pagi","sleep","")
			bed.sprite.hide()
			bed.shade.hide()
			bed.blocker.collision_layer = 0
		"hall": interact("board",p+Vector2(49,-53),"Kabar desa","Pasar di timur. Rute perdagangan melewati dua jembatan.")
		"lab":
			for j in 8: prop(HERB+"flowers",p+Vector2(-155-j%4*16,40+j/4*22),0)
		"post": staff.jaga=interact("guard",p+Vector2(-55,39),"Bicara · Jaga","Di ujung jalan selatan ada penunjuk ke jalur dungeon.")
		"inn": staff.ina=interact("host",p+Vector2(-52,42),"Bicara · Ina","Ada tempat duduk di dekat perapian.")
		"store":
			fitting(house,8,61,-101,62,52)
			staff.sari=interact("merchant",p+Vector2(-56,46),"Bicara · Sari","Selamat datang.")
		"forge":
			staff.bara=interact("smith",p+Vector2(-56,46),"Bicara · Bara","Tungku masih panas.")
			prop("kiln",p+Vector2(-173,32),62,32)
			prop("weapons",p+Vector2(141,22),45)
			VillageArt.light(self,p+Vector2(-175,4))
		"depot":
			var chest = CHEST.instantiate()
			chest.name = "Cache"
			depth.add_child(chest)
			chest.position = p+Vector2(65,28)
			for i in 4: prop(PROP+"crate",p+Vector2(-154-i%2*31,24+i/2*21),28,20)

func service(p:Vector2,title:String,action:String,info:String,asset:="board"):
	var item = Service.new()
	depth.add_child(item)
	item.position = p
	item.setup(asset,title,info,Vector2(31,12))
	item.action=action
	return item

func landmark(index:int,p:Vector2,width:int,height:int,base:Vector2):
	var cut := AtlasTexture.new()
	cut.atlas = preload("landmarks.png")
	cut.region = Rect2((index%3)*512,(index/3)*512,512,512)
	var node := Sprite2D.new()
	node.texture=cut
	node.position=p
	node.offset.y=-256
	node.scale=Vector2(width,height)/512
	depth.add_child(node)
	var shadow = VillageArt.cast(node)
	shadow.scale *= node.scale
	if base.x>0: VillageArt.block(self,p-Vector2(0,base.y/2),base)
	return node

func plaza():
	var p = Land.center(grid.fountain)
	landmark(0,p+Vector2(0,86),236,222,Vector2(211,145))
	for x in [-1,1]:
		for y in [-1,1]:
			var q = p+Vector2(x*184,y*119)
			prop("lamp",q,10,8)
			VillageArt.light(self,q-Vector2(0,44))
			flowerbed(q+Vector2(x*44,12))
			plant("maple",q+Vector2(x*104,-18))
			prop(PROP+"fence",q+Vector2(46*x,37),61,8)
		for y in [-320,320]:
			for n in 3:
				if n==1: prop("stall",p+Vector2(x*(213+149*n),y),76,32)
				else: landmark(3,p+Vector2(x*(213+149*n),y),143,125,Vector2(115,43)).modulate = Color("ffdfae") if x<0 else Color("afcef2")
				prop(PROP+"barrel",p+Vector2(x*(276+149*n),y+7),18)
		for n in 4:
			plant(["birch","orchard","oak","maple"][n],p+Vector2(476*x,-214+n*135))
	interact("board",p+Vector2(-141,103),"Lihat arah","Utara · Gereja dan markas   /   Timur · Alkemis   /   Selatan · Pasar dan gerbang")
	interact(PROP+"well",p+Vector2(373,-94),"Sumur Rowan","Airnya dingin dan jernih.",Vector2(45,28))
	landmark(5,p+Vector2(139,95),67,83,Vector2(17,8))
	var gate = Land.center(grid.plan.at(128,206))
	landmark(2,gate+Vector2(0,106),375,285,Vector2.ZERO)
	for s in [-1,1]:
		VillageArt.block(self,gate+Vector2(s*118,71),Vector2(112,68))
		prop("lamp",gate+Vector2(s*80,151),10,7)
		VillageArt.light(self,gate+Vector2(s*80,110))
	for link in [[128,219,46,97,"Jalur menuju dungeon"],[128,4,96,36,"Jalur menuju hutan"]]:
		var a = Land.center(Vector2i(link[0],link[1]))
		var b = Vector2(link[2],link[3])*32+Vector2(16,16)
		service(a,link[4],"route","Ikuti jalur timur.").destination = b+Vector2(0,32)
		service(b,"Kembali ke Rowan","route","Selamat datang.").destination = a+Vector2(0,32)

func market():
	for id in ["market","store","inn","forge","watch","hall"]:
		var p = entry(id)
		for side in [-1,1]:
			var q = p+Vector2(side*181,53)
			if id=="market":
				landmark(3,q,154,138,Vector2(132,38)).modulate = Color("abd4ff") if side<0 else Color("ffd693")
			elif id=="watch": prop("weapons",q,48)
			elif id!="forge": prop("stall",q,72,33)
			prop(PROP+"crate",q+Vector2(side*58,34),26,18)
			plant("birch",q+Vector2(side*75,-80))
	landmark(3,entry("market"),157,140,Vector2(132,39))
	landmark(4,entry("stable"),201,173,Vector2(172,65))
	for row in 10:
		for col in 14:
			var p := entry("farm")+Vector2(-208+col*31,126+row*29)
			VillageArt.draw_at(depth,"legacy/terrain/soil",p,-3)
			VillageArt.draw_at(depth,"wheat" if row<6 else "cabbage",p).material = VillageArt.WIND

func flowerbed(p):
	for j in 9:
		var key = ["flowers","poppies","bush"][j%3]
		prop(HERB+key,p+Vector2(rng.randi_range(-32,32),rng.randi_range(-9,8)),0)

func garden():
	var p = entry("gazebo")
	landmark(1,p,195,207,Vector2(154,51))
	service(p+Vector2(-54,49),"Duduk di taman","rest","",PROP+"log")
	for side in [-1,1]:
		for i in 7:
			var q = p+Vector2(side*(128+i*12),80-i*65)
			flowerbed(q)
			if i%2==0: plant("willow",q+Vector2(53*side,12))
	for plot in [Vector2(192,181),Vector2(203,179),Vector2(180,188),Vector2(168,191)]:
		for i in 10:
			var pos := Land.center(Vector2i(plot))+Vector2(rng.randi_range(-96,96),rng.randi_range(-64,64))
			if land.clear(Vector2i(pos/32)): flowerbed(pos)
	var pier := entry("pier")
	for j in 5:
		var board := VillageArt.draw_at(depth,"planks",pier+Vector2(0,-107+j*60),-2)
		board.scale = Vector2(120,65)/board.texture.get_size()
	for side in [-1,1]:
		prop("lamp",pier+Vector2(side*45,91),10,10)
		VillageArt.light(self,pier+Vector2(side*45,47))
	for i in 150:
		var cell:Vector2i = grid.plan.at(222,182)+Vector2i(roundi(cos(i*TAU/150)*23),roundi(sin(i*TAU/150)*15))
		if grid.tile(cell) in [Land.Grid.WARD,Land.Grid.GARDEN,Land.Grid.LAND]:
			var pos := Land.center(cell)
			prop(PROP+"rocks" if i%4==0 else HERB+"tall_grass",pos,0)
			if i%7==0: flowerbed(pos)
	for j in 12:
		var q := pier+Vector2(-193-j*57,-118+sin(j)*20)
		if land.clear(Vector2i(q/32)): flowerbed(q)

func landscape():
	for id in buildings:
		var p := entry(id)
		for side in [-1,1]:
			for j in 3:
				var q := p+Vector2(side*(166+j*44),-156+81*j)
				if land.clear(Vector2i(q/32),1):
					if j==1: plant("orchard" if side<0 else "oak",q)
					else: flowerbed(q)
	rng.seed=109
	for i in 11700:
		var t := Vector2i(rng.randi_range(-255,98),rng.randi_range(1,222))
		if t.x>=0 and t.y>=100: continue
		var foot := Vector2(t*32)+Vector2(rng.randi_range(4,28),rng.randi_range(7,27))
		if t.x>=0 and (not land.clear(t) or foot.distance_to(Vector2(1456,1518))<110): continue
		if t.x<0 and not land.clear(t,1): continue
		if i<1700 and land.clear(t,2):
			plant(["birch","oak","orchard","spruce","maple","willow"][i%6],foot)
		else:
			var sprite = VillageArt.draw_at(depth,["flora/fern",HERB+"bush",HERB+"tall_grass",HERB+"flowers",HERB+"poppies"][i%5],foot,-2)
			sprite.material = VillageArt.WIND

var navigation_built := false

# Road navigation for a 7 px foot radius. Outdoor furniture and fixed vendors
# can occupy cells which were open in the planning scene.
func route(start:Vector2i,goal:Vector2i) -> PackedVector2Array:
	if not navigation_built:
		for body in find_children("*","StaticBody2D",true,false):
			if not (body.collision_layer & 1): continue
			for col in body.get_children():
				if not col is CollisionShape2D or not col.shape is RectangleShape2D: continue
				var size:Vector2 = col.shape.size
				var box := Rect2(col.global_position-size/2,size).grow(15)
				var a := Vector2i((box.position+Vector2(8192,0))/32)
				var b := Vector2i((box.end+Vector2(8192,0))/32)
				for y in range(maxi(a.y,0),mini(b.y+1,224)):
					for x in range(maxi(a.x,0),mini(b.x+1,256)):
						var cell := Vector2i(x,y)
						if box.has_point(Land.center(cell)): grid.nav.set_point_solid(cell)
		navigation_built=true
	var points := PackedVector2Array()
	for t in grid.nav.get_id_path(start,goal): points.append(Land.center(t))
	return points

func fitting(house,index:int,x:int,y:int,w:int,h:int):
	const Studio = preload("res://village/buildings/studio.gd")
	var tex := AtlasTexture.new()
	tex.atlas = Studio.ATLAS
	tex.region = Studio.FITTINGS[index]
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = Vector2(x,y)
	sprite.scale = Vector2(w,h)/tex.get_size()
	sprite.offset.y = -tex.get_height()/2.0
	house.add_child(sprite)
