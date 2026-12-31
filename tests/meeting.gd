extends SceneTree

var w
var render:bool=DisplayServer.get_name()!="headless"
var saved={}
func wait(n):
	for i in n: await process_frame

func shot(id:String):
	if not render or saved.has(id): return
	saved[id]=true
	await RenderingServer.frame_post_draw
	print(id," PNG ",root.get_texture().get_image().save_png("res://docs/m94/"+id+".png"))

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	w=current_scene
	await wait(10)
	var sim=w.life
	w.hero.position=w.town_spawn()+Vector2(8,70)
	w.fx.camera.reset_smoothing()
	w.weather.begin("clear",850)
	w.clock.jump(719-w.clock.elapsed_minutes)
	await wait(8)
	var fps=24 if render else 60
	for tick in 30*fps:
		await process_frame
		if tick==fps*12: await shot("approach")
		if sim.social.active=="lunch": await shot("talk"+str(sim.social.index))
		if tick%(fps*4)==0:
			print("t ",tick/fps," retries ",sim.retries," events ",sim.social.observed)
			for id in w.dialogue.places:
				var r=sim.people[id]
				print(id," ",r.actor.position," ",r.job," left ",r.path.size())
	print("Lunch ",sim.social.cooldown)
	var ok=sim.social.cooldown.has("lunch")
	current_scene.queue_free()
	await wait(4)
	quit(0 if ok else 1)
