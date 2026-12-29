extends "res://tests/combat.gd"
const FIELD = Vector2(735,526)
const Sight = preload("res://forest/vision.gd")

func spawn(kind: String, p: Vector2):
	return arena.spawn_at(load("res://forest/species/"+kind+".tres"),p,70)

func clear_mobs():
	for m in arena.foes: m.queue_free()
	arena.foes.clear()
	arena.gap = 0
	await wait(2)

func reset_player():
	h.position = FIELD
	h.stats.hp = 100
	h.enter(h.State.MOVE)
	arena.fx.freeze = 0
	await wait(2)

func zones():
	var s = arena.spawner
	check(arena.foes.size()==12 and s.awake==2,"initial population")
	for slot in s.slots:
		var m = slot.mob
		check(not arena.nav.is_point_solid(Vector2i(m.home/16)),"valid spawn")
		check(not arena.nav.get_id_path(arena.nearest(h.position),arena.nearest(m.home)).is_empty(),"route "+m.spec.kind)
	for p in [Vector2(784,320),Vector2(2032,302)]:
		check(not arena.nav.get_id_path(arena.nearest(h.position),arena.nearest(p)).is_empty(),"landmark")
	check(not s.valid(Vector2(1960,985)) and not s.valid(Vector2(224,528)),"tent and gate")
	var slot = s.slots[0]
	var m = slot.mob
	var home: Vector2 = m.home
	h.position = home+Vector2(25,0)
	arena.fx.camera.reset_smoothing()
	await wait(4)
	m.receive(25,h.position)
	await wait(95)
	check(arena.bag.get("Slime gel")==1 and arena.bag.get("Gold")==2,"loot")
	check(slot.mob==null and slot.delay>18,"respawn delay")
	slot.delay = 0
	await wait(19)
	check(slot.mob==null,"no visible respawn")
	h.position = arena.GATE
	arena.fx.camera.reset_smoothing()
	arena.population_limit = 11
	await wait(20)
	check(slot.mob==null,"cap")
	arena.population_limit = 16
	await wait(23)
	check(slot.mob!=null and slot.mob.stats.hp==25,"respawn off screen")
	h.position = arena.CHEST+Vector2(0,24)
	await tap(KEY_E)
	await tap(KEY_E)
	check(arena.opened and arena.bag.Gold==32,"chest once")
	await tap(KEY_F3)
	check(arena.debug.visible,"debug")
	await tap(KEY_F3)
	s.slots.clear()
	await clear_mobs()

func species(kind: String, distance: float, damage: int):
	await reset_player()
	var m = spawn(kind,FIELD+Vector2(distance,0))
	var seen := {}
	var wind := 0
	var active := 0
	var min_hp := 100
	for i in 350:
		await wait(1)
		seen[m.state] = true
		if m.state==m.State.WINDUP: wind += 1
		if m.state==m.State.ATTACK: active += 1
		min_hp = mini(min_hp,h.stats.hp)
		if seen.has(m.State.RECOVERY) and (kind!="goblin" or m.state==m.State.RETREAT) and (kind!="archer" or min_hp<100): break
	print(kind," states ",seen.keys()," wind ",wind," active ",active," HP ",min_hp)
	check(seen.has(m.State.ALERT) and seen.has(m.State.CHASE),"alert "+kind)
	check(wind>=floori(m.spec.timing.x*60) and active>0 and seen.has(m.State.RECOVERY),"timing "+kind)
	check(min_hp==100-damage,"damage "+kind)
	if kind=="goblin": check(seen.has(m.State.RETREAT),"goblin retreat")
	if kind=="wolf": check(seen.has(m.State.REPOSITION),"circle")
	if kind=="archer":
		h.position = m.position+Vector2(45,0)
		var away := false
		var separation := 0.0
		for tick in 100:
			await wait(1)
			if m.state==m.State.RETREAT:
				away = true
				separation = maxf(separation,m.position.distance_to(h.position))
		print("archer retreat separation ",separation)
		check(away and separation>60,"archer retreat")
	if kind=="bone":
		check(seen.has(m.State.BLOCK),"guard")
		m.enter(m.State.BLOCK)
		m.receive(20,m.position+m.face*30)
		check(m.stats.hp==60,"guarded")
		m.receive(20,m.position-m.face*30)
	else: m.receive(10,h.position)
	await wait(7)
	check(m.state==m.State.HURT,"hurt "+kind)
	m.receive(200,h.position)
	await wait(33)
	check(m.state==m.State.DEATH and m.collision_layer==0 and m.art.body.frame in [11,15],"dead "+kind)
	h.position = m.position
	await wait(4)
	check(arena.bag.has(m.spec.loot.keys().filter(func(k): return k!="Gold")[0]),"material")
	await clear_mobs()

func barriers():
	await reset_player()
	var wall = VillageArt.block(arena,FIELD+Vector2(65,0),Vector2(12,75))
	arena.build_grid(arena.BOUNDS)
	var m = spawn("archer",FIELD+Vector2(130,0))
	await wait(12)
	check(not Sight.sees(m,250) and m.state==m.State.IDLE,"sight blocked")
	m.face = Vector2.LEFT
	arena.shoot(m)
	await wait(36)
	check(h.stats.hp==100,"arrow wall")
	m.position = FIELD+Vector2(80,0)
	h.position = FIELD+Vector2(50,0)
	await wait(2)
	m.weapon.sample(Vector2.LEFT,45,15)
	check(h.stats.hp==100,"melee wall")
	h.position = FIELD
	m.enter(m.State.CHASE)
	var detour := false
	for n in 140:
		await wait(1)
		if absf(m.position.y-FIELD.y)>40: detour = true
	check(detour and m.weapon.clear_line(h.position),"AStar around wall")
	wall.queue_free()
	await clear_mobs()
	arena.build_grid(arena.BOUNDS)
	await reset_player()
	var a = spawn("wolf",FIELD+Vector2(95,0))
	var b = spawn("wolf",FIELD+Vector2(239,0))
	await wait(4)
	check(b.state==b.State.ALERT,"pack alert")
	var times := []
	for n in 210:
		for wolf in [a,b]:
			if wolf.state==wolf.State.WINDUP and wolf.age==0: times.append(n)
		check(a.position.distance_to(b.position)>17,"separation")
		await wait(1)
	print("pack ",times)
	check(times.size()>=2 and times[1]-times[0]>=68,"stagger")
	h.position = arena.GATE
	await wait(10)
	check(a.state==a.State.RETURN or a.state==a.State.IDLE,"safe return")
	await wait(180)
	check(a.position.distance_to(a.home)<70,"leash")
	await clear_mobs()
	h.position = Vector2(310,528)
	var guard = spawn("orc",Vector2(345,528))
	await wait(100)
	check(guard.state in [guard.State.PATROL,guard.State.IDLE],"sanctuary")
	await clear_mobs()

func stress():
	h.position = arena.GATE
	for i in 36:
		spawn("wolf",Vector2(620+i%9*39,490+floori(i/9.0)*36))
	var start := Time.get_ticks_usec()
	await wait(240)
	print("36 simulated patrols, 240 ticks headless ms ",(Time.get_ticks_usec()-start)/1000.0)
	check(arena.foes.size()==36 and arena.foes.all(func(m): return m.is_physics_processing()),"stress")
	await clear_mobs()

func _initialize():
	change_scene_to_file("res://PlayableVillage.tscn")
	await process_frame
	await wait(4)
	var village = current_scene
	village.get_node("Depth/Player").position = Vector2(2448,1635)
	await wait(3)
	await tap(KEY_F)
	await wait(38)
	arena = current_scene
	h = arena.hero
	check(not village.visible and arena.name=="RowanForest","enter")
	await zones()
	for args in [["slime",110,5],["wolf",101,10],["bone",65,15],["archer",176,12],["goblin",85,12],["orc",84,30]]:
		await species(args[0],args[1],args[2])
	await barriers()
	await stress()
	h.position = arena.GATE
	await wait(4)
	await tap(KEY_E)
	await wait(3)
	check(current_scene==village and village.visible,"leave")
	print("Forest ",count," checks, ",failures," failed")
	OS.delay_msec(500)
	quit(1 if failures else 0)
