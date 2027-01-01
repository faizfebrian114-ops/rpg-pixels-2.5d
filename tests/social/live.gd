extends SceneTree

const Session=preload("res://social/session.gd")
const Progress=preload("res://social/progress.gd")
const E="heroine_elysia"
const S="heroine_scarlett"
const L="heroine_selene"
var render=DisplayServer.get_name()!="headless"
var checks=0
var errors=0
var w
var panel
var path="user://social_96_%d.sav"%OS.get_process_id()

func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func wait(n):
	for i in n: await process_frame

func bind():
	w=current_scene
	w.saves.path=path
	panel=w.social_panel
	w.dialogue.animated=false

func tap(key):
	for flag in [true,false]:
		var ev=InputEventKey.new()
		ev.keycode=key
		ev.pressed=flag
		root.push_input(ev,true)

func select(item):
	var target=panel.choices.find(item)
	check(target>=0,"available "+item+" "+str(panel.choices))
	if target<0: return
	for step in posmod(target-panel.selected,panel.choices.size()): tap(KEY_DOWN)
	tap(KEY_ENTER)

func shot(name):
	if not render: return
	await wait(7)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/m96/live/"+name+".png")==OK,name)

func near_actor(id):
	var actor=w.life.people[id].actor
	w.hero.position=actor.global_position+Vector2(0,24)
	w.fx.camera.reset_smoothing()
	await wait(5)
	check(w.get_node("Focus").target==actor,"focus "+id)
	tap(KEY_E)
	await wait(2)

func answer():
	for i in 20:
		if w.dialogue.choices: break
		w.dialogue.advance()
	w.dialogue.choose(0)
	w.dialogue.close()

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	bind()
	await wait(8)
	var old=w.saves.capture(w)
	for rec in old.relationships.values(): rec.personal.erase("social")
	old.relationships[L].met=true
	old.relationships[L].stage="Friend"
	old.relationships[L].personal.talk_day=1
	check(w.saves.valid(old,w),"legacy accepted")
	w.bonds.restore(old.relationships)
	check(w.bonds.records[L].personal.social.last.talk==1 and w.bonds.records[L].stage=="Friend","legacy rank")
	w.weather.begin("clear",710)
	await near_actor(E)
	check(w.dialogue.active and w.dialogue.line[0]=="first","first meeting")
	answer()
	await wait(3)
	var record=w.bonds.records[E]
	check(record.met and record.stage=="Stranger","first threshold")
	var original=record.affection
	await near_actor(E)
	check(paused and panel.visible,"social panel")
	select("talk")
	check(w.dialogue.active and not panel.visible,"VN handoff")
	answer()
	check(record.affection==original,"no farm")
	w.pack.gold=500
	for id in Progress.GOODS:
		check(w.pack.buy("Sari",id),"buy "+id)
	record.affection=42
	record.trust=16
	record.stage="Friend"
	await near_actor(E)
	await shot("elysia")
	var other=w.bonds.records[L].duplicate(true)
	if render:
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT
		click.pressed=true
		click.position=Vector2(360,225)
		root.push_input(click,true)
		check(panel.gift,"mouse gift")
	else: select("gift")
	await shot("gifts")
	for i in 6: tap(KEY_DOWN)
	check(panel.first>0,"scroll")

	select("bouquet")
	check(record.affection==48 and record.stage=="Friend" and w.pack.count("bouquet")==0,"gift gate")
	check(other==w.bonds.records[L],"other unchanged")
	await shot("thanks")
	select("gift")
	check(record.personal.social.gifts.size()==1,"gift limit")
	select("help")
	check(record.stage=="Close Friend" and record.events.helped,"help")
	await shot("friend")
	tap(KEY_ESCAPE)
	check(not paused and not panel.visible,"close")
	var data=w.saves.capture(w)
	check(w.saves.valid(data,w),"valid log")
	data.relationships[E].personal.social.gifts[0].points=99
	check(not w.saves.valid(data,w),"bad gift")
	w.hero.position=w.life.town.entry("player")+Vector2(0,50)
	w.fx.camera.reset_smoothing()
	await wait(5)
	w.weather.begin("clear",850)
	w.clock.jump(750-w.clock.minute)
	await wait(5)
	w.life.social.stop()
	w.life.social.last_check=floori(w.clock.elapsed_minutes)
	await near_actor(E)
	var bread=w.pack.count("bread")
	select("meal")
	check(w.pack.count("bread")==bread-1 and w.housing.until.has("bread"),"share bread")
	select("meal")
	check(w.pack.count("bread")==bread-1,"meal cooldown")
	select("date")
	check(record.personal.social.has("outing") and record.personal.social.dates.is_empty(),"date pending")
	tap(KEY_ESCAPE)
	await wait(8)
	var actor=w.life.people[E].actor
	var start=actor.position
	await wait(14)
	check(actor.position.distance_to(start)>1,"guide moves")
	check(w.saves.write(w),"save trip")
	check(w.resume_game(false)=="","reload")
	await scene_changed
	bind()
	await wait(6)
	record=w.bonds.records[E]
	check(record.personal.social.has("outing") and record.personal.social.gifts.size()==1,"trip and gift on load")
	var motion=w.life.people[E]
	check(motion.job[0]=="pier","route resumed")
	if render:
		# Fast forward travel in the screenshot run only.
		motion.actor.global_position=motion.goal
		motion.arrive(w.life)
	else:
		for tick in 6800:
			if not motion.walking: break
			await physics_frame
	check(not motion.walking and motion.actor.position.distance_to(motion.goal)<8,"pier arrival")
	await near_actor(E)
	select("finish")
	check(record.personal.social.dates.size()==1 and record.acceptance.get("date",false),"date confirmed")
	await shot("lake")
	tap(KEY_ESCAPE)
	var sc=w.bonds.records[S]
	sc.met=true
	sc.stage="Close Friend"
	sc.affection=49
	sc.trust=20
	sc.events.helped=true
	w.weather.begin("rain",w.clock.minute+110)
	w.life.refresh(true)
	await wait(3)
	await near_actor(S)
	select("date")
	check("Cuaca buruk" in panel.reply and sc.affection==49,"rain")
	await shot("rain")
	tap(KEY_ESCAPE)
	w.clock.jump(1440-w.clock.minute+735)
	w.weather.begin("clear",floori(w.clock.elapsed_minutes)+120)
	w.life.refresh(true)
	await wait(3)
	var sel=w.bonds.records[L]
	sel.stage="Love Interest"
	sel.affection=85
	sel.trust=52
	sel.events.helped=true
	sel.acceptance.date=true
	await near_actor(L)
	select("sweet")
	check(sel.stage=="Love Interest" and sel.personal.social.last.has("sweet"),"no auto confession")
	await shot("selene")
	tap(KEY_ESCAPE)
	if not render:
		w.clock.jump(110)
		w.weather.begin("clear",floori(w.clock.elapsed_minutes)+120)
		w.life.refresh(true)
		await near_actor(L)
		select("walk")
		check(sel.personal.social.has("outing"),"walk starts")
		tap(KEY_ESCAPE)
		w.weather.begin("storm",floori(w.clock.elapsed_minutes)+90)
		check(not sel.personal.social.has("outing") and not sel.personal.social.last.has("walk"),"storm cancels walk")
		w.weather.begin("clear",floori(w.clock.elapsed_minutes)+120)
		w.life.refresh(true)
		await near_actor(L)
		select("walk")
		tap(KEY_ESCAPE)
		var guide=w.life.people[L]
		for tick in 7000:
			if not guide.walking: break
			await physics_frame
		check(guide.job[0]=="stroll" and guide.actor.global_position.distance_to(guide.goal)<8,"garden arrival")
		await near_actor(L)
		select("finish")
		check(sel.personal.social.last.get("walk")==w.clock.day,"walk complete")
		tap(KEY_ESCAPE)
		check(w.saves.write(w),"save histories")
		var saved=w.saves.read(path,w)
		check(saved.relationships[E].personal.social.dates.size()==1,"persist dates")
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("Social live ",checks," checks, ",errors," failures")
	quit(int(errors>0))
