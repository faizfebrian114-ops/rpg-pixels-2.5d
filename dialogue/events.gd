extends RefCounted

static func opening(world, person:Dictionary, record:Dictionary) -> Array:
	var lines := []
	var won:bool = world.crypt_flags.has("completed")
	var heart:bool = world.pack.count("undead_heart")>0 or "undead_heart" in world.pack.gear.values()
	if not record.met:
		lines.append(["first",0,person.first])
	elif record.affection>=3:
		lines.append(["warm",2,person.warm])
	else:
		lines.append(["repeat",0,person.repeat])
	if won and person.has("relic") and heart:
		lines.append(["relic",5,person.relic])
	elif won and not record.events.has("after"):
		lines.append(["after",person.get("concern",3),person.after])
	elif not record.met:
		lines.append(["before",0,person.before])
	return lines
