extends SceneTree
const Clock = preload("res://world_time/clock.gd")
var w
var c
var checks := 0
var errors := 0
var days := []
var phases := []

func check(ok:bool,context:String):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",context)

func tap(key):
	var e:=InputEventKey.new()
	e.keycode=key
	for flag in [true,false]:
		e.pressed=flag
		root.push_input(e,true)

func wait(n):
	for i in n: await process_frame

func freeze(key:int,title:String):
	var before = c.elapsed_minutes
	tap(key)
	await wait(10)
	check(paused and before==c.elapsed_minutes,title)
	tap(key)
	await wait(4)
	check(not paused and c.elapsed_minutes>before,title+" resume")

func _initialize():
	var unit = Clock.new()
	unit.calendar=unit.calendar.duplicate()
	root.add_child(unit)
	unit.set_process(false)
	unit.restore({})
	unit.day_changed.connect(func(day): days.append(day))
	unit.phase_changed.connect(func(index): phases.append(index))
	unit._process(120)
	check(unit.elapsed_minutes==540,"2 min = 1 hour")
	unit._process(2880)
	check(unit.day==2 and unit.minute==540 and days==[2],"48 min day")
	unit.calendar.real_minutes_per_day=24
	unit._process(60)
	check(unit.minute==600 and phases==[1],"config")
	for pair in [[0,3],[359,3],[360,0],[599,0],[600,1],[959,1],[960,2],[1139,2],[1140,3],[1439,3]]:
		check(unit.calendar.phase(pair[0])==pair[1],"period "+str(pair))
	unit.elapsed_minutes=359.5
	check(unit.until_morning()==0.5,"before sunrise")
	unit.elapsed_minutes=360
	check(unit.until_morning()==1440,"exact sunrise")
	unit.elapsed_minutes=361
	check(unit.until_morning()==1439,"after sunrise")
	for invalid in [null,{},{"version":1,"minutes":INF},{"version":1,"minutes":-1},{"version":1,"minutes":"ten"},{"version":5,"minutes":99}]:
		check(not Clock.valid(invalid),"invalid clock")
	unit.free()
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(6)
	w=current_scene
	c=w.clock
	w.saves.path="user://clock_cases.sav"
	check(c.minute==480 and c.day==1,"initial clock")
	await freeze(KEY_ESCAPE,"pause")
	await freeze(KEY_I,"inventory")
	w.dialogue.begin("heroine_elysia")
	var prev = c.elapsed_minutes
	await wait(8)
	check(paused and c.elapsed_minutes==prev,"dialogue")
	tap(KEY_T)
	check(not w.dial.opened,"dialogue owns T")
	w.dialogue.animated=false
	w.dialogue.close()
	await wait(3)
	c.elapsed_minutes=10079.25
	tap(KEY_T)
	tap(KEY_RIGHT)
	await wait(4)
	check(w.dial.opened and paused and w.dial.index==1 and c.elapsed_minutes==10079.25,"wait menu")
	tap(KEY_ESCAPE)
	check(not paused and not w.hud.paused and c.day==7,"cancel")
	tap(KEY_T)
	tap(KEY_ENTER)
	check(c.day==8 and c.weekday(c.elapsed_minutes)=="Senin" and c.minute==59,"week rollover")
	await wait(60)
	check(w.sky.darkness>0.95 and w.sky.channels[1].playing and w.light.color.r<0.5,"night")
	var lamp = w.sky.lamps.keys()[0]
	var energy=lamp.energy
	var town = w.get_node("Depth/Rowan")
	var house=town.buildings.player
	house.door.use(w.hero)
	w.hero.position=house.position+Vector2(-29,-63)
	await wait(5)
	check(house.inside and w.get_node("Focus").target.get("action")=="sleep","bed reachable")
	tap(KEY_E)
	check(w.dial.opened and w.dial.sleeping and paused,"sleep modal")
	tap(KEY_ENTER)
	check(not paused and c.day==8 and c.minute==360,"wake up")
	c.jump(360)
	await wait(60)
	check(w.sky.darkness==0 and w.sky.channels[0].playing and lamp.energy<energy,"day")
	var saved=c.elapsed_minutes
	check(w.saves.write(w),"write")
	var data=w.saves.read(w.saves.path,w)
	check(data.clock.minutes==saved,"stored fractional time")
	data.erase("weather")
	data.erase("clock")
	check(w.saves.valid(data,w),"legacy save")
	data.clock={"version":1,"minutes":-1}
	check(not w.saves.valid(data,w),"invalid time")
	c.jump(2000)
	w.resume_game(false)
	await scene_changed
	w=current_scene
	c=w.clock
	check(c.elapsed_minutes==saved,"reload clock")
	await wait(3)
	w.enter_crypt()
	var dungeon_start=c.elapsed_minutes
	await wait(12)
	tap(KEY_T)
	check(not paused and c.elapsed_minutes>dungeon_start and w.clock==c,"one dungeon clock")
	check(Engine.time_scale==1.0,"combat scale")
	w.leave_crypt()
	await wait(8)
	check(c.elapsed_minutes>dungeon_start and w.clock==c,"return")
	print("Calendar checks ",checks,", errors ",errors)
	quit(errors)
