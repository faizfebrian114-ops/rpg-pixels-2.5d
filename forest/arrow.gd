extends Node2D
var world
var direction: Vector2
var spec: Resource
var distance := 0.0

func launch(scene,m):
	world = scene
	spec = m.spec
	position = m.position
	direction = m.face
	# Ray at foot height, visual at chest height.
	var shaft := Sprite2D.new()
	shaft.texture = preload("res://forest/art/arrow.png")
	shaft.rotation = direction.angle()
	shaft.position.y = -20
	add_child(shaft)

func _physics_process(dt):
	if world.fx.freeze>0: return
	var next: Vector2 = position+direction*dt*spec.projectile_speed
	var query := PhysicsRayQueryParameters2D.create(position,next,1|4)
	query.collide_with_areas = true
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		if hit.collider==world.hero.weapon.hurt and not world.safe(world.hero.position):
			world.hero.receive(spec.damage,world.hero.position-direction*24)
		queue_free()
		return
	position = next
	distance += dt*spec.projectile_speed
	if distance>spec.reach+90 or world.safe(position): queue_free()
