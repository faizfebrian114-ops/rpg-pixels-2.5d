extends RefCounted
var slots := []
var world
var timer := 0.0
var awake := 0

func register(scene):
	world = scene
	for zone in world.zones:
		for p in zone.points:
			slots.append({zone=zone,home=zone.center+p,mob=null,delay=0.0})

func valid(p: Vector2) -> bool:
	if world.safe(p) or not world.nav.region.has_point(Vector2i(p/16)) or world.nav.is_point_solid(Vector2i(p/16)): return false
	if world.get_viewport_rect().grow(48).has_point(world.get_canvas_transform()*p): return false
	if p.distance_to(world.hero.position)<375: return false
	var q := PhysicsShapeQueryParameters2D.new()
	q.shape = CircleShape2D.new()
	q.shape.radius = 16
	q.transform = Transform2D(0,p)
	q.collision_mask = 3
	return world.get_world_2d().direct_space_state.intersect_shape(q,1).is_empty()

func tick(dt: float):
	timer += dt
	if timer<0.20: return
	awake = 0
	for slot in slots:
		var m = slot.mob
		if m:
			if m.stats.hp==0:
				if m.age>1.2:
					slot.delay = m.spec.respawn
					world.foes.erase(m)
					m.queue_free()
					slot.mob = null
				continue
			var near: bool = world.hero.position.distance_to(m.position)<world.wake_radius or m.state==m.State.RETURN
			m.set_physics_process(near)
			if near: awake += 1
			continue
		slot.delay -= timer
		if slot.delay>0 or world.foes.size()>=world.population_limit: continue
		var zone = slot.zone
		for i in 9:
			var p: Vector2 = slot.home+(Vector2.ZERO if not i else Vector2.from_angle(i*PI/4)*zone.radius)
			if valid(p):
				slot.mob = world.spawn_at(zone.species,p,zone.pack)
				slot.mob.set_physics_process(false)
				break
	timer = 0
