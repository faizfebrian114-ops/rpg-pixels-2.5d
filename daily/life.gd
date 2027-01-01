extends Node
const Schedule=preload("schedule.gd")
const Hours=preload("hours.gd")
const SHELTER=preload("res://weather/responses.gd").SHELTER
const Motion=preload("motion.gd")
var routes=preload("routes.gd").new()
var traffic=preload("traffic.gd").new()
var ambient=preload("heroines/ambient.gd").new()
var social=preload("social.gd").new()
var people={}
var town
var world
var pending={}
var active=[]
var doors={}
var poll:=0.0
var started:=false
var retries:=0

func register(id,a):
	var info=Schedule.PEOPLE.data[id]
	var r=Motion.new()
	r.setup(id,a,info,people.size())
	people[id]=r
	a.set_meta("resident",id)

func setup(w):
	world=w
	w.get_node("UI").add_child(ambient)
	town=w.get_node("Depth/Rowan")
	for id in w.dialogue.places:
		var place=w.dialogue.places[id]
		place.set_physics_process(false)
		place.actor.reparent(town.depth)
		register(id,place.actor)
		var home=Schedule.PEOPLE.data[id][2]
		place.actor.add_collision_exception_with(town.buildings[home].door.blocker)
	var citizens={}
	for id in Schedule.PEOPLE.data:
		if not people.has(id) and not town.staff.has(id):
			citizens[Schedule.PEOPLE.data[id][3]]=id
	for a in get_tree().get_nodes_in_group("weather_resident"):
		register(citizens[a.get_meta("site")],a)
	for id in Schedule.PEOPLE.data:
		if town.staff.has(id): register(id,town.staff[id])
	routes.build(town,people)
	for site in town.buildings:
		var door=town.buildings[site].door
		doors[routes.cell(door.global_position)]=door
	w.clock.minute_changed.connect(func(_day,_minute): refresh())
	w.weather.changed.connect(func(_id): refresh())
	w.clock.skipped.connect(func(_amount): interrupt())
	started=true
	restore(pending)

func refresh(initial=false):
	if not started: return
	for id in people:
		var r=people[id]
		var job=Schedule.resolve(id,world.clock.day,world.clock.minute,world.weather.current,world.crypt_flags.has("completed"))
		if r.featured: job=preload("res://social/outing.gd").job_for(world,id,job)
		var target=routes.destination(id,job[0],r.slot)
		if job[0]=="work" and r.site in SHELTER and world.weather.current in ["rain","storm"]:
			target=r.post+Vector2(-24,-37)
			job[1]="Berteduh"
		if job!=r.job or target!=r.goal or initial:
			r.assign(self,job,target,initial)
	Hours.refresh(world,town,people)
	rebuild_active()

func near(p:Vector2,radius:float)->bool:
	if world.interior: return false
	return p.distance_squared_to(world.hero.global_position)<radius*radius or p.distance_squared_to(world.fx.camera.get_screen_center_position())<radius*radius

func rebuild_active():
	active.clear()
	for r in people.values():
		var close=near(r.actor.global_position,460)
		r.tier=0 if close else (1 if near(r.actor.global_position,820) else 2)
		if not close and r.work: r.work.stop()
		if r.featured:
			if not close: r.moment.stop()
			world.dialogue.places[r.id].warm(close)
		if r.walking or r.tier<2: active.append(r)

func _physics_process(dt):
	if not started: return
	poll-=dt
	if poll<=0:
		poll=0.25
		release_doors()
		rebuild_active()
	traffic.free_passages()
	for r in active:
		r.elapsed+=dt
		if r.tier==1 and r.elapsed<0.1: continue
		if r.tier==2 and r.elapsed<0.5: continue
		if r.walking and r.tier<2 and not traffic.permit(self,r,active,r.elapsed):
			r.hold()
		else:
			r.step(self,r.elapsed)
		r.elapsed=0
	social.update(self,dt)
	ambient.update(self,dt)

func interrupt():
	ambient.clear()
	social.stop()
	for r in active:
		if r.featured: r.moment.stop()

func open_path(pos:Vector2):
	var c=routes.cell(pos)
	for y in [-1,0,1]:
		var door=doors.get(c+Vector2i(0,y))
		if door and not door.opened:
			if door.permission.is_valid():
				# Only animate the leaf. The guest collider remains locked.
				door.sprite.hide()
			else: door.use(world.hero)
			door.set_meta("opened_by_npc",true)

func release_doors():
	for door in doors.values():
		if not door.has_meta("opened_by_npc"): continue
		if not door.permission.is_valid() and door.global_position.distance_to(world.hero.position)<48: continue
		var clear=true
		for r in people.values():
			if r.actor.global_position.distance_to(door.global_position)<35: clear=false
		if clear:
			if door.permission.is_valid(): door.sprite.visible=not door.opened
			elif door.opened: door.use(world.hero)
			door.remove_meta("opened_by_npc")

func capture():
	var moving={}
	for r in people.values():
		if r.walking: moving[r.id]=r.actor.global_position
	return {"version":1,"moving":moving,"heard":ambient.seen.duplicate(),"cooldown":social.cooldown.duplicate()}

static func valid(data)->bool:
	if not data is Dictionary or data.get("version")!=1: return false
	if not data.get("moving") is Dictionary or not data.get("cooldown") is Dictionary: return false
	var heard=data.get("heard",{})
	if not heard is Dictionary: return false
	for id in heard:
		if not preload("heroines/stories.gd").VOICES.has(id) or not heard[id] is int or heard[id]<1: return false
	for id in data.moving:
		var p=data.moving[id]
		if not Schedule.PEOPLE.data.has(id) or not p is Vector2 or not p.is_finite() or not Rect2(-8192,0,8192,7168).has_point(p): return false
	for event in data.cooldown:
		if event not in ["lunch","drill","market","care"] or not data.cooldown[event] is int or data.cooldown[event]<0: return false
	return true

func restore(data):
	if not started:
		pending=data
		return
	interrupt()
	social.last_check=-1
	ambient.seen=data.get("heard",{}).duplicate()
	social.cooldown=data.get("cooldown",{}).duplicate()
	refresh(true)
	for id in data.get("moving",{}):
		var r=people[id]
		r.actor.global_position=data.moving[id]
		r.travel(self)
	pending={}
	rebuild_active()
