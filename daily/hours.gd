extends RefCounted
const Schedule=preload("schedule.gd")

static func refresh(w,town,people):
	var minute=w.clock.minute
	for site in Schedule.HOURS:
		if not town.buildings.has(site): continue
		var door=town.buildings[site].door
		var closed=Schedule.notice(site,minute,w.weather.current)
		door.set_meta("service_hours",closed)
	for pair in [["sari","store","Sari"],["bara","forge","Bara"],["laras","market","Sari"],["ina","inn",""]]:
		var r=people[pair[0]]
		var a=r.actor
		var closed=Schedule.notice(pair[1],minute,w.weather.current)
		var available=closed=="" and a.global_position.distance_to(r.post)<35
		if available and pair[2]!="":
			a.set_meta("shop",pair[2])
			a.caption="Berdagang · "+r.title
		else:
			if a.has_meta("shop"): a.remove_meta("shop")
			a.caption="Bicara · "+r.title
		a.set_meta("service_hours",closed)
