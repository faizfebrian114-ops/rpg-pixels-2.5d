extends Node

# Only residents en route to a nearby sheltered spot require physics updates.
var locals := {}
var moving := {}
var hero:Node2D
const SHELTER = ["house1","house2","house3","house4","house5","clinic","workshop"]
const FOG_LINES = {"pier":"Kabut menutup danau. Aku menunda keberangkatan perahu.",
	"post":"Patroli jarak dekat saja sampai kabut terangkat."}

func setup(world):
	hero=world.hero
	for actor in get_tree().get_nodes_in_group("weather_resident"):
		locals[actor.get_meta("site")]={"actor":actor,"home":actor.position,
			"message":actor.message,"caption":actor.caption,"shop":actor.get_meta("shop","")}
	world.weather.changed.connect(apply)
	apply(world.weather.current)

func apply(id:String):
	moving.clear()
	for site in locals:
		var record:Dictionary=locals[site]
		var actor=record.actor
		actor.message=record.message
		actor.caption=record.caption
		if site in SHELTER and not actor.has_meta("resident"):
			var wet := id=="rain" or id=="storm"
			if wet: actor.message="Aku berteduh di teras sampai hujan reda."
			var goal:Vector2=record.home+Vector2(-24,-37) if wet else record.home
			if actor.position!=goal: moving[actor]=goal
		if id=="fog" and site in FOG_LINES: actor.message=FOG_LINES[site]
		if site=="market":
			if id=="storm":
				if actor.has_meta("shop"): actor.remove_meta("shop")
				actor.caption="Bicara · "+actor.name
				actor.message="Kios kututup selama badai. Sari masih buka di toko."
			else: actor.set_meta("shop",record.shop)
	set_physics_process(not moving.is_empty())

func _physics_process(delta):
	for actor in moving.keys():
		var next:Vector2=actor.position.move_toward(moving[actor],delta*38)
		if hero.global_position.distance_to(actor.global_position+next-actor.position)<23: continue
		actor.position=next
		if next==moving[actor]: moving.erase(actor)
	if moving.is_empty(): set_physics_process(false)
