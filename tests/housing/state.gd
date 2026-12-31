extends "res://housing/state.gd"

var attack := Balance.BLADE
var regen := 1.0

func _init():
	bind(null,Bag.new(),preload("res://combat/vitals.gd").new(Balance.HP),Clock.new())
	bag.grant({soup=3,steak=2,bread=4,tea=3})
	chest.grant({apple=5,bread=2})
	stats.hp = 72

func _apply():
	stats.maximum = roundi(Balance.HP*1.1) if until.has("soup") else Balance.HP
	stats.max_sp = Balance.MAX_SP*(1.1 if until.has("bread") else 1.0)
	attack = roundi(Balance.BLADE*1.1) if until.has("steak") else Balance.BLADE
	regen = 1.15 if until.has("rest") else 1.0
	stats.hp = mini(stats.hp,stats.maximum)
	stats.stamina = minf(stats.stamina,stats.max_sp)

func capture():
	return {level=HOUSE.level,time=clock.capture(),bag=bag.cells,chest=chest.cells,
		until=until,hp=stats.hp,sp=stats.stamina}.duplicate(true)

func restore(data) -> bool:
	if not data is Dictionary or data.get("level")!=HOUSE.level or not Clock.valid(data.get("time")): return false
	for key in ["bag","chest"]:
		if not data.get(key) is Array or data[key].size()!=Bag.SIZE: return false
		for c in data[key]:
			if not c is Dictionary: return false
			if c.is_empty(): continue
			if typeof(c.get("id")) not in [TYPE_STRING, TYPE_STRING_NAME] or not bag.catalog.has(c.id) or not c.get("qty") is int: return false
			if c.qty<1 or c.qty>bag.catalog[c.id].limit: return false
	if not data.get("until") is Dictionary: return false
	var now := floori(data.time.minutes)
	for id in data.until:
		if typeof(id) not in [TYPE_STRING, TYPE_STRING_NAME] or not EFFECTS.has(id) or not data.until[id] is int: return false
		if data.until[id]<=now or data.until[id]>now+EFFECTS[id][1]: return false
	if not data.get("hp") is int or not data.get("sp") is float or not is_finite(data.sp): return false
	if data.hp<1 or data.sp<0: return false
	bag.cells = data.bag.duplicate(true)
	chest.cells = data.chest.duplicate(true)
	until = data.until.duplicate()
	stats.hp = data.hp
	stats.stamina = data.sp
	previous = now
	clock.restore(data.time)
	return true
