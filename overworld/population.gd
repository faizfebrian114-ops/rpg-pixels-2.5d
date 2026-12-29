extends "res://forest/spawns.gd"
# Dormant actors retain health and position. Death timers use simulation time.
func register(scene):
	world = scene
	for nest in world.atlas.nests:
		var zone = preload("res://forest/zone.gd").new()
		zone.species = world.atlas.cache[nest[1]]
		zone.radius = 76
		zone.pack = nest[2]
		slots.append({zone=zone,home=nest[0],mob=null,delay=0.0,hp=zone.species.hp,pos=nest[0]})

func tick(dt: float):
	timer += dt
	if timer<0.20: return
	awake = 0
	var p: Vector2 = world.hero.position
	for slot in slots:
		var m = slot.mob
		if m:
			if not m.stats.hp:
				if m.age<1.2: continue
				slot.delay = m.spec.respawn
				slot.hp = m.spec.hp
				slot.pos = slot.home
			elif p.distance_to(m.position)>980:
				slot.hp = m.stats.hp
				slot.pos = m.position
			else:
				var active: bool = p.distance_to(m.position)<world.wake_radius or m.state==m.State.RETURN
				m.set_physics_process(active)
				if active: awake += 1
				continue
			world.foes.erase(m)
			m.queue_free()
			slot.mob = null
			continue
		slot.delay = maxf(0,slot.delay-timer)
		if slot.delay>0 or p.distance_to(slot.pos)>870 or world.foes.size()>=world.population_limit: continue
		if not world.stream.ready_at(Vector2i(slot.pos/1024)): continue
		for i in 9:
			var point: Vector2 = slot.pos+(Vector2.ZERO if i==0 else Vector2.from_angle(i*PI/4)*slot.zone.radius)
			if not valid(point): continue
			m = world.spawn_at(slot.zone.species,point,slot.zone.pack)
			m.home = slot.home
			if m.spec.kind!="slime":
				var angle: float = slot.zone.pack*2.39996
				m.patrol_offset = Vector2.from_angle(angle)*132
				m.patrol_time = 3.0
			m.stats.adjust(slot.hp-m.spec.hp)
			m.set_physics_process(false)
			slot.mob = m
			break
	timer = 0
