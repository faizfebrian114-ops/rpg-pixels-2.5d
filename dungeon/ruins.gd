extends "res://review71/stage.gd"

func install(world,gate):
	position = gate
	y_sort_enabled = true
	hero = world.hero
	rng.seed = 71030
	depth.y_sort_enabled = true
	add_child(depth)
	# The overworld supplies the sky, player and boundaries.
	var mat = surface(preload("res://review71/stone.gdshader"),-3)
	mat.set_shader_parameter("blend_edge",true)
	for key in ["slate","marble","moss","rubble"]:
		mat.set_shader_parameter(key,load(ART+{"moss":"path","rubble":"shards"}.get(key,key)+".png"))
	mat.set_shader_parameter("meadow",preload("res://v2/ground/meadow.png"))
	outside()
	sky.free()
	air = surface(preload("res://review71/air.gdshader"),4)
	haze = get_child(-1)
	add_child(dust)
	dust.z_index = 5
	dust.draw.connect(motes)
	for child in get_children():
		if child is StaticBody2D:
			world.mark(position+child.position,child.get_child(0).shape.size)

func _process(dt):
	if not is_instance_valid(hero) or not is_visible_in_tree(): return
	super(dt)
