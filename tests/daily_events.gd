extends SceneTree
var failures:=0
func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	for i in 5: await process_frame
	var w=current_scene
	var life=w.life
	var events=life.social
	events.rng.seed=94
	for entry in [["care",630,"mira"],["market",660,"ayu"],["drill",885,"tegar"]]:
		# Resolve the distant schedule first, then observe from the participants' side.
		w.hero.position=Vector2(128,2352)
		w.fx.camera.reset_smoothing()
		for i in 6: await process_frame
		w.weather.begin("clear",entry[1]+110)
		w.clock.jump(entry[1]-w.clock.elapsed_minutes)
		for id in ["heroine_scarlett","tegar","ayu","laras"]:
			var r=life.people[id]
			print(id," ",r.job," ",r.walking," ",r.actor.position," ",r.goal)
		w.hero.position=life.people[entry[2]].actor.position+Vector2.DOWN*60
		w.fx.camera.reset_smoothing()
		for i in 20:
			if events.active==entry[0]: break
			w.clock.advance(1)
			await physics_frame
		print(entry[0]," ",events.active," ",events.cooldown)
		if events.active!=entry[0]: failures+=1
		w.weather.begin("storm",entry[1]+75)
		for i in 3: await physics_frame
		if events.active!="": failures+=1
		w.weather.begin("clear",entry[1]+120)
		w.clock.advance(1)
		for i in 4: await physics_frame
		if events.active!="": failures+=1
	print("Event failures ",failures)
	quit(failures)
