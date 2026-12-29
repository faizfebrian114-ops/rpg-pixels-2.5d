extends Node
# Sample in physics ticks so even very short active windows register.
var hurt := Area2D.new()
var hit := Area2D.new()
var shape := CircleShape2D.new()
var struck := {}
var actor: CharacterBody2D

func configure(body: CharacterBody2D, human: bool):
	actor = body
	hurt.name = "Hurtbox"
	hit.name = "Hitbox"
	hurt.collision_layer = 4 if human else 8
	hurt.collision_mask = 0
	hurt.monitoring = false
	hit.collision_layer = 0
	hit.collision_mask = 8 if human else 4
	hit.monitoring = false
	for area in [hurt,hit]:
		var slot := CollisionShape2D.new()
		slot.shape = shape if area==hit else CircleShape2D.new()
		slot.shape.radius = 10
		area.add_child(slot)
		actor.add_child(area)
	hit.get_child(0).disabled = true

func clear_line(to: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(actor.global_position,to,1)
	return actor.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()

func begin():
	struck.clear()

func sample(direction: Vector2, reach: float, damage: int):
	shape.radius = reach
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = hit.global_transform
	query.collision_mask = hit.collision_mask
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for result in actor.get_world_2d().direct_space_state.intersect_shape(query):
		var target = result.collider.get_parent()
		if struck.has(target): continue
		var diff: Vector2 = target.global_position-actor.global_position
		if direction.dot(diff.normalized()) < 0.32 or not clear_line(target.global_position): continue
		struck[target] = true
		target.receive(damage,actor.global_position)
