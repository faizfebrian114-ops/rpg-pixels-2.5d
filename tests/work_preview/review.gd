extends SceneTree

const Action=preload("action.gd")
const TITLES={"bara":"Bara   ·   Menempa besi","rami":"Rami   ·   Memanen gandum","laras":"Laras   ·   Menawarkan apel"}
const SHOT={"bara":4,"rami":3,"laras":4}
var failures:=0
var render=DisplayServer.get_name()!="headless"

func check(ok,label):
	if not ok:
		failures+=1
		print("FAIL ",label)

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	for i in 6: await process_frame
	var w=current_scene
	w.clock.set_process(false)
	w.weather.begin("clear",900)
	w.life.refresh(true)
	var camera=Camera2D.new()
	w.add_child(camera)
	camera.zoom=Vector2(3,3)
	camera.make_current()
	var hud=w.get_node("UI")
	for child in hud.get_children():
		if child is CanvasItem: child.hide()
	var title=Label.new()
	title.position.y=336
	title.size.x=640
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color("ffe1a2"))
	title.add_theme_constant_override("outline_size",6)
	hud.add_child(title)
	for id in TITLES:
		var r=w.life.people[id]
		if id=="rami": r.actor.position=w.life.town.entry("farm")+Vector2(-67,114)
		var action=Action.new()
		action.setup(r)
		title.text=TITLES[id]
		w.hero.position=r.actor.position+Vector2(-54,-25) if id=="rami" else r.actor.position+Vector2(65,24)
		if id=="laras": w.hero.position=r.actor.position+Vector2(37,5)
		camera.position=r.actor.position+Vector2(15,-17)
		w.life.rebuild_active()
		var shot=false
		var start=Time.get_ticks_usec()
		for tick in (108 if "--quick" in OS.get_cmdline_user_args() else 204):
			await process_frame
			if render and not shot and action.running and action.body.frame%6==SHOT[id]:
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png("res://docs/m942/"+id+".png")==OK,id)
				shot=true
		print(id," ",r.job," poses ",action.seen.size()," cycles ",action.cycles," time ms ",(Time.get_ticks_usec()-start)/1000)
		check(action.seen.size()==6 and action.cycles>=1,id+" sequence")
		check(not render or shot,id+" capture")
		if not render:
			r.actor.set_meta("talk_until",Time.get_ticks_msec()+2000)
			await process_frame
			check(not action.visible and r.actor.sprite.visible,id+" pause")
			r.actor.remove_meta("talk_until")
			await process_frame
			check(action.running,id+" resume")
			r.assign(w.life,["home","Tidur",-1],r.post+Vector2(0,45),false)
			await process_frame
			check(not action.visible,id+" leave")
		action.stop()
		action.queue_free()
	print("Failures ",failures)
	w.queue_free()
	for i in 4: await process_frame
	quit(failures)
