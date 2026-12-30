# Read the result of coronation.gd in the same test profile.
extends SceneTree

func capture(key):
	for i in 4: await process_frame
	await RenderingServer.frame_post_draw
	var result = root.get_texture().get_image().save_png("res://docs/royal/"+key+".png")
	assert(result==OK)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	for i in 6: await process_frame
	current_scene.saves.path = "user://expedition_test.sav"
	assert(current_scene.resume_game(false)=="")
	await scene_changed
	var w = current_scene
	w.saves.path = "user://gear_preview.sav"
	assert(not w.interior and w.crypt_flags.has("claimed"))
	assert(w.hero.position.distance_to(Vector2(1456,1518))<10)
	w.menu.open()
	w.menu.selected = w.pack.find("fallen_blade")
	await capture("Royal_loot")
	for id in ["fallen_blade","royal_shield","fallen_crown","undead_heart"]:
		assert(w.pack.equip(w.pack.find(id)))
	w.menu.selected = 36
	await capture("Royal_gear")
	w.menu.close()
	await capture("Rowan")
	print("PASS Rowan reload, rewards and equipped gear")
	quit()
