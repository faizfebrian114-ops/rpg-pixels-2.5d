# Single take. No assignment to camera, player position or game stats.
extends "res://tests/combat_movie.gd"
const ROUTE = [
	Vector2(1648, 1520),
	Vector2(1696, 1472),
	Vector2(1784, 1472),
	Vector2(1848, 1440),
	Vector2(2232, 1440),
	Vector2(2240, 1568),
	Vector2(2272, 1584),
	Vector2(2344, 1584),
	Vector2(2360, 1640),
	Vector2(2448, 1640),
	Vector2(2448, 1552),
	Vector2(2512, 1504),
	Vector2(2584, 1504),
	Vector2(2648, 1528),
	Vector2(2744, 1432),
	Vector2(2744, 1400),
	Vector2(2816, 1328),
	Vector2(2880, 1296),
	Vector2(2912, 1272),
	Vector2(3016, 1264),
	Vector2(3096, 1184),
	Vector2(3248, 1184),
	Vector2(3430, 1168)]
var failed := false
var last: Vector2
var cam: Camera2D
var last_camera: Vector2
var largest := 0.0
var camera_step := 0.0

func monitor():
	if not is_instance_valid(h): return
	largest = maxf(largest,h.position.distance_to(last))
	camera_step = maxf(camera_step,cam.get_screen_center_position().distance_to(last_camera))
	last = h.position
	last_camera = cam.get_screen_center_position()
	if h!=arena.hero or h.get_viewport().get_camera_2d()!=cam or current_scene!=arena or largest>4 or camera_step>12 or not arena.stream.ready_at(Vector2i(h.position/1024)):
		failed = true

func leg(p: Vector2,run: bool):
	await walk(p,run)
	if p.distance_to(h.position)>12:
		push_error("Blocked on way to "+str(p))
		failed = true

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await hold(8)
	arena = current_scene
	h = arena.hero
	cam = arena.fx.camera
	last = h.position
	last_camera = cam.get_screen_center_position()
	physics_frame.connect(monitor)
	for point in ROUTE: await leg(point,true)
	var target
	for m in arena.foes:
		if m.spec.kind=="slime" and m.position.distance_to(h.position)<250: target = m
	if not target:
		push_error("Slime missing")
		quit(1)
		return
	for i in 140:
		if not target.stats.hp: break
		if h.position.distance_to(target.position)<45:
			if i%4==0: slash(target)
		elif i>56: Input.action_press("ui_right")
		await hold(1)
		Input.action_release("ui_right")
	if target.stats.hp: failed = true
	print("Slime HP ",target.stats.hp," player HP ",h.stats.hp)
	await leg(target.position,false)
	await hold(20)
	if not short_route():
		var trail := [Vector2(3650,1170),Vector2(4048,1424),Vector2(4460,1328)]
		for point in trail: await leg(point,true)
		await hold(22)
		for i in [1,0]: await leg(trail[i],true)
	for i in range(ROUTE.size()-1,-1,-1): await leg(ROUTE[i],i%3!=0)
	await leg(Vector2(1456,1518),false)
	await hold(16)
	print("Return ",h.position," loot ",arena.bag," max tick ",largest," camera ",camera_step," failed ",failed)
	physics_frame.disconnect(monitor)
	failed = failed or not arena.bag.has("Slime gel")
	await finish_trip()
	OS.delay_msec(400)
	quit(1 if failed else 0)

func short_route(): return false

func finish_trip(): pass
