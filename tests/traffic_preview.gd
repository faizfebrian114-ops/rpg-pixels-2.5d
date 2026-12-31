extends SceneTree
const Traffic=preload("res://daily/traffic.gd")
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
	"before":"01    /    9.4     ·     Jalur lama",
	"after":"02    /    9.4.1     ·     Berpapasan",
	"player":"03    /    9.4.1     ·     Menghindari pemain",
	"opposed":"05    /    9.4.1     ·     Dahulukan yang keluar",
	"door":"04    /    9.4.1     ·     Antrean pintu"
}
var render=DisplayServer.get_name()!="headless"

func run_case(label:String,offsets:Array,goals:Array,hero:Vector2,duration:int):
	var center=w.town_spawn()+Vector2(0,64) if label not in ["door","opposed"] else door
	w.hero.position=center+hero
	w.fx.camera.reset_smoothing()
	min_gap=1000
	largest_step=0
	occupants=0
	policy=Traffic.new()
	movers.clear()
	for i in offsets.size():
		var r=sim.people[["rami","nara","danu"][i]]
		r.actor.position=center+offsets[i]
		r.goal=center+goals[i]
		r.travel(sim)
		r.tier=0
		movers.append(r)
	caption.text=TITLES[label]
	mode=label
	var fps=60 if "--60" in OS.get_cmdline_user_args() else 24
	for tick in duration*fps:
		await process_frame
		if render and tick=={"before":51,"after":51,"player":52,"door":55,"opposed":52}[label]:
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png("res://docs/m941/review/"+label+".png")!=OK: errors+=1
	mode=""
	var arrived=true
	for r in movers:
		if r.walking or r.actor.position.distance_to(r.goal)>1: arrived=false
	print(label," min ",min_gap," max step ",largest_step," door ",occupants," waits ",policy.waits," detours ",policy.detours," arrived ",arrived)
	if label!="before" and (min_gap<18 or largest_step>1 or occupants>1 or not arrived): errors+=1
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
	sim.set_physics_process(false)
	w.clock.set_process(false)
	door=sim.town.entry("house1")
	if "--opposed" in OS.get_cmdline_user_args():
		await run_case("opposed",[Vector2(0,80),Vector2(0,-80)],[Vector2(32,-80),Vector2(0,112)],Vector2(-64,80),10)
	else:
		var starts=[Vector2(-112,0),Vector2(112,0)]
		for label in ["before","after"]:
			await run_case(label,starts,[starts[1],starts[0]],Vector2(0,64),6)
		sim.people.nara.actor.position=sim.people.nara.post
		await run_case("player",[starts[0]],[starts[1]],Vector2.ZERO,6)
		await run_case("door",[Vector2(0,64),Vector2(0,104),Vector2(0,144)],[Vector2(-32,-80),Vector2(32,-80),Vector2(32,-48)],Vector2(-64,80),9)
	current_scene.queue_free()
	for i in 4: await process_frame
	quit(errors)

func _physics_process(dt:float)->bool:
	if mode=="": return false
	policy.free_passages()
	var count=0
	for r in movers:
		var p=r.actor.position
		if mode=="before" or not r.walking or policy.permit(sim,r,movers,dt):
			r.step(sim,dt)
		largest_step=maxf(largest_step,r.actor.position.distance_to(p))
		if r.actor.position.distance_to(door)<30: count+=1
		min_gap=minf(min_gap,r.actor.position.distance_to(w.hero.position))
		for b in movers:
			if r!=b: min_gap=minf(min_gap,r.actor.position.distance_to(b.actor.position))
	if count>occupants: print("door zone ",movers.map(func(m): return [m.id,m.actor.position-door,m.walking])," owner ",policy.passage.values().map(func(m): return m.id))
	occupants=maxi(occupants,count)
	sim.release_doors()
	return false
