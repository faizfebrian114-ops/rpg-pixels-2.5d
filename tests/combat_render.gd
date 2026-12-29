extends SceneTree
var a
var h

func frames(n: int):
	for i in n: await process_frame

func shoot(key: String):
	await RenderingServer.frame_post_draw
	var img = root.get_texture().get_image()
	var err = img.save_png("res://docs/m4/"+key+".png")
	assert(err==OK)
	print(key," ",h.position)

func click(p: Vector2):
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = h.get_global_transform_with_canvas().origin+Vector2(0,-18)+p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)

func at(pos: Vector2):
	h.position = pos
	a.fx.camera.force_update_scroll()
	a.fx.camera.reset_smoothing()
	await frames(2)

func _initialize():
	change_scene_to_file("res://PlayableVillage.tscn")
	await frames(4)
	a = current_scene
	h = a.get_node("Depth/Player")
	await shoot("rowan")
	h.position = Vector2(2448,1632)
	h.get_node("Camera2D").reset_smoothing()
	await frames(8)
	await shoot("gate")
	a.get_node("ForestGate").enter()
	await frames(5)
	a = current_scene
	h = a.hero
	await shoot("training")
	await at(Vector2(400,484))
	click(Vector2.RIGHT*100)
	await frames(6)
	await shoot("slash")
	await frames(16)
	await at(Vector2(775,385))
	await frames(12)
	await shoot("skeleton")
	click(Vector2.RIGHT*100)
	await frames(8)
	await shoot("impact")
	await frames(17)
	await at(Vector2(1135,619))
	await frames(13)
	await shoot("wolf")
	await frames(5)
	await shoot("leap")
	await frames(10)
	await shoot("hud")
	quit()
