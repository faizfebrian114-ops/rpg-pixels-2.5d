# Run --write on c917299, then --read on 7.1 in the same test profile.
extends SceneTree

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	for i in 4: await process_frame
	var w = current_scene
	w.saves.path = "user://royal_legacy.sav"
	if "--write" in OS.get_cmdline_user_args():
		w.hero.position = Vector2(11920,1000)
		w.crypt_flags = {"key":true,"iron":true,"elite":true,"sanctuary":true}
		w.enter_crypt()
		w.hero.position = w.interior.pos(52,39)
		w.pack.grant({"Gold":96})
		w.pouch(w.interior.pos(50,39),{"Gold":7},false)
		assert(w.saves.write(w))
		print("PASS M7 write")
	else:
		var data = w.saves.read(w.saves.path,w)
		assert(not data.crypt.has("id"))
		w.resume_game(false)
		await scene_changed
		for i in 4: await physics_frame
		w = current_scene
		assert(w.hero.position==w.interior.pos(52,39) and w.pack.gold==96)
		assert(w.crypt_flags.has("elite") and not w.interior.gates.has("iron"))
		assert(w.ground_inside().size()==1 and w.interior.boss.hp==1200)
		assert(not w.interior.portal.active)
		print("PASS M7 read, checkpoint, loot, elite and gate")
		w.interior.score.stop()
		OS.delay_msec(350)
		for i in 6: await process_frame
	quit()
