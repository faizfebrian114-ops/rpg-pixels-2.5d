extends SceneTree
const Forecast=preload("res://weather/forecast.gd")
const Responses=preload("res://weather/responses.gd")
var errors:=0
var checks:=0

func check(ok:bool,label:String):
	checks+=1
	if not ok:
		errors+=1
		print("FAIL ",label)

func wait(n:int):
	for i in n: await process_frame

func tap(key):
	for down in [true,false]:
		var event=InputEventKey.new()
		event.pressed=down
		event.keycode=key
		root.push_input(event,true)

func _initialize():
	var f=Forecast.new()
	f.restore({},480)
	f.rng.seed=930
	var seen={}
	var latest=f.until
	for i in 80:
		f.advance(latest)
		var span=f.RULES.data[f.current].minutes
		check(f.until-latest>=span[0] and f.until-latest<=span[1],"interval")
		seen[f.current]=true
		latest=f.until
	check(seen.size()==4,"all types")
	var replay=Forecast.new()
	replay.restore(f.capture(),latest-1)
	for i in 1440: replay.advance(latest+i)
	f.advance(latest+1439)
	check(replay.capture()==f.capture(),"skip equals minute steps")
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	await wait(5)
	var w=current_scene
	w.saves.path="user://weather_check.sav"
	var residents={}
	for a in get_nodes_in_group("weather_resident"): residents[a.get_meta("site")]=a
	check(residents.size()==16,"residents")
	var before={}
	for site in Responses.SHELTER:
		var a=residents[site]
		before[site]=a.position
		var hit=KinematicCollision2D.new()
		var blocked=a.blocker.test_move(a.blocker.global_transform,Vector2(-24,-37),hit,0.08,true)
		if blocked: print(site," ",hit.get_collider().get_path()," ",hit.get_position())
		check(not blocked,"porch "+site)
	w.weather.begin("rain",560)
	await wait(80)
	for site in before: check(residents[site].position==before[site]+Vector2(-24,-37),"shelter "+site)
	check(w.weather.blend>0 and w.weather.blend<1,"transition")
	tap(KEY_I)
	var prev=w.weather.capture()
	await wait(10)
	check(paused and w.weather.capture()==prev,"pause freeze")
	tap(KEY_I)
	await wait(180)
	check(w.sky.channels[2].playing and w.atmosphere.veil.drops>0,"rain")
	w.weather.begin("storm",530)
	await wait(40)
	check(not residents.market.has_meta("shop") and "badai" in residents.market.message,"stall closed")
	var state=w.weather.capture()
	check(w.saves.write(w),"save")
	var data=w.saves.read(w.saves.path,w)
	check(data.weather==state,"roundtrip")
	data.erase("weather")
	check(w.saves.valid(data,w),"9.2")
	for pair in [["version",2],["id","sand"],["until",0],["random",null],["origin",Vector4.ZERO],["blend",NAN]]:
		data.weather=state.duplicate()
		data.weather[pair[0]]=pair[1]
		check(not w.saves.valid(data,w),"invalid "+pair[0])
	w.resume_game(false)
	await scene_changed
	w=current_scene
	check(w.weather.capture()==state,"restore transition")
	await wait(245)
	check(w.sky.channels[4].playing and w.sky.channels[2].playing,"storm audio")
	var veil=w.atmosphere.veil
	veil.quality=2
	for count in [0,86,220]:
		tap(KEY_F4)
		await wait(2)
		check(veil.drops==count,"drops "+str(count))
	var town=w.get_node("Depth/Rowan")
	var house=town.buildings.player
	house.door.use(w.hero)
	w.hero.position=house.position+Vector2(0,-52)
	await wait(30)
	check(house.inside and not veil.visible,"dry house")
	w.hero.position=w.town_spawn()
	await wait(35)
	w.enter_crypt()
	await wait(120)
	check(not veil.visible and w.weather.current=="storm" and w.sky.channels[4].volume_linear<0.001,"dry crypt")
	w.clock.jump(60)
	var crypt=w.weather.capture()
	check(crypt.id!="storm","crypt time passes")
	w.leave_crypt()
	await wait(8)
	check(w.weather.current==crypt.id and w.weather.until==crypt.until,"exit")
	w.weather.begin("fog",640)
	await wait(250)
	check(veil.mist>0.99 and veil.drops==0 and w.sky.channels[3].playing,"fog")
	for a in get_nodes_in_group("weather_resident"):
		if a.get_meta("site")=="pier": check("Kabut" in a.message,"fog activity")
		if a.get_meta("site")=="market": check(a.get_meta("shop","")=="Sari","stall resumed")
		if before.has(a.get_meta("site")): check(a.position==before[a.get_meta("site")],"return "+a.name)
	w.weather.begin("clear",700)
	await wait(270)
	check(not veil.visible and not w.sky.channels[3].playing,"clear")
	print("Weather checks ",checks," errors ",errors)
	quit(errors)
