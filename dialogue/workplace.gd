extends Node
const Resident = preload("res://heroines/Resident.tscn")
const Sheet = preload("res://dialogue/furnishings.png")
var person
var actor
var home
var time := 0.0
var last := -1

func install(world,id:String,definition:Dictionary):
	person = definition
	home = world.get_node("Depth/Rowan").homes[person.lot]
	for item in person.room:
		var sprite := Sprite2D.new()
		sprite.texture = Sheet
		sprite.hframes = 3
		sprite.vframes = 3
		sprite.frame = item[0]
		sprite.offset.y = -200
		sprite.position = Vector2(item[1],item[2])
		sprite.scale = Vector2.ONE*([58,44,59,41,55,44,59,51,40][item[0]]/418.0)
		home.add_child(sprite)
		VillageArt.block(home,sprite.position-Vector2(0,item[4]*0.5),Vector2(item[3],item[4]))
	if person.get("rack",false):
		home.furniture("weapons",32,-90,48,13)
	VillageArt.light(home,Vector2(-55,-103),0.5)
	actor = Resident.instantiate()
	actor.actor = person.art
	actor.position = person.get("station",Vector2(0,-72))
	actor.set_meta("speaker",id)
	actor.collision_mask = 3
	home.add_child(actor)
	actor.add_to_group("usable")
	world.mark(actor.global_position,Vector2(12,12))

func _physics_process(delta):
	warm(home.player.global_position.distance_squared_to(actor.global_position)<220*220)
	if not home.inside: return
	time += delta
	var beat := int(time/3.5)
	if beat!=last:
		last = beat
		actor.gesture(-1 if beat%2==0 else person.work[(beat/2)%person.work.size()])
	actor.tick(delta,actor.home)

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
