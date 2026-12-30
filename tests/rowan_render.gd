extends SceneTree
func _initialize():
	change_scene_to_file("res://RowanGreybox.tscn")
	await scene_changed
	root.size = Vector2i(2048,1536)
	var view = current_scene
	for i in 3:
		view.build(i)
		await capture("ABC"[i])
	if "--bench" in OS.get_cmdline_user_args():
		var start := Time.get_ticks_usec()
		for i in 60: await RenderingServer.frame_post_draw
		print("C ms/frame ",(Time.get_ticks_usec()-start)/60000.0)
	view.build(1)
	view.overview = false
	for i in [0,2,4,10]:
		view.visit(i)
		await capture(view.grid.sites.keys()[i])
	quit()

func capture(id):
	for n in 4: await RenderingServer.frame_post_draw
	var image = root.get_texture().get_image()
	print(id,image.get_size())
	assert(image.save_png("res://docs/m91/"+id+".png")==OK)
