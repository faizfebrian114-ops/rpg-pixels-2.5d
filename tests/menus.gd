extends SceneTree

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	for i in 6: await process_frame
	var menu = current_scene.menu
	for resolution in [Vector2i(800,600),Vector2i(1280,720),Vector2i(1024,768),Vector2i(640,384)]:
		root.size = resolution
		for shop in ["","Bara","Sari"]:
			menu.open(shop)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			var bounds = menu.get_viewport_rect()
			assert(bounds.encloses(menu.get_rect()))
			for k in menu.buttons: assert(bounds.encloses(menu.buttons[k]))
			menu.close()
	for item in menu.bag.catalog.values():
		assert(load(item.icon) is Texture2D)
	print("PASS menus and icons")
	quit()
