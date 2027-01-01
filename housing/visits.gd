extends RefCounted
const State=preload("state.gd")
const WINDOWS={"elysia":[1200,1290],"scarlett":[1170,1260],"selene":[1260,1380]}
var world
var houses

func setup(w):
	world=w
	houses=w.get_node("Depth/Rowan").buildings
	for key in WINDOWS:
		houses[key].door.permission=reason.bind(key)
	w.clock.minute_changed.connect(func(_d,_m): review())

func converse(id,record):
	var key=id.trim_prefix("heroine_")
	if not WINDOWS.has(key): return ""
	var p=record.personal
	var day=world.clock.day
	if p.get("talk_day",0)==day: return ""
	p.talk_day=day
	p.talk_count=mini(3,p.get("talk_count",0)+1)
	preload("res://social/progress.gd").reward(record,world.bonds.STAGES,day,"talk",2,1)
	if not State.can_visit(true,record.stage,true): return ""
	var hours=WINDOWS[key]
	if world.clock.minute>=hours[1]: return ""
	p.invitation=day
	return "  Mampirlah ke rumahku malam ini, pukul %s–%s."%[world.clock.time_text(hours[0]),world.clock.time_text(hours[1])]

func reason(key):
	var id="heroine_"+key
	var r=world.bonds.records[id]
	var c=world.clock
	if not State.can_visit(r.personal.get("invitation",0)==c.day,r.stage,true):
		return "Ruang pribadi. Perlu undangan teman hari ini."
	var hours=WINDOWS[key]
	if c.minute<hours[0] or c.minute>=hours[1]:
		return "Waktu kunjungan %s–%s."%[c.time_text(hours[0]),c.time_text(hours[1])]
	var resident=world.life.people.get(id)
	if not resident or resident.walking or resident.job[0]!="home" or resident.job[1]=="Tidur" or not Rect2(-96,-120,192,120).has_point(resident.actor.global_position-houses[key].position):
		return "Pemilik belum siap menerima tamu."
	return ""

func review():
	for key in WINDOWS:
		var house=houses[key]
		if not house.door.opened or not reason(key): continue
		var foot=world.hero.position-house.position
		if Rect2(-97,-130,194,132).has_point(foot) or (abs(foot.x)<23 and abs(foot.y+7)<22):
			world.hero.position=house.position+Vector2(0,32)
			var focus=world.get_node("Focus")
			focus.get_node("Message").text="Kunjungan selesai. Saatnya beristirahat."
			focus.timer=3
		house.door.use(world.hero)
