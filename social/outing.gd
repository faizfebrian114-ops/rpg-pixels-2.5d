extends RefCounted

# Saved in the same record as the interaction. Navigation is rebuilt on load.
static func job_for(world,id,normal):
	var logbook=world.bonds.records[id].personal.social
	if not logbook.has("outing"): return normal
	var trip=logbook.outing
	if world.clock.day!=trip.day or world.clock.minute>=trip.end or world.weather.current!="clear":
		logbook.erase("outing")
		return normal
	return ["pier" if trip.kind=="date" else "stroll","Kencan di dermaga" if trip.kind=="date" else "Jalan ke taman",0]

static func start(world,id,action):
	var motion=world.life.people[id]
	var goal=world.life.routes.destination(id,"pier" if action=="date" else "stroll",motion.slot)
	if world.life.routes.path(motion.actor.global_position,goal).is_empty(): return false
	var c=world.clock
	world.bonds.records[id].personal.social.outing={day=c.day,kind=action,end=mini(1320,c.minute+120)}
	world.life.refresh()
	return true

static func finish(world,id):
	var record=world.bonds.records[id]
	var logbook=record.personal.social
	var motion=world.life.people[id]
	if motion.walking or motion.actor.global_position.distance_to(motion.goal)>8 or world.hero.global_position.distance_to(motion.actor.global_position)>48:
		return "Tunggu sampai kita tiba, ya."
	var kind=logbook.outing.kind
	logbook.erase("outing")
	if kind=="date":
		record.acceptance.date=true
		logbook.dates.append({day=world.clock.day,place="lake"})
	preload("progress.gd").reward(record,world.bonds.STAGES,world.clock.day,kind,2,1)
	world.life.refresh()
	var actor=world.bonds.Catalog.PEOPLE[id].art
	if kind=="walk": return ["Lihat, kelopaknya mengikuti arah matahari. Terima kasih sudah berjalan bersamaku.","Langkahmu mulai menyamai langkahku. Besok kita coba lagi?","Aku menemukan mint liar. Kau boleh mencium aromanya."][actor]
	return ["Boleh kita duduk sebentar lagi? Aku suka mendengar suaramu di tengah bunyi air.",
		"Jangan buru-buru pulang. Aku jarang punya waktu senyaman ini dengan seseorang.",
		"Pantulan cahaya di danau itu indah. Tapi sejak tadi kau melihat ke arahku, ya?"][actor]
