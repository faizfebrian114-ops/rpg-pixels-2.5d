extends Node2D
const BASE = Vector2(16384,0)
const Masonry = preload("res://dungeon/masonry.gd")
const Plan = preload("res://dungeon/plan.gd")
var design = preload("res://dungeon/architecture.gd").new()
var layout
var world
var hero
var fx
var flags
var nav := AStarGrid2D.new()
var foes := []
var gap := 0.0
var gates := {}
var boxes := {}
var traps := []
var lamps := []
var clock := 0.0
var map = Plan.new()
var target := ""
var obstacles := []
var ambient := 0.0

func pos(x,y):
	return BASE+Vector2(x,y)*32+Vector2(16,16)

func tile(p):
	return Vector2i((p-BASE)/32)

func safe(p):
	return layout.room(tile(p)) in ["Sanctuary","Entrance"] or (not seal and layout.room(tile(p))=="Throne Room")

func nearest(p):
	var c = Vector2i((p-BASE)/16)
	for radius in 5:
		for x in range(-radius,radius+1):
			for y in range(-radius,radius+1):
				var q = c+Vector2i(x,y)
				if nav.region.has_point(q) and not nav.is_point_solid(q): return q
	return c

func art(key,p,z=0):
	var s = Sprite2D.new()
	s.texture = load("res://dungeon/art/"+key+".png")
	s.position = p
	s.offset.y = -s.texture.get_height()/2.0
	s.z_index = z
	$Depth.add_child(s)
	return s

func block(p,size):
	var body = VillageArt.block(self,p,size)
	obstacles.append(body)
	return body

func prop(key,x,y,width=0):
	var p = pos(x,y)
	var s = art(key,p)
	VillageArt.cast(s)
	if width:
		block(p-Vector2(0,8),Vector2(width,17))
		if key in ["statue","pillar","books","roots","knight"]: design.veils.append(s)
	if key in ["torch","font","fire","altar"]:
		VillageArt.light(self,p-Vector2(0,32),1)
		var lamp = get_child(-1)
		lamp.texture_scale = 3.6
		if key=="font": lamp.color = Color("53caff")
		lamps.append(lamp)
	return s

func stonework():
	var chunks = {}
	var bounds = {}
	for t in layout.tiles:
		var id = t/16
		if not chunks.has(id):
			var piece = Masonry.new()
			add_child(piece)
			piece.position = BASE+Vector2(id*512)
			piece.z_index = -6
			chunks[id] = piece
		chunks[id].cells.append([t-id*16,not layout.tiles.has(t+Vector2i.UP),not layout.tiles.has(t+Vector2i.DOWN),layout.room(t),not layout.tiles.has(t+Vector2i.LEFT),not layout.tiles.has(t+Vector2i.RIGHT)])
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if not layout.tiles.has(t+step): bounds[t+step] = true
	# Join contiguous walls while keeping every original solid cell.
	for t in bounds.keys():
		if not bounds.has(t): continue
		var axis = Vector2i.RIGHT if bounds.has(t+Vector2i.RIGHT) else Vector2i.DOWN
		var first = t
		var last = t
		while bounds.has(first-axis): first -= axis
		while bounds.has(last+axis): last += axis
		var size = Vector2(last-first+Vector2i.ONE)*32
		VillageArt.block(self,(pos(first.x,first.y)+pos(last.x,last.y))*.5,size)
		for i in 1+absi(last.x-first.x)+absi(last.y-first.y):
			bounds.erase(first+axis*i)
	for room in layout.ROOMS:
		var r = layout.ROOMS[room]
		var c = r.get_center()
		var y = r.position.y
		for side in [-1,1]:
			var x = c.x+side*(r.size.x/2-2)
			prop("torch",c.x+side*3,y)
			prop("banner",c.x+side*5,y).z_index = -2
			prop("pillar",x,y+3,34)
			prop("rubble",x,r.end.y-2,44)
			if room in ["Guardian Chamber","Entrance"]:
				prop("statue",c.x+side*5,c.y-2,42)
				prop("torch",c.x+side*5,c.y+2)
				prop("pillar",x,r.end.y-5,35)
		if room in ["Watch Gallery"]:
			art("rug",pos(c.x,c.y)+Vector2(0,70),-4)
		elif room in ["Entrance","Throne Room"]:
			art("sun",pos(c.x,c.y)+Vector2(0,56),-4).modulate = Color("978c81")
		elif room=="Guardian Chamber":
			art("runner",pos(87,78),-4)
	for y in [13,21,26]: art("runner",pos(52,y),-4)
	for a in [[48,71],[57,72],[47,78],[56,79],[19,71],[24,76],[13,93],[87,70],[90,76],[51,91],[65,75],[14,49]]:
		art("bones",pos(a[0],a[1]),-3)
	for a in [[59,70],[49,92],[20,80],[17,70],[25,47],[96,76],[78,50],[11,98]]:
		prop("roots",a[0],a[1],55)
	for a in [[19,46],[23,46],[29,46],[82,45],[88,45]]:
		prop("books",a[0],a[1],90)
	for a in [[48,37],[56,37],[21,47],[56,69]]:
		prop("altar",a[0],a[1],68)
	for a in [[84,72],[91,72],[47,18],[57,18],[45,96],[59,96]]:
		prop("fire",a[0],a[1],24)
	for a in [[84,70],[90,70],[47,35],[57,35]]:
		prop("knight",a[0],a[1],40)
	for a in [[8,94],[14,94],[12,92]]: prop("treasure",a[0],a[1],35)
	for a in [[16,68],[22,68],[26,72],[17,78],[25,80],[30,47],[80,53],[94,72],[41,77],[61,79]]:
		prop("coffin",a[0],a[1],70)
	for a in [[15,71],[19,68],[23,69],[19,79],[7,96],[17,96],[29,54],[87,47],[55,93],[82,79]]:
		prop("grave",a[0],a[1],36)
	for a in [[51,90],[43,74],[59,75],[21,75],[26,51],[83,76],[88,53],[52,41],[12,64],[28,58],[68,40],[51,57],[101,69]]:
		prop("torch",a[0]-2,a[1])
	design.build(self)
	prop("font",52,37,46)
	prop("gate",52,103,96)
	for side in [-1,1]:
		for y in [10,15,20,24]:
			prop("pillar",52+side*10,y,40)
			prop("torch",52+side*9,y)
	for id in layout.DOORS:
		if flags.has(id): continue
		var a = layout.DOORS[id]
		var p = pos(a[0],a[1])
		var size = Vector2(160,16) if a[2] else Vector2(16,160)
		var s = art("wall" if id=="secret" else "gate",p+Vector2(0,8))
		s.scale.x = 1.6 if a[2] else 1.0
		s.set_meta("lock",block(p,size))
		gates[id] = s
	for id in layout.CHESTS:
		var a = layout.CHESTS[id]
		boxes[id] = prop("chest",a[0],a[1],36)
		if flags.has(id): boxes[id].texture = VillageArt.texture("opened")
	for a in layout.TRAPS:
		var p = pos(a[0],a[1])
		var trap = art("spike",p+Vector2(0,16),-3)
		trap.region_enabled = true
		trap.region_rect = Rect2(0,0,96,32)
		trap.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		traps.append(trap)

func rebuild():
	nav.region = Rect2i(0,0,220,216)
	nav.cell_size = Vector2(16,16)
	nav.offset = BASE+Vector2(8,8)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	nav.fill_solid_region(nav.region,true)
	for t in layout.tiles: nav.fill_solid_region(Rect2i(t*2,Vector2i(2,2)),false)
	for body in obstacles:
		if not is_instance_valid(body) or not body.collision_layer: continue
		var r = body.get_child(0).shape.get_rect().grow(10)
		r.position += body.position-BASE
		nav.fill_solid_region(Rect2i(Vector2i(r.position/16),Vector2i(r.size/16)+Vector2i.ONE),true)

func start(scene,definition,state):
	world = scene
	hero = scene.hero
	fx = scene.fx
	layout = definition
	flags = state
	$Map.add_child(map)
	map.zone = self
	map.hide()
	var darkness = Polygon2D.new()
	darkness.polygon = PackedVector2Array([BASE,BASE+Vector2(3600,0),BASE+Vector2(3600,3600),BASE+Vector2(0,3600)])
	darkness.color = Color("0b0c13")
	darkness.z_index = -8
	add_child(darkness)
	stonework()
	royal()
	rebuild()
	for id in layout.HOST:
		if flags.has(id): continue
		var a = layout.HOST[id]
		var enemy = preload("res://forest/Monster.tscn").instantiate()
		$Depth.add_child(enemy)
		enemy.position = pos(a[0],a[1])
		var spec = load("res://forest/species/"+("archer" if "bow" in id else "bone")+".tres").duplicate()
		if id=="elite":
			spec.hp = 180
			spec.trigger = 44
			spec.drive = 105
			spec.cooldown = 1.95
			spec.damage = 24
			spec.reach = 52
			spec.timing = Vector3(0.7,0.2,0.9)
		enemy.set_meta("id",id)
		enemy.set_physics_process(false)
		enemy.setup(self,spec,a[0]/12)
		enemy.art.body.self_modulate = Color(1.4,1.4,1.4)
		if id=="elite":
			enemy.art.body.scale = Vector2.ONE*1.48
			enemy.art.body.offset.y = -9
			enemy.art.body.self_modulate = Color(1.9,1.5,0.95)
			enemy.art.bar.position.y = -78
		foes.append(enemy)

func shoot(m):
	var arrow = preload("res://forest/arrow.gd").new()
	$Depth.add_child(arrow)
	arrow.launch(self,m)

func drop(m):
	if m in minions: return
	flags[m.get_meta("id")] = true
	world.pouch(m.position,m.spec.loot,false)

func prompt():
	target = ""
	var p = hero.position
	if seal: return ""
	if flags.has("portal") and p.distance_to(portal.position)<70:
		target = "portal"
		return "[E] Kembali ke Desa Rowan"
	if flags.has("completed") and not flags.has("claimed") and p.distance_to(treasure.position)<58:
		target = "royal"
		return "[E] Royal Treasure Chest"
	if p.distance_to(pos(52,101))<57:
		target = "exit"
		return "[E] Kembali ke Ancient Ruins"
	if p.distance_to(pos(52,37))<65:
		target = "sanctuary"
		return "[E] Istirahat di Sanctuary"
	for id in boxes:
		if not flags.has(id) and p.distance_to(boxes[id].position)<53:
			target = id
			return "[E] Buka peti"
	for id in gates:
		if p.distance_to(gates[id].position)<92:
			target = id
			return "[E] Periksa retakan" if id=="secret" else "[E] Periksa gerbang"
	return ""

func use():
	prompt()
	if not target: return
	if target=="portal": return return_rowan()
	if target=="royal": return reward()
	if target=="exit":
		world.leave_crypt()
		return
	if target=="sanctuary":
		flags[target] = true
		hero.spawn = pos(52,39)
		hero.stats.adjust(hero.stats.maximum)
		hero.stats.stamina = hero.stats.max_sp
		hero.stats.exhausted = false
		say("Sanctuary aktif · HP dan stamina pulih")
		return checkpoint()
	if target in boxes:
		if target=="tithe" and not flags.has("elite"): return say("Kalahkan penjaga emas dahulu")
		if not world.collect(layout.CHESTS[target][2]): return say("Tas penuh · Peti tetap tertutup")
		flags[target] = true
		boxes[target].texture = VillageArt.texture("opened")
		if target=="key": say("Kunci besi ditemukan · Buka gerbang timur aula")
		return
	if target=="iron" and not flags.has("key"): return say("Kunci tersimpan di kapel barat laut")
	if target=="shortcut" and tile(hero.position).y>=54: return say("Palang ada di sisi Sanctuary")
	if target=="oath" and not flags.has("elite"): return say("Kalahkan penjaga emas di Guardian Chamber")
	if target=="crown" and not flags.has("sanctuary"): return say("Aktifkan mata air Sanctuary dahulu")
	flags[target] = true
	var s = gates[target]
	var lock = s.get_meta("lock")
	lock.collision_layer = 0
	s.queue_free()
	gates.erase(target)
	rebuild()
	say("Jalur terbuka")

func say(message):
	world.notice = message
	world.left = 2.4

func _physics_process(dt):
	victory -= dt
	portal.advance(dt)
	if seal and not hero.stats.hp:
		hero.retry_wait = true
		return
	clock += dt
	design.tick(dt)
	gap = maxf(0,gap-dt)
	ambient -= dt
	if ambient<=0:
		ambient = 0.1
		refresh_nearby()
	for trap in traps:
		if trap.position.distance_squared_to(hero.position)>440*440: continue
		var phase = fposmod(clock+trap.position.x*0.01,3.0)
		trap.modulate = Color("666979") if phase<1.8 else Color(1.8,0.6,0.25) if phase<2.6 else Color(2,1.7,1)
		if phase<2.6:
			trap.set_meta("hit",false)
		elif not trap.get_meta("hit",false) and Rect2(trap.position-Vector2(48,32),Vector2(96,32)).has_point(hero.position):
			trap.set_meta("hit",true)
			hero.receive(18,hero.position+Vector2.UP)
	if map.visible:
		map.marker = tile(hero.position)
		map.queue_redraw()

func refresh_nearby():
	for m in foes:
		var awake = hero.position.distance_squared_to(m.position)<520*520 or (not m.stats.hp and m.age<0.7)
		m.set_physics_process(awake and (m.stats.hp>0 or m.age<0.7))
	for lamp in lamps:
		lamp.enabled = hero.position.distance_squared_to(lamp.position)<450*450
		if lamp.enabled: lamp.energy = 0.88+0.09*sin(clock*7+lamp.position.x)

const PRIZE = {"fallen_blade":1,"royal_shield":1,"fallen_crown":1,"undead_heart":1,"Gold":350}
const AMBIENCE = preload("res://review71/crypt.ogg")
var score = AudioStreamPlayer.new()
var sfx = AudioStreamPlayer.new()
var boss
var seal
var barrier
var portal
var treasure
var minions = []
var victory = 0.

func music(track):
	score.stream = track
	score.play()

func royal():
	add_child(score)
	score.volume_db = -8
	add_child(sfx)
	sfx.stream = preload("res://review71/awaken.ogg")
	music(AMBIENCE)
	portal = preload("res://review71/portal.gd").new()
	portal.position = pos(52,7)+Vector2(209,19)
	$Depth.add_child(portal)
	block(portal.position-Vector2(0,10),Vector2(90,20))
	treasure = prop("chest",46,8,36)
	treasure.modulate = Color(1.4,1.19,.8) if flags.has("completed") else Color("826e75")
	if flags.has("claimed"): treasure.texture = VillageArt.texture("opened")
	if flags.has("completed"):
		portal.activate(true)
		portal.audio.stop()
	else:
		boss = preload("res://dungeon/sovereign.gd").new()
		$Depth.add_child(boss)
		boss.setup(self)
	var overlay = CanvasLayer.new()
	overlay.layer = 4
	add_child(overlay)
	var hud = preload("res://dungeon/crown_ui.gd").new()
	hud.zone = self
	overlay.add_child(hud)

func checkpoint():
	if not world.saves.write(world): say("Simpan otomatis gagal · Coba simpan dari tas")

func lock_arena():
	seal = design.decor("portcullis",pos(52,27),0)
	seal.scale.x = 1.36
	barrier = block(pos(52,27),Vector2(164,23))
	rebuild()
	checkpoint()

func unlock():
	if not seal: return
	barrier.collision_layer = 0
	obstacles.erase(barrier)
	barrier.queue_free()
	seal.queue_free()
	seal = null
	rebuild()

func summon(p):
	if minions.size()>=2: return
	for side in [-1,1]:
		var dest = nav.get_point_position(nearest(p+Vector2(84*side,32)))
		if tile(dest).y>25 or dest.distance_to(hero.position)<40: continue
		var m = preload("res://forest/Monster.tscn").instantiate()
		$Depth.add_child(m)
		m.position = dest
		m.set_meta("id","summon")
		var spec = preload("res://forest/species/bone.tres").duplicate()
		spec.hp = 32
		spec.damage = 11
		spec.detection = 450
		m.setup(self,spec,99)
		m.enter(m.State.ALERT)
		foes.append(m)
		minions.append(m)
		if minions.size()>=2: break

func clear_minions():
	for m in minions:
		foes.erase(m)
		m.set_physics_process(false)
		m.collision_layer = 0
		m.weapon.hurt.collision_layer = 0
		var fade = m.create_tween()
		fade.tween_property(m,"modulate:a",0.,.35)
		fade.tween_callback(m.queue_free)
	minions.clear()

func complete():
	unlock()
	flags["completed"] = true
	flags["portal"] = true
	flags["king.throne"] = true
	portal.activate(true)
	treasure.modulate = Color(1.4,1.19,.8)
	music(preload("res://dungeon/dawn.ogg"))
	score.finished.connect(func(): music(AMBIENCE),CONNECT_ONE_SHOT)
	victory = 5
	say("Peti kerajaan di kiri · Portal Rowan di kanan")
	checkpoint()

func retry():
	if not hero.retry_wait: return
	clear_minions()
	unlock()
	boss.reset()
	fx.camera.zoom = Vector2.ONE
	fx.camera.position = Vector2.ZERO
	hero.retry_wait = false
	hero.elapsed = 2.
	hero.guard = false
	hero.queued = ""
	music(AMBIENCE)

func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	if e.keycode==KEY_R: retry()
	if e.keycode==KEY_ENTER and boss and boss.state=="intro": boss.engage()

func reward():
	if flags.has("claimed") or not flags.has("completed"): return
	if not world.pack.grant(PRIZE): return say("Tas penuh · Kosongkan 4 slot. Hadiah aman di peti.")
	flags["claimed"] = true
	treasure.texture = VillageArt.texture("opened")
	say("Pedang, perisai, mahkota, jantung raja dan 350 emas")
	checkpoint()

func return_rowan():
	if not flags.has("portal") or seal: return
	var dest = world.town_spawn()
	world.stream.select(dest)
	while world.stream.queue: world.stream.tick(dest)
	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = hero.get_node("Feet").shape
	query.collision_mask = 3
	query.transform = Transform2D(0,dest)
	if not world.stream.ready_at(Vector2i(dest/1024)) or not get_world_2d().direct_space_state.intersect_shape(query).is_empty():
		world.stream.select(world.return_point)
		return say("Alun-alun terhalang · Coba lagi")
	world.return_point = dest
	world.leave_crypt()
	world.notice = "Selamat datang kembali di Rowan"
	world.left = 3
	if not world.saves.write(world): world.notice = "Simpan otomatis gagal"
