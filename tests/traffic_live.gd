extends SceneTree
var last={}
var w
var sim
var movers=[]
var policy
var mode:=""
var min_gap:=1000.0
var largest_step:=0.0
var occupants:=0
var errors:=0
var door:Vector2
var caption=Label.new()
const TITLES={
	"crowd":"01    /    9.4.1     ·     Delapan warga",
	"after":"02    /    9.4.1     ·     Berpapasan",
	"player":"03    /    9.4.1     ·     Menghindari pemain",
	"opposed":"05    /    9.4.1     ·     Dahulukan yang keluar",
	"door":"04    /    9.4.1     ·     Antrean pintu"
}
var render=DisplayServer.get_name()!="headless"

func run_case(label:String,offsets:Array,goals:Array,hero:Vector2,duration:int):
	var center=w.town_spawn()+Vector2(0,64) if label not in ["door","opposed"] else door
	w.hero.position=center+hero
	w.fx.camera.position=Vector2(0,-132) if label=="crowd" else Vector2.ZERO
	w.fx.camera.reset_smoothing()
	min_gap=1000
	largest_step=0
	occupants=0
	policy=sim.traffic
	policy.waits=0
	policy.detours=0
	last.clear()
	for r in movers:
		r.assign(sim,r.job,r.post,true)
	movers.clear()
	for i in offsets.size():
		var r=sim.people[["rami","nara","danu","mira","arno","bram","giri","lila"][i]]
		if label=="crowd":
			offsets[i]=sim.routes.point(sim.routes.nearest(center+offsets[i]))-center
			goals[i]=sim.routes.point(sim.routes.nearest(center+goals[i]))-center
		r.actor.position=center+offsets[i]
		r.assign(sim,r.job,center+goals[i],false)
		last[r]=r.actor.position
		r.tier=0
		movers.append(r)
	sim.rebuild_active()
	caption.text=TITLES[label]
	mode=label
	var fps=60 if "--60" in OS.get_cmdline_user_args() else 24
	var settled=0
	for tick in duration*fps:
		await process_frame
		if movers.all(func(r): return not r.walking): settled+=1
		if settled>fps*0.8: break
		if render and tick=={"crowd":40,"after":51,"player":52,"door":55,"opposed":52}[label]:
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("res://docs/m941/live/"+label+".png")!=OK: errors+=1
	mode=""
	var arrived=true
	for r in movers:
		if r.walking or r.actor.position.distance_to(r.goal)>1:
			arrived=false
			print("late ",r.id," ",r.actor.position-center," ",r.goal-center," ",r.path.slice(0,2))
	print(label," min ",min_gap," max step ",largest_step," door ",occupants," waits ",policy.waits," detours ",policy.detours," arrived ",arrived)
	if (min_gap<18 or largest_step>1 or occupants>1 or not arrived): errors+=1
	if label in ["door","opposed"] and policy.waits==0: errors+=1

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await process_frame
	await process_frame
	w=current_scene
	caption.size=Vector2(640,24)
	caption.position.y=285
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size",14)
	caption.add_theme_color_override("font_color",Color("ffe2a0"))
	caption.add_theme_constant_override("outline_size",5)
	w.get_node("UI").add_child(caption)
	sim=w.life
	assert(sim.people.size()==23 and sim.is_physics_processing())
	w.clock.set_process(false)
	door=sim.town.entry("house1")
	var starts=[]
	var goals=[]
	for i in 8:
		var p=Vector2(-112 if i%2==0 else 112,(i-4)*32)
		starts.append(p)
		goals.append(Vector2(-p.x,p.y))
	await run_case("crowd",starts,goals,Vector2(0,136),15)
	starts=[Vector2(-112,0),Vector2(112,0)]
	await run_case("after",starts,[starts[1],starts[0]],Vector2(0,64),6)
	await run_case("player",[starts[0]],[starts[1]],Vector2.ZERO,6)
	await run_case("door",[Vector2(0,64),Vector2(0,104),Vector2(0,144)],[Vector2(-32,-80),Vector2(32,-80),Vector2(32,-48)],Vector2(-64,80),9)
	await run_case("opposed",[Vector2(0,80),Vector2(0,-80)],[Vector2(32,-80),Vector2(0,112)],Vector2(-64,80),10)
	if not render:
		for r in sim.people.values():
			if r.featured: continue
			for i in 8:
				r.gait.advance(r.actor,Vector2.DOWN.rotated(-PI*i/4))
				if r.gait.heading!=i or not r.gait.sprite.visible: errors+=1
			r.gait.idle(r.actor)
		var a=movers[0]
		w.hero.position=door
		a.actor.position=door+Vector2(0,80)
		a.assign(sim,a.job,door+Vector2(-32,-80),false)
		sim.rebuild_active()
		for i in 360:
			await physics_frame
			if a.actor.position.distance_to(door)<18: errors+=1
		w.hero.position=door+Vector2(-64,80)
		for i in 420: await physics_frame
		print("Door unblocked ",not a.walking," ",a.actor.position-door)
		if a.walking or a.actor.position.distance_to(a.goal)>1: errors+=1
		a.actor.position=door+Vector2(0,40)
		a.assign(sim,a.job,door+Vector2(0,-80),false)
		sim.rebuild_active()
		for i in 6: await physics_frame
		if not policy.passage.values().has(a): errors+=1
		w.clock.jump(720-w.clock.elapsed_minutes)
		if policy.passage.values().has(a) or policy.yielding.has(a): errors+=1
	print("Errors ",errors)
	current_scene.queue_free()
	for i in 4: await process_frame
	quit(errors)

func _physics_process(_dt:float)->bool:
	if mode=="": return false

	var count=0
	for r in movers:
		var p=last[r]
		last[r]=r.actor.position
		largest_step=maxf(largest_step,r.actor.position.distance_to(p))
		if r.actor.position.distance_to(door)<30: count+=1
		min_gap=minf(min_gap,r.actor.position.distance_to(w.hero.position))
		for b in movers:
			if r!=b: min_gap=minf(min_gap,r.actor.position.distance_to(b.actor.position))
	if count>occupants: print("door zone ",movers.map(func(m): return [m.id,m.actor.position-door,m.walking])," owner ",policy.passage.values().map(func(m): return m.id))
	occupants=maxi(occupants,count)

	return false
