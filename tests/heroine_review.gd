extends SceneTree
var scene
var seen := [{},{},{}]
var actions := [{},{},{}]

func _initialize():
	scene = preload("res://HeroinePreview.tscn").instantiate()
	root.add_child.call_deferred(scene)
	check.call_deferred()

func snap(key:String):
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.save_png("res://docs/m81/sprites/"+key+".png")==OK)

func check():
	await process_frame
	var last := -1
	var captured := {}
	for frame in 1100:
		await process_frame
		if last!=scene.stage:
			print("stage ",scene.stage," ",scene.cast[0].position)
			if last==10:
				break
			last = scene.stage
		for i in 3:
			var r = scene.cast[i]
			assert(r.body.frame==r.shade.frame)
			if r.busy:
				seen[i][r.direction]=true
			if r.body.frame>=48 and r.body.frame<68:
				actions[i][r.body.frame]=true
		if scene.age>(1.28 if last>=7 else 0.9) and not captured.has(last):
			captured[last]=true
			await snap(["normal","zoom","walk","talk","wave","happy","shy","work1","work2","work3","work4"][last])
	print(seen,actions)
	assert(captured.size()==11)
	for i in 3:
		var r = scene.cast[i]
		assert(seen[i].size()==8 and actions[i].size()==18)
		assert(r.position.distance_to(r.home)<1)
		assert(scene.hero.test_move(Transform2D(0,r.position+Vector2.DOWN*21),Vector2.UP*16))
	assert(scene.hero.get_parent().y_sort_enabled)
	scene.automatic=false
	scene.hero.position=scene.cast[0].position+Vector2.DOWN*20
	var e := InputEventKey.new()
	e.keycode=KEY_E
	e.pressed=true
	scene._unhandled_key_input(e)
	assert(scene.cast[0].action==0 and scene.cast[1].action==-1)
	print("PASS movement, arrival, gestures, collision, depth settings, interaction")
	quit()
