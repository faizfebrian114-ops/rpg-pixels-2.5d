extends SceneTree

var world
var actor
var focus
var checks := 0
var failed := false

func check(condition: bool, label: String):
	checks += 1
	if not condition:
		failed = true
		push_error(label)

func frames(count: int):
	for i in count:
		await physics_frame

func key(code: Key, held: bool):
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = held
	Input.parse_input_event(ev)
	await frames(2)

func interact():
	await key(KEY_E,true)
	await key(KEY_E,false)

func move(action: String, count: int):
	Input.action_press(action)
	await frames(count)
	Input.action_release(action)
	await frames(2)

func visit(pos: Vector2):
	actor.position = pos
	await frames(3)

func locomotion():
	var start := Vector2(1456,1518)
	for i in 8:
		await visit(start)
		var d := Vector2.DOWN.rotated(-i*PI/4)
		var actions := []
		if d.x>0.5: actions.append("ui_right")
		if d.x< -0.5: actions.append("ui_left")
		if d.y>0.5: actions.append("ui_down")
		if d.y< -0.5: actions.append("ui_up")
		for action in actions: Input.action_press(action)
		await frames(8)
		check(actor.direction==i and actor.moving,"facing "+str(i))
		check(d.dot((actor.position-start).normalized())>0.99,"direction "+str(i))
		check(absf(actor.velocity.length()-121)<0.1,"speed")
		for action in actions: Input.action_release(action)
	for code in [KEY_W,KEY_A,KEY_S,KEY_D]:
		await key(code,true)
		check(actor.moving,"WASD "+str(code))
		await key(code,false)
	await key(KEY_SHIFT,true)
	await key(KEY_D,true)
	check(actor.velocity.length()>200,"sprint")
	await key(KEY_D,false)
	await key(KEY_SHIFT,false)
	await frames(4)
	var row = actor.get_node("Body").frame/8
	await frames(38)
	check(actor.get_node("Body").frame/8 != row,"idle")
	check(actor.shade.frame==actor.get_node("Body").frame,"shadow sync")

func houses():
	for home in world.homes:
		var p: Vector2 = home.position
		await visit(p+Vector2(0,32))
		await move("ui_up",20)
		check(actor.position.y>=p.y+6,"closed "+home.door.caption)
		check(focus.target==home.door,"door focus "+home.door.caption)
		await interact()
		check(home.door.opened,"unlock")
		await move("ui_up",30)
		await frames(11)
		check(home.inside and home.roof.modulate.a<0.01,"enter "+home.door.caption)
		await move("ui_down",43)
		await frames(12)
		check(not home.inside and home.roof.modulate.a>0.99,"leave "+home.door.caption)
		await interact()
		check(not home.door.opened,"close")
		await visit(p+Vector2(40,25))
		await move("ui_up",21)
		check(actor.position.y>p.y,"front wall")
	# Probe the actual face of a piece of furniture from a clear floor position.
	for test in [[0,-29,-37,-60],[2,-50,-33,-61],[3,40,-42,-78]]:
		var origin: Vector2 = world.homes[test[0]].position
		await visit(origin+Vector2(test[1],test[2]))
		await move("ui_up",24)
		check(absf(actor.position.y-origin.y-test[3]-7)<1,"furniture "+str(test[0]))
	for test in [[1,1,47],[4,-1,57]]:
		var origin: Vector2 = world.homes[test[0]].position
		await visit(origin+Vector2(0,-75))
		await move("ui_right" if test[1]==1 else "ui_left",35)
		check(absf(absf(actor.position.x-origin.x)-test[2]+7)<1,"table or bed "+str(test[0]))

func interactions():
	for item in get_nodes_in_group("usable"):
		if item.has_method("install"): continue
		await visit(item.position+Vector2(0,24))
		check(focus.target==item and focus.get_node("Hint").visible,"prompt "+item.caption)
		await interact()
		check(focus.get_node("Message").visible and focus.get_node("Message").text==item.message,"message "+item.caption)
		if item.caption.contains("peti"):
			check(item.opened and item.sprite.texture.resource_path.ends_with("opened.png"),"chest")
			await interact()
			check(focus.get_node("Message").text.contains("sudah"),"reopen")
	await visit(Vector2(1220,1471))
	await move("ui_up",20)
	check(actor.position.y>=1454,"tree")
	await visit(Vector2(1530,1490))
	await move("ui_up",22)
	check(actor.position.y>=1470,"well")

# Check clearance between locations with player-radius probes on an 8 px lattice.
func paths():
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(0,0,400,400)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = actor.get_node("Feet").shape
	query.exclude = [actor.get_rid()]
	var space = actor.get_world_2d().direct_space_state
	for x in 400:
		for y in 400:
			query.transform = Transform2D(0,Vector2(x*8,y*8))
			if not space.intersect_shape(query,1).is_empty():
				grid.set_point_solid(Vector2i(x,y))
	var points = [Vector2(2448,1616),Vector2(2590,1334),Vector2(1460,3140),Vector2(840,2060)]
	for home in world.homes: points.append(home.position+Vector2(0,32))
	for p in points:
		check(not grid.get_id_path(Vector2i(182,190),Vector2i(p/8)).is_empty(),"route "+str(p))

func _initialize():
	change_scene_to_file("res://PlayableVillage.tscn")
	await process_frame
	await frames(3)
	world = current_scene
	actor = world.get_node("Depth/Player")
	focus = world.get_node("Focus")
	check(world.get_node("Depth").y_sort_enabled,"y sort")
	check(world.homes.size()==9,"building count")
	for layer in [world.get_node("Terrain/Dust"),world.get_node("Terrain/Paving")]:
		check(layer.get_used_cells().size()>20,"terrain")
		for tile in layer.get_used_cells():
			assert(layer.get_cell_tile_data(tile).terrain==0)
	paths()
	await locomotion()
	await houses()
	await interactions()
	print("Village checks: ",checks," failed: ",failed)
	quit(1 if failed else 0)
