extends SceneTree

const OUT="res://docs/m93/"
var w
func wait(n:int):
	for i in n: await process_frame

func shot(id:String):
	await RenderingServer.frame_post_draw
	var error=root.get_texture().get_image().save_png(OUT+id+".png")
	print(id," ",w.weather.current," drops ",w.atmosphere.veil.drops," status ",error)
	if error!=OK: quit(1)

func bench():
	for run in [["clear",2],["storm",2],["storm",1],["storm",0],["fog",2]]:
		w.atmosphere.veil.quality=run[1]
		w.weather.begin(run[0],900)
		w.weather.fade(4)
		await wait(12)
		var start=Time.get_ticks_usec()
		await wait(45)
		var ms=(Time.get_ticks_usec()-start)/45000.0
		print(run," ms ",ms," fps ",1000/ms," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			" tex MiB ",Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)/1048576.0,
			" static MiB ",Performance.get_monitor(Performance.MEMORY_STATIC)/1048576.0)

func _initialize():
	var start=Time.get_ticks_msec()
	var legacy="--legacy" in OS.get_cmdline_user_args()
	change_scene_to_file("res://OpenWorld.tscn" if legacy else "res://RowanV3.tscn")
	await scene_changed
	print("scene ms ",Time.get_ticks_msec()-start)
	w=current_scene
	if legacy:
		await wait(12)
		var sample=Time.get_ticks_usec()
		await wait(45)
		print("8.1 OpenWorld ms ",(Time.get_ticks_usec()-sample)/45000.0)
		current_scene.queue_free()
		await wait(4)
		quit()
		return
	w.hero.position=w.town_spawn()+Vector2(61,24)
	w.fx.camera.reset_smoothing()
	w.clock.jump(240)
	w.atmosphere.veil.quality=2
	if "--bench" in OS.get_cmdline_user_args():
		await bench()
	else:
		for id in ["clear","rain","storm","fog","clear"]:
			w.weather.begin(id,900)
			await wait(28 if id=="clear" and w.weather.blend==1 else 116)
			await shot(id)
		var town=w.get_node("Depth/Rowan")
		w.hero.position=town.entry("house1")+Vector2(-23,78)
		w.fx.camera.reset_smoothing()
		await wait(15)
		await shot("porch")
		w.weather.begin("rain",840)
		await wait(115)
		await shot("shelter")
	current_scene.queue_free()
	await wait(4)
	quit()
