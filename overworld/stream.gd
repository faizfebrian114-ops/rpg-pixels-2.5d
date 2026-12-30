extends RefCounted
const Sector = preload("res://overworld/sector.gd")
var world
var live := {}
var queue := []
var retiring := []
var last := Vector2i(-1,-1)
var high_water := 0
var worst_us := 0
var loaded := 0
var evicted := 0

func select(p: Vector2):
	var cell := Vector2i(p/128)
	if last==cell: return
	last = cell
	world.get_node("Depth/Rowan/Depth").visible = p.x<3900 and (p.y<3900 or world.west_limit()<0)
	queue.clear()
	var center := Vector2i(p/1024)
	for id in live.keys():
		live[id].visible = in_view(id,p)
		if Rect2(Vector2(id*1024),Vector2(1024,1024)).grow(1460).has_point(p): continue
		# Retire large branches in batches, far beyond the camera.
		retiring.append(live[id])
		live.erase(id)
		evicted += 1
	for x in range(maxi(0,center.x-2),mini(13,center.x+3)):
		for y in range(maxi(0,center.y-2),mini(13,center.y+3)):
			var id := Vector2i(x,y)
			if x<3 and y<3: continue
			if not Rect2(Vector2(id*1024),Vector2(1024,1024)).grow(1160).has_point(p): continue
			if not ready_at(id): queue.append(id)
	queue.sort_custom(func(a,b): return p.distance_squared_to(Vector2(a*1024)+Vector2(512,512))<p.distance_squared_to(Vector2(b*1024)+Vector2(512,512)))

# Include canopy overhang, camera smoothing and the 128 px selection interval.
func in_view(id: Vector2i,p: Vector2) -> bool:
	return Rect2(Vector2(id*1024),Vector2(1024,1024)).grow(622).has_point(p)

func ready_at(id: Vector2i) -> bool:
	if id.x<0 and world and world.has_method("west_limit") and world.west_limit()<0: return true
	return (id.x<3 and id.y<3) or (live.has(id) and live[id].row==32)

func tick(p: Vector2):
	select(p)
	var start := Time.get_ticks_usec()
	if not retiring.is_empty():
		var old: Node = retiring.front()
		for i in mini(20,old.get_child_count()):
			old.get_child(-1).free()
		if old.get_child_count()==0:
			retiring.pop_front()
			old.queue_free()
	for i in 5:
		if queue.is_empty(): break
		var id: Vector2i = queue.front()
		if not live.has(id):
			var node = Sector.new()
			world.get_node("Depth").add_child(node)
			node.visible = in_view(id,p)
			node.setup(world,id)
			live[id] = node
			high_water = maxi(high_water,live.size())
		var chunk = live[id]
		chunk.build_row()
		if chunk.row==32:
			loaded += 1
			queue.pop_front()
		if Time.get_ticks_usec()-start>=1200: break
	worst_us = maxi(worst_us,Time.get_ticks_usec()-start)
