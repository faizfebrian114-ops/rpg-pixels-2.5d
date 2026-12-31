extends RefCounted

var id:String
var actor
var featured:bool
var title:String
var post:Vector2
var site:String
var slot:int
var job=[]
var goal:Vector2
var walking:=false
var tier:=2
var elapsed:=0.0
var path:=PackedVector2Array()
var stalled:=0.0
var phase:=0.0
var prop:Sprite2D
var work
var moment
var gait
var speed:=0.0
var base:Vector2
var default_layer:int
var attempts:=0
var retry_after:=0.0
const ITEMS={"Latihan penjaga":"iron_sword","Latihan pedang":"iron_sword","Berbelanja":"apple","Makan bersama":"bread","Makan siang":"bread","Membantu warga":"health_potion"}

func setup(key,a,info,index):
	id=key
	actor=a
	post=a.global_position
	site=info[3]
	title=info[0]
	slot=index
	featured=id.begins_with("heroine_")
	default_layer=a.blocker.collision_layer
	if featured:
		moment=preload("heroines/moments.gd").new()
		moment.bind(self)
	else:
		base=a.sprite.position
		gait=preload("gait.gd").new()
		gait.setup(a,id)
		prop=Sprite2D.new()
		prop.scale=Vector2.ONE*0.45
		a.add_child(prop)
		prop.hide()
		var action=preload("work/action.gd")
		if action.TASKS.has(id) or action.CRAFTS.has(id):
			work=action.new()
			work.setup(self)

func assign(sim,next,target,initial):
	if moment: moment.stop()
	if work: work.stop()
	sim.traffic.cancel(self)
	job=next
	goal=target
	attempts=0
	retry_after=0
	actor.set_meta("activity",job[1])
	if featured: actor.gesture(-1)
	else:
		prop.hide()
		actor.sprite.position=base
	if initial or (not sim.near(actor.global_position,560) and not sim.near(goal,560)):
		actor.global_position=goal
		arrive(sim)
	else: travel(sim)

func travel(sim,avoid=null):
	if moment: moment.stop()
	if work: work.stop()
	stalled=0
	if actor.global_position.distance_to(goal)<1:
		arrive(sim)
		return
	path=sim.routes.path(actor.global_position,goal,avoid)
	if path.is_empty():
		if avoid!=null: path=sim.routes.path(actor.global_position,goal)
		if path.is_empty():
			sim.retries+=1
			walking=false
			retry_after=4
			actor.blocker.collision_layer=default_layer
			return
	# Abstract the distant portion, keeping the entire approach on screen continuous.
	if not sim.near(actor.global_position,560):
		for p in path:
			var start:Vector2=actor.global_position
			while start.distance_to(p)>24:
				var sample=start.move_toward(p,24)
				if sim.near(sample,520): break
				start=sample
			actor.global_position=start
			if start.distance_to(p)>24 or sim.near(p,520): break
			actor.global_position=p
		path=sim.routes.path(actor.global_position,goal)
	walking=true
	actor.blocker.collision_layer=default_layer
	if not featured: prop.hide()
	if featured: actor.gesture(-1)

func arrive(sim):
	walking=false
	speed=0
	actor.blocker.collision_layer=default_layer
	path.clear()
	if featured:
		actor.gesture(job[2])
	else:
		actor.sprite.position=base
		actor.sprite.flip_h=false
		prop.position=Vector2(9,-19)
		gait.idle(actor)
		var item=ITEMS.get(job[1],"")
		prop.visible=item!=""
		if prop.visible: prop.texture=load("res://inventory/art/"+item+".png")
	if id in ["bara","sari","laras","ina"] and sim.started: sim.Hours.refresh(sim.world,sim.town,sim.people)

func hold():
	speed=0
	if featured: actor.tick(0.016,actor.position)
	else: gait.advance(actor,Vector2.ZERO)

func step(sim,dt):
	phase+=dt
	if work and not walking: work.tick(dt)
	if actor.get_meta("talk_until",0)>Time.get_ticks_msec():
		if walking: hold()
		return
	if retry_after>0:
		retry_after-=dt
		if retry_after<=0: travel(sim)
		return
	if not walking:
		if featured:
			if actor.phase>4.0 and actor.action!=job[2]: actor.gesture(job[2])
			elif actor.action>=0 and actor.phase>5.0: actor.gesture(job[2])
			actor.tick(dt,actor.position)
			moment.advance(dt,sim.world.dialogue.active)
		elif prop.visible:
			prop.position=Vector2(9,-19+sin(phase*4)*3)
			prop.rotation=sin(phase*5)*0.25
		return
	while not path.is_empty() and actor.global_position.distance_to(path[0])<1:
		path.remove_at(0)
	if path.is_empty():
		arrive(sim)
		return
	var here:Vector2=actor.global_position
	speed=move_toward(speed,52.,dt*480.)
	if path.size()==1: speed=minf(speed,maxf(14.,sqrt(800.*here.distance_to(goal))))
	var next=here.move_toward(path[0],dt*speed)
	sim.open_path(here)
	var hero:Vector2=sim.world.hero.global_position
	var blocked=next.distance_to(hero)<18 and next.distance_to(hero)<here.distance_to(hero)
	if not blocked:
		if featured and tier==0:
			actor.tick(dt,path[0])
		else:
			actor.global_position=next
			if not featured and tier<2:
				gait.advance(actor,next-here)
	else: hold()
	if here.distance_to(actor.global_position)<0.01:
		stalled+=dt
		if stalled>1.25:
			sim.retries+=1
			attempts+=1
			if attempts>=3:
				# Keep the aisle open until a blocked doorway clears.
				attempts=0
				retry_after=3.0
			else:
				travel(sim,hero if blocked else obstruction(sim,here))
	else:
		stalled=0
		if actor.global_position.distance_to(path[0])<1: attempts=0

func obstruction(sim,here:Vector2):
	var nearest=sim.world.hero.global_position
	for other in sim.people.values():
		if other==self: continue
		var p=other.actor.global_position
		if here.distance_to(p)<here.distance_to(nearest): nearest=p
	return nearest
