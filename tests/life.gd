extends SceneTree
var failures:=0
var checks:=0
func check(ok:bool,tag:String):
	checks+=1
	if not ok:
		print("FAIL ",tag)
		failures+=1
func wait(n):
	for i in n: await process_frame
func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(10)
	var w=current_scene
	var sim=w.life
	print("Registered ",sim.people.keys())
	check(sim.people.size()==23,"population")
	var t=w.get_node("Depth/Rowan")
	var schedule=sim.Schedule
	for id in sim.people:
		var r=sim.people[id]
		for row in schedule.ROUTINES.data[schedule.PEOPLE.data[id][4]]:
			var p=sim.routes.destination(id,row[1],r.slot)
			var path=sim.routes.path(w.town_spawn(),p)
			check(path.size()>0,id+" "+row[1]+" "+str(p))
	print("routes ",sim.routes.queries," us ",sim.routes.usec)
	for site in schedule.HOURS:
		var window=schedule.HOURS[site]
		var start=window[0]*60
		var end=window[1]*60
		check(schedule.notice(site,start,"clear")=="",site+" start")
		check(schedule.notice(site,end-1,"clear")=="",site+" final minute")
		if start>0: check(schedule.notice(site,start-1,"clear")!="",site+" early")
		if end<1440: check(schedule.notice(site,end,"clear")!="",site+" closed")
	check(schedule.resolve("heroine_elysia",6,980,"clear",false)[0]=="clinic","Saturday")
	check(schedule.resolve("heroine_selene",1,845,"clear",true)[1]=="Meneliti relik raja","relic")
	check(schedule.resolve("heroine_scarlett",1,320,"clear",false)[2]==6,"drill")
	check(schedule.resolve("rami",7,875,"clear",false)[0]=="garden","Sunday")
	check(schedule.resolve("heroine_elysia",1,970,"rain",false)[0]=="work","rain")
	check(schedule.resolve("heroine_scarlett",1,400,"fog",false)[0]=="drill","fog")
	check(t.counters.lab.use(w.hero).contains("tutup") and not paused,"closed lab")
	for site in t.counters:
		var desk=t.counters[site]
		w.hero.position=desk.position+Vector2(0,24)
		await wait(4)
		check(w.get_node("Focus").target==desk,"counter focus "+site)
	w.hero.position=w.town_spawn()+Vector2(8,70)
	w.fx.camera.reset_smoothing()
	w.clock.jump(120)
	w.weather.begin("clear",835)
	for site in ["lab","inn","forge","store"]:
		t.counters[site].use(w.hero)
		check(paused and w.menu.stock.size()>=2,site+" trade")
		if site=="lab": check(w.menu.stock.size()==2,site+" filtered")
		if site=="inn":
			var offerings=w.menu.stock.duplicate()
			offerings.sort()
			check(offerings==["apple","bread","soup","steak","tea"],"tavern menu")
		w.menu.close()
	w.clock.jump(120)
	await wait(150)
	var r=sim.people.heroine_elysia
	check(r.walking,"leaving for lunch")
	var pos=r.actor.global_position
	w.saves.path="user://rowan_life.sav"
	check(w.saves.write(w),"save")
	var snapshot=w.saves.read(w.saves.path,w)
	check(snapshot.daily.moving.has(r.id),"travel state")
	snapshot.daily.moving.nobody=Vector2.ZERO
	check(not w.saves.valid(snapshot,w),"invalid id")
	snapshot.erase("daily")
	check(w.saves.valid(snapshot,w),"9.3 migration")
	w.resume_game(false)
	await scene_changed
	w=current_scene
	sim=w.life
	await wait(4)
	r=sim.people.heroine_elysia
	check(r.actor.global_position.distance_to(pos)<12,"restore movement")
	w.dialogue.begin(r.id)
	pos=r.actor.position
	await wait(12)
	check(paused and r.actor.position==pos,"pause on dialogue")
	w.dialogue.animated=false
	w.dialogue.close()
	await wait(5)
	check(not paused and r.walking,"resume")
	await wait(1500)
	check(sim.social.observed==1,"meal once")
	for id in w.dialogue.places:
		var resident=sim.people[id]
		check(resident.actor.position.distance_to(resident.goal)<2,id+" arrival")
	w.clock.jump(600)
	w.weather.begin("clear",1450)
	await wait(3)
	check(not sim.people.sari.actor.has_meta("shop"),"after hours")
	check(sim.people.jaga.job[1]=="Jaga malam","night shift")
	w.clock.jump(160)
	await wait(4)
	check(w.clock.day==2 and sim.people.heroine_elysia.job[1]=="Tidur","rollover")
	print("Checks ",checks," failures ",failures)
	quit(failures)
