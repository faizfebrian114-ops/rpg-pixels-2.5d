# Run twice, first with -- --write and then with -- --read.
extends SceneTree
func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	for i in 5: await process_frame
	var world = current_scene
	var save = world.saves
	save.path = "user://restart_m6.sav"
	if "--write" in OS.get_cmdline_user_args():
		world.pack.grant({"Gold":72,"Tulang":3})
		world.pack.equip(world.pack.find("leather_armor"))
		world.hero.stats.hp = 66
		assert(save.write(world))
		print("PASS restart write")
	elif "--read" in OS.get_cmdline_user_args():
		world.menu.open()
		world.menu.execute("Lanjut")
		world.menu.execute("Ya")
		await scene_changed
		assert(current_scene.hero.stats.hp==66 and current_scene.hero.defense==3)
		assert(current_scene.pack.count("skeleton_bone")==3 and current_scene.pack.gold==72)
		DirAccess.remove_absolute(save.path)
		print("PASS restart read")
	quit()
