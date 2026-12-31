extends SceneTree

const TITLES={"bara":"Bara   ·   Bengkel pandai besi","rami":"Rami   ·   Memanen gandum","laras":"Laras   ·   Menawarkan apel","mira":"Mira   ·   Memeriksa ramuan","bram":"Bram   ·   Menggulung tali","sari":"Sari   ·   Menghitung koin"}
var failures:=0
var render=DisplayServer.get_name()!="headless"
var w
var camera=Camera2D.new()

func check(ok,label):
	if not ok:
		failures+=1
		print("FAIL ",label)

func wait(n):
	for i in n: await process_frame

func interact():
	for down in [true,false]:
		var key=InputEventKey.new()
		key.keycode=KEY_E
		key.pressed=down
		root.push_input(key,true)
	await wait(3)

func enter(forge):
	w.hero.position=forge.position+Vector2(0,32)
	camera.zoom=Vector2(2,2)
	camera.position=forge.position+Vector2(0,-54)
	w.life.rebuild_active()
	await wait(14)
	check(not forge.inside and forge.roof.modulate.a==1,"closed roof")
	await interact()
	check(forge.door.opened,"door open")
	for axis in ["ui_up","ui_left"]:
		Input.action_press(axis)
		for i in 95:
			await physics_frame
			var pos=w.hero.position-forge.position
			if (pos.y<-77 if axis=="ui_up" else pos.x<-32): break
		Input.action_release(axis)
	await wait(8)
	print("Forge approach ",w.hero.position-forge.position)
	check(forge.inside and forge.roof.modulate.a==0,"entered")
	check(w.get_node("Focus").target==w.life.people.bara.actor,"Bara focus")
	await interact()
	check(paused and w.menu.visible and w.menu.stock.size()>0,"shop")
	if w.menu.visible: w.menu.close()

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(6)
	w=current_scene
	w.clock.set_process(false)
	w.weather.begin("clear",900)
	w.clock.jump((540 if render else 585)-w.clock.elapsed_minutes)
	w.life.refresh(true)
	w.add_child(camera)
	camera.make_current()
	var hud=w.get_node("UI")
	if render:
		for child in hud.get_children():
			if child is CanvasItem: child.hide()
	var title=Label.new()
	title.position.y=336
	title.size.x=640
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color("ffe1a2"))
	title.add_theme_constant_override("outline_size",6)
	hud.add_child(title)
	var ids=TITLES.keys()
	if not render:
		for r in w.life.people.values():
			if not r.featured and not ids.has(r.id): ids.append(r.id)
		check(ids.size()==20,"roster")
	var forge=w.life.town.buildings.forge
	for id in ids:
		var r=w.life.people[id]
		var action=r.work
		title.text=TITLES.get(id,id)
		if id=="bara":
			await enter(forge)
			check(r.actor.position==forge.position+forge.SMITH_POST,"inside forge")
		else:
			w.hero.position=r.actor.position+Vector2(55,26)
			if id=="rami": w.hero.position=r.actor.position+Vector2(-54,-25)
			if id=="laras": w.hero.position=r.actor.position+Vector2(33,22)
			camera.zoom=Vector2(3,3)
			camera.position=r.actor.position+Vector2(15,-17)
			w.life.rebuild_active()
		var shot=false
		var poses={}
		for tick in (144 if id in ["bara","rami","laras"] else 96):
			await process_frame
			if not action.running: continue
			var frame=action.body.frame%action.body.hframes
			poses[frame]=true
			if render and not shot and tick>10 and frame=={"bara":4,"rami":3,"laras":4}.get(id,3):
				await RenderingServer.frame_post_draw
				check(root.get_texture().get_image().save_png("res://docs/m942/live/"+id+".png")==OK,id)
				shot=true
		print(id," ",r.job," poses ",poses.size())
		check(poses.size()==action.body.hframes,id+" sequence")
		check(not render or shot,id+" capture")
		if not render:
			r.actor.set_meta("talk_until",Time.get_ticks_msec()+2000)
			await wait(2)
			check(not action.visible and r.actor.sprite.visible,id+" pause")
			r.actor.remove_meta("talk_until")
			await wait(2)
			check(action.running,id+" resume")
	if not render:
		var bara=w.life.people.bara
		w.hero.position=forge.position+Vector2(30,-56)
		w.life.rebuild_active()
		w.clock.jump(135)
		await wait(6)
		check(not bara.work.visible and bara.prop.visible,"lunch")
		w.clock.jump(45)
		await wait(6)
		check(bara.work.running,"back to forge")
		w.clock.jump(30) # Laras finishes lunch at 13:15.
		w.weather.begin("storm",1100)
		await wait(6)
		check(bara.work.running and not w.life.people.laras.actor.has_meta("shop"),"storm")
		var laras=w.life.people.laras
		w.hero.position=laras.post+Vector2(28,24)
		w.life.rebuild_active()
		await wait(4)
		check(not laras.work.running,"closed stall stops offering")
		w.weather.begin("clear",1200)
		await wait(4)
		check(laras.work.running,"stall resumes")
		w.hero.position=forge.position+Vector2(30,-56)
		w.life.rebuild_active()
		w.clock.jump(285)
		await wait(144)
		print("Departure ",bara.actor.position-forge.position)
		check(not bara.work.visible and bara.actor.position.y>forge.position.y and not bara.actor.has_meta("shop"),"leave at closing")
		var routes=w.life.routes
		check(not routes.grid.is_point_solid(routes.cell(bara.post)),"free smith post")
		w.hero.position=forge.position+Vector2(80,64)
		w.clock.jump(1440+449-w.clock.elapsed_minutes)
		w.life.refresh(true)
		w.clock.jump(1)
		await wait(480)
		print("Arrival ",bara.actor.position-forge.position," ",bara.job)
		check(bara.work.running and bara.actor.position.distance_to(bara.post)<1.1,"morning shift")
		check(not bara.actor.has_meta("shop"),"pre-opening")
		w.clock.jump(30)
		await wait(4)
		check(bara.actor.has_meta("shop"),"shop opens at 08")
	print("Failures ",failures)
	w.queue_free()
	await wait(4)
	quit(failures)
