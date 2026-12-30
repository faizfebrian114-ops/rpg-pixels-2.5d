extends Node
const Resident = preload("res://heroines/Resident.tscn")
var person
var actor
var home
var time := 0.0
enum State { GREET, APPROACH, WORK, RETURN }
var state := State.GREET
var task := 0

func install(world,id:String,definition:Dictionary):
	person = definition
	home = world.get_node("Depth/Rowan").homes[person.lot]
	actor = Resident.instantiate()
	actor.actor = person.art
	actor.position = person.get("station",Vector2(0,-72))
	actor.set_meta("speaker",id)
	actor.collision_mask = 3
	home.add_child(actor)
	actor.add_to_group("usable")
	actor.modulate = Color(1.12,1.1,1.08)

func _physics_process(delta):
	warm(home.player.global_position.distance_squared_to(actor.global_position)<220*220)
	if not home.inside: return
	time += delta
	var stop:Vector2 = person.stops[task]
	match state:
		State.GREET:
			actor.face(0,delta)
			actor.tick(delta,actor.home)
			if time>=4.8:
				state = State.APPROACH
				time = 0
		State.APPROACH,State.RETURN:
			var target:Vector2 = stop if state==State.APPROACH else actor.home
			actor.tick(delta,target)
			if actor.position.distance_to(target)<1:
				time = 0
				if state==State.APPROACH:
					state = State.WORK
					actor.gesture(person.work[task])
				else:
					state = State.GREET
					task = 0
			elif time>5 and state==State.APPROACH:
				# If the player blocks a station, abandon that visit.
				state = State.RETURN
				time = 0
		State.WORK:
			actor.tick(delta,stop)
			if time>=2.8:
				actor.gesture(-1)
				task += 1
				state = State.RETURN if task==person.work.size() else State.APPROACH
				task %= person.work.size()
				time = 0

var cached := []
var loading := []
var warming := false

func warm(nearby:bool):
	if nearby and not warming:
		warming = true
		for suffix in [".png","_faces.png","_extra.png"]:
			var path = "res://portraits/art/"+person.name.to_lower()+suffix
			if ResourceLoader.load_threaded_request(path)==OK:
				loading.append(path)
	for path in loading.duplicate():
		if ResourceLoader.load_threaded_get_status(path)!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			cached.append(ResourceLoader.load_threaded_get(path))
			loading.erase(path)
	if not nearby and loading.is_empty():
		cached.clear()
		warming = false

func _exit_tree():
	# Pair every successful request with a get, including fast reloads.
	for path in loading:
		ResourceLoader.load_threaded_get(path)
	loading.clear()
	cached.clear()
