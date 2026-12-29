extends SceneTree

func _initialize():
	change_scene_to_file("res://AssetPreviewV2.tscn")
	await process_frame
	await process_frame
	var world = current_scene
	var actor = world.hero
	for pair in [["village",970,886],["inside",880,753],["forest",1776,981],["kitchen",1392,640]]:
		actor.position = Vector2(pair[1],pair[2])
		await create_timer(0.35).timeout
		await RenderingServer.frame_post_draw
		var screenshot = root.get_texture().get_image()
		assert(screenshot.save_png("res://docs/"+pair[0]+".png")==OK)
	print(world.get_node("Dust").get_used_cells().size())
	quit()
