extends SceneTree
const Grid = preload("res://rowan_v3/grid.gd")
var failures := 0
var hero:CharacterBody2D

func check(ok:bool,desc:String):
	if not ok:
		failures+=1
		if failures<20: printerr("FAIL ",desc)

func blocked(p:Vector2i,delta:Vector2) -> bool:
	return hero.test_move(Transform2D(0,Vector2(p)*32+Vector2(16,16)),delta,null,0.08,true)

func _initialize():
	change_scene_to_file("res://RowanGreybox.tscn")
	await scene_changed
	var view = current_scene
	hero = view.get_node("Player")
	var csv:FileAccess
	if "--csv" in OS.get_cmdline_user_args():
		csv = FileAccess.open("res://docs/m91/locations.csv",FileAccess.WRITE)
		csv.store_csv_line(["variant","number","location_id","name","width_tiles","depth_tiles","entry_tile_x","entry_tile_y","gate_steps","plaza_steps","planned_use"])
	for i in 3:
		view.build(i)
		await physics_frame
		await physics_frame
		var g = view.grid
		var total := 0
		var plaza := 0
		var near_square = g.fountain+Vector2i.DOWN*6
		for id in g.sites:
			var s = g.sites[id]
			var path = g.nav.get_id_path(g.gate,s.entry)
			check(not path.is_empty(),id+" gate")
			total += path.size()-1
			var local = g.nav.get_id_path(near_square,s.entry)
			check(not local.is_empty(),id+" plaza")
			plaza += local.size()-1
			if csv:
				csv.store_csv_line(["ABC"[i],str(g.sites.keys().find(id)+1),id,s.title,str(s.box.size.x),str(s.box.size.y),str(s.entry.x),str(s.entry.y),str(path.size()-1),str(local.size()-1),s.use])
			for other in g.sites:
				if other!=id: check(not s.box.intersects(g.sites[other].box),id+" "+other)
			for x in [-1,0,1]:
				check(not blocked(s.entry+Vector2i(x,0),Vector2.UP*32),id+" threshold")
			check(blocked(s.entry,Vector2.UP*60),id+" backstop")
			check(blocked(s.entry+Vector2i(2,0),Vector2.UP*32),id+" jamb")
			check(not blocked(s.entry+Vector2i(0,2),Vector2.UP*64),id+" approach")
		check(g.spots.size()==24,"capacity")
		var used := {}
		for p in g.spots:
			check(not used.has(p) and not g.nav.is_point_solid(p),"station "+str(p))
			used[p]=true
		for p in [Vector2i(128,0),Vector2i(255,g.plan.at(228,73).y),Vector2i(255,g.plan.at(228,151).y)]:
			check(not g.nav.get_id_path(g.gate,p).is_empty(),"border "+str(p))
		for path in g.routes+[g.alternate]:
			check(path.size()>1,"route length")
			for j in range(1,path.size()):
				check(not blocked(Vector2i(path[j-1]),(path[j]-path[j-1])*32),"route "+str(path[j]))
		check(blocked(g.fountain+Vector2i.DOWN*4,Vector2.UP*32),"fountain")
		print("ABC"[i]," build us ",view.build_us," mean gate ",float(total)/g.sites.size()," plaza ",float(plaza)/g.sites.size()," bypass ",g.alternate.size()-1," routes ",g.routes.map(func(a):return a.size()-1))
		view.overview = false
		view.visit(0)
		var start := hero.position
		Input.action_press("ui_up")
		for frame in 85: await physics_frame
		Input.action_release("ui_up")
		check(start.y-hero.position.y>109 and start.y-hero.position.y<115,"walk and stop")
		Input.action_press("ui_down")
		for frame in 60: await physics_frame
		Input.action_release("ui_down")
		check(hero.position.y>=start.y,"walk out")
		view.overview = true
	print("Failed ",failures)
	quit(1 if failures else 0)
