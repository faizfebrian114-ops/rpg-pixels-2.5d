extends SceneTree
const LINES=preload("res://daily/lunch.json")
const Remark=preload("res://daily/remark.gd")
var actors={}
var paths={}
var elapsed:=0.0
var cue:=-1
var remark
var running:=false
var arrived:=false
var output="res://docs/m94/"

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	var w=current_scene
	await process_frame
	w.life.set_physics_process(false)
	w.clock.elapsed_minutes=720
	w.weather.begin("clear",840)
	var town=w.get_node("Depth/Rowan")
	var origin=w.town_spawn()
	w.hero.position=origin+Vector2(8,70)
	w.fx.camera.reset_smoothing()
	var grid=town.grid
	var center:Vector2i=grid.fountain+Vector2i(0,5)
	for i in 3:
		var id=LINES.data[i][0]
		var place=w.dialogue.places[id]
		place.set_physics_process(false)
		var a=place.actor
		if a.get_parent()!=town.depth: a.reparent(town.depth)
		a.gesture(-1)
		actors[id]=a
		var first:Vector2i=center+[Vector2i(-5,0),Vector2i(4,0),Vector2i.ZERO][i]
		var goal:Vector2i=center+[Vector2i(-1,0),Vector2i(1,0),Vector2i.ZERO][i]
		var path=town.route(first,goal)
		print(id," ",path)
		if path.is_empty():
			quit(1)
			return
		a.position=path[0]
		paths[id]=path
	running=true
	for i in 288:
		await RenderingServer.frame_post_draw
		if i in [50,104,165,228]:
			print(i," ",cue," ",root.get_texture().get_image().save_png(output+"preview%d.png"%i))
	running=false
	current_scene.queue_free()
	for i in 4: await process_frame
	quit(0 if cue==2 else 1)

func _physics_process(dt:float) -> bool:
	if not running: return false
	arrived=true
	for id in actors:
		var a=actors[id]
		var p=paths[id]
		if p.size()>1 and a.position.distance_to(p[0])<1: p.remove_at(0)
		a.tick(dt,p[0])
		if a.position.distance_to(p[-1])>1: arrived=false
		elif a.action<0: a.face(0,dt)
	if arrived:
		elapsed+=dt
		var index=mini(2,int(elapsed/2.45))
		if index!=cue:
			if remark:
				remark.get_parent().gesture(-1)
				remark.queue_free()
			cue=index
			var row=LINES.data[cue]
			var a=actors[row[0]]
			a.gesture(int(row[2]))
			remark=Remark.new()
			a.add_child(remark)
			remark.say(a.NAMES[a.actor],row[1],Color(row[3]))
	return false
