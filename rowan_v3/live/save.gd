extends "res://inventory/save.gd"
const ORIGINAL = "user://rowan.sav"

func _init():
	path = "user://rowan_v3.sav"

func point(p):
	return super(p) or (p is Vector2 and p.is_finite() and Rect2(-8192,0,8192,7168).has_point(p))

func latest(w):
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		var old = read(ORIGINAL,w)
		recovered = old.is_empty()
		return read(ORIGINAL+".bak",w) if recovered else old
	return super(w)

func capture(w):
	var data = super(w)
	data.rowan_layout = 3
	data.housing = w.housing.snapshot()
	data.clock = w.clock.capture()
	data.weather = w.weather.capture()
	data.daily = w.life.capture()
	data.doors = []
	var town = w.get_node("Depth/Rowan")
	for id in town.buildings:
		var door = town.buildings[id].door
		if door.opened:
			data.doors.append(id)
			data.open.erase(door.global_position)
	return data

func meal_limits(data):
	return data.get("housing",{}).get("remaining",{})

func valid(d,w):
	if not d is Dictionary or (d.has("housing") and not w.housing.valid(d.housing)): return false
	if not super(d,w): return false
	if d.has("clock") and not w.clock.valid(d.clock): return false
	if d.has("weather") and (not d.has("clock") or not w.weather.valid(d.weather,d.clock.minutes)): return false
	if d.has("daily") and not w.life.valid(d.daily): return false
	if not d.has("rowan_layout"): return true
	if d.rowan_layout!=3 or not d.get("doors") is Array: return false
	for id in d.doors:
		if not id is String or not w.get_node("Depth/Rowan").buildings.has(id): return false
	return true

func apply(w,source):
	var d = source.duplicate(true)
	var town = w.get_node("Depth/Rowan")
	if not d.has("rowan_layout"):
		if d.pos.x<3200 and d.pos.y<3200 and d.crypt.spot==null: d.pos = w.town_spawn()
		for i in town.LOTS.size():
			var a = town.LOTS[i]
			var old = Vector2(a[0]*32+16,a[1]*32)
			if old in d.open:
				d.open.erase(old)
				d.open.append(town.homes[i].door.global_position)
		if Vector2(2590,1310) in d.open:
			d.open.erase(Vector2(2590,1310))
			d.open.append(town.get_node("Depth/Cache").global_position)
		d.studio_revision = 1
	else:
		for id in d.doors: d.open.append(town.buildings[id].door.global_position)
	# Restore the deadline first. The clock emits minute_changed even during load.
	var time:Dictionary=d.get("clock",{})
	w.weather.restore(d.get("weather",{}),time.get("minutes",w.clock.calendar.start_minute))
	w.clock.restore(time)
	w.housing.load_snapshot(d.get("housing",{}))
	# Recheck private visits on every load. Old saves may be inside new furniture.
	for id in ["player","elysia","scarlett","selene"]:
		var home=town.buildings[id]
		if id!="player": d.open.erase(home.position)
		if Rect2(-97,-130,194,132).has_point(d.pos-home.position):
			if id!="player": d.pos=home.position+Vector2(0,32)
			elif not d.has("housing"): d.pos=home.position+Vector2(0,-48)
	super(w,d)
	w.life.restore(d.get("daily",{}))
