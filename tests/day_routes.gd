extends SceneTree
var errors:=0
var w
func wait(n):
	for i in n: await process_frame

func check(ok:bool,label:String):
	print("PASS " if ok else "FAIL ",label)
	if not ok: errors+=1

func tap(key):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=key
		e.pressed=down
		root.push_input(e,true)

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(6)
	w=current_scene
	var t=w.get_node("Depth/Rowan")
	var sim=w.life
	w.hero.position=t.entry("selene")+Vector2(60,92)
	w.fx.camera.reset_smoothing()
	var sel=sim.people.heroine_selene
	var start=sel.actor.position
	w.clock.jump(60)
	var opened=false
	var jump=false
	for i in 370:
		await physics_frame
		if sel.actor.position.distance_to(start)>2: jump=true
		start=sel.actor.position
		if not t.buildings.selene.door.sprite.visible:
			opened=true
			if t.buildings.selene.door.blocker.collision_layer!=1: jump=true
	check(opened and t.buildings.selene.door.sprite.visible and not t.buildings.selene.door.opened and sel.actor.position.y>t.entry("selene").y+32 and not jump,"exit home, door restores, no jump")
	w.hero.position=t.counters.lab.position+Vector2.DOWN*24
	await wait(5)
	tap(KEY_E)
	var minute=w.clock.elapsed_minutes
	await wait(10)
	check(paused and w.menu.visible and w.menu.stock.size()==2 and w.clock.elapsed_minutes==minute,"shop open, clock held")
	w.menu.close()
	w.clock.jump(721)
	await wait(5)
	tap(KEY_E)
	check(not paused and "tutup" in w.get_node("Focus").get_node("Message").text,"closed alchemy prompt")
	w.hero.position=t.entry("house1")+Vector2(-16,50)
	w.fx.camera.reset_smoothing()
	w.clock.jump(30)
	w.weather.begin("clear",1450)
	await wait(8)
	var a=sim.people.rami
	var b=sim.people.nara
	var door=t.entry("house1")
	a.actor.position=door+Vector2(0,80)
	b.actor.position=door+Vector2(0,112)
	a.travel(sim)
	b.travel(sim)
	await wait(450)
	print("shared ",a.actor.position," ",a.goal," ",b.actor.position," ",b.goal)
	check(not a.walking and not b.walking and a.actor.position.distance_to(b.actor.position)>18,"two residents one door")
	w.clock.jump(1440-w.clock.elapsed_minutes)
	check(w.clock.day==2 and w.clock.minute==0,"midnight")
	print("Day routes failures ",errors)
	quit(errors)
