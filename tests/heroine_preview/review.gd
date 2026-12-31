extends SceneTree

const Stories=preload("res://daily/heroines/stories.gd")
const VISITS=[[480,"scarlett",3],[600,"selene",5],[720,"lunch",0],[810,"elysia",4]]
var w
var camera=Camera2D.new()
var render=DisplayServer.get_name()!="headless"
var errors:=0

func check(ok,tag):
	if not ok:
		print("FAIL ",tag)
		errors+=1

func wait(n):
	for i in n: await process_frame

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(6)
	w=current_scene
	w.clock.set_process(false)
	w.weather.begin("clear",950)
	w.add_child(camera)
	camera.make_current()
	if render:
		w.get_node("UI/HUD").hide()
		w.get_node("Focus").hide()
	for visit in VISITS: await visit_at(visit)
	if not render: await regression()
	print("Failures ",errors)
	w.queue_free()
	await wait(4)
	quit(errors)

func visit_at(c):
	var id=c[1]
	var group=id=="lunch"
	w.clock.jump(c[0]-w.clock.elapsed_minutes)
	w.life.refresh(true)
	var r=w.life.people["heroine_"+("elysia" if group else id)]
	var focus=r.actor.global_position
	if group: focus+=Vector2(32,0)
	w.hero.position=focus+Vector2(72,32)
	camera.zoom=Vector2(2.5,2.5)
	camera.position=focus+Vector2(12,0)
	w.life.rebuild_active()
	var seen={}
	var captions={}
	var shot=false
	var card=w.life.ambient
	var turns=0
	for tick in (312 if group else 168):
		await process_frame
		if card.visible: captions[card.words.text]=true
		if r.moment.active: seen[r.moment.sprite.frame%6]=true
		if group: turns=maxi(turns,w.life.social.index)
		var pose=tick==96 if group else r.moment.active and r.moment.sprite.frame%6==c[2]
		if render and not shot and card.visible and pose:
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png("res://docs/m943/live/"+id+".png")==OK,id)
			shot=true
	print(id," poses ",seen.size()," lines ",captions.keys())
	check(not render or shot,"capture "+id)
	if group:
		check(turns==4 and captions.size()==4 and w.life.social.cooldown.has("lunch"),"conversation")
	else:
		check(seen.size()==6 and captions.size()==2 and card.seen.get(r.id)==1,"work "+id)

func regression():
	var life=w.life
	var r=life.people.heroine_elysia
	var card=life.ambient
	w.hero.position=r.actor.position+Vector2(0,26)
	await wait(5)
	for down in [true,false]:
		var key=InputEventKey.new()
		key.keycode=KEY_E
		key.pressed=down
		root.push_input(key,true)
	await wait(4)
	check(paused and w.dialogue.active and not r.moment.active and not card.visible,"E interrupt")
	if w.dialogue.active:
		w.dialogue.animated=false
		w.dialogue.close()
	await wait(5)
	check(r.moment.active and not card.visible,"resume without replay")
	w.saves.path="user://review943.sav"
	check(w.saves.write(w),"save")
	var data=w.saves.read(w.saves.path,w)
	check(w.saves.valid(data,w),"valid")
	card.seen.clear()
	life.restore(data.daily)
	await wait(6)
	check(card.seen.size()==3 and not card.visible,"restored")
	data.daily.heard.unknown=1
	check(not life.valid(data.daily),"unknown speaker")
	data.daily.erase("heard")
	check(life.valid(data.daily),"legacy")
	var schedule=life.Schedule
	check(schedule.resolve(r.id,3,970,"clear",false)[0]=="clinic","Wednesday clinic")
	check(schedule.resolve("heroine_scarlett",2,845,"clear",false)[0]=="drill","Tuesday warmup")
	check(schedule.resolve("heroine_selene",1,810,"fog",false)[2]==6,"indoor research")
	check(schedule.resolve("heroine_selene",1,810,"clear",true)[1]=="Meneliti relik raja","world override")
	for variant in [[2,"clear",false,"bread"],[1,"rain",false,"wet"],[1,"storm",false,"wet"],[1,"fog",false,"fog"],[1,"clear",true,"king"]]:
		var theme=Stories.theme(variant[0],variant[1],variant[2])
		check(theme==variant[3],theme)
		for c in VISITS:
			if c[1]=="lunch": continue
			var id="heroine_"+c[1]
			var job=schedule.resolve(id,variant[0],c[0],variant[1],variant[2])
			var expected=["wet","bread","king"].find(theme)
			var script=preload("res://daily/heroines/moments.gd")
			check(job[1]==(script.VARIANTS[id][expected] if expected>=0 else script.ROWS[id][0]),"task "+theme+id)
		for row in Stories.lunch(theme):
			check(card.words.get_theme_font("font").get_string_size(row[1],0,-1,16).x<536,"width")
	w.clock.jump(1440+720-w.clock.elapsed_minutes)
	w.weather.begin("clear",2300)
	life.refresh(true)
	w.hero.position=r.actor.position+Vector2(0,60)
	await wait(6)
	check(life.social.active=="lunch" and card.words.text==Stories.lunch("bread")[0][1],"second day")
	w.weather.begin("storm",2300)
	await wait(4)
	check(not card.visible and life.social.active=="","storm interrupts lunch")

	w.clock.jump(90)
	life.refresh(true)
	w.hero.position=r.actor.position+Vector2(20,27)
	life.rebuild_active()
	await wait(12)
	check(card.visible and card.topic=="wet" and r.moment.active,"storm reading")
	w.crypt_flags["completed"]=true
	w.weather.begin("clear",2500)
	life.refresh(true)
	await wait(8)
	check(card.visible and card.topic=="king" and r.moment.active,"after king")
	w.hero.position=w.town_spawn()
	await wait(5)
	check(not card.visible,"out of range")
