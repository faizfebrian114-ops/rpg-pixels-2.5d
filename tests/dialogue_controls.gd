extends SceneTree

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await scene_changed
	var w = current_scene
	var d = w.dialogue
	for i in 6: await process_frame
	var cases = 0
	for id in d.places:
		for choice in 3:
			w.bonds.restore({})
			w.hero.stats.hp = 50
			d.begin(id)
			d.animated = false
			assert(d.line[0]=="first" and not d.seen)
			d.command("skip")
			assert(not d.skip)
			d.command("auto")
			for i in 14: d._process(5)
			assert(d.choices and not d.record.met)
			d.choose(choice)
			assert(d.player_turn and d.record.met and d.gain==d.person.options[choice][1])
			for i in 6: d._process(5)
			assert(not d.active and not paused)
			var hp = w.hero.stats.hp
			assert(hp==(70 if choice==0 and id=="heroine_elysia" else 50))
			var points = d.record.affection
			d.begin(id)
			assert(d.line[0] in ["warm","repeat"])
			d.reveal()
			d.advance()
			d.choose(0)
			assert(d.gain==0 and d.record.affection==points and w.hero.stats.hp==hp)
			d.close()
			d.begin(id)
			d.command("skip")
			assert(d.skip)
			d._process(1)
			d._process(1)
			assert(d.choices and not d.skip)
			d.close()
			cases += 1
	w.crypt_flags = {"completed":true,"portal":true,"king.throne":true}
	d.begin("heroine_selene")
	assert(d.lines[0][0]=="after")
	d.close()
	w.pack.gear.Necklace = "undead_heart"
	d.begin("heroine_selene")
	assert(d.lines[0][0]=="relic")
	d.command("speed")
	assert(d.speed==2)
	d.command("debug")
	assert(d.debug)
	d.close()
	assert(not paused)
	print("PASS ",cases," first choices, auto, skip, once, healing, speed, flags and equipped relic")
	# Fixed FPS may finish before the audio thread has mixed the last voice.
	d.sound.set_process(false)
	for player in d.sound.get_children(): player.stop()
	await process_frame
	OS.delay_msec(120)
	quit()
