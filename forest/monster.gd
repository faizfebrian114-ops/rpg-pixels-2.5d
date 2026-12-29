extends CharacterBody2D
const Sight = preload("res://forest/vision.gd")
const Strike = preload("res://forest/strike.gd")
enum State { IDLE, PATROL, ALERT, CHASE, REPOSITION, WINDUP, ATTACK, RECOVERY, BLOCK, RETREAT, HURT, DEATH, RETURN }
var state := State.IDLE
var spec: Resource
var stats
var weapon = preload("res://combat/weapon.gd").new()
var motion = preload("res://forest/motion.gd").new()
var art = preload("res://forest/animation.gd").new()
var world
var home: Vector2
var pack: int
var face := Vector2.LEFT
var age := 0.0
var cool := 0.0
var side := 1
var stride := 0.0
var impulse := Vector2.ZERO
var tactic := 0.0
var patrol_offset := Vector2(46,13)
var patrol_time := 1.3

func setup(scene, data: Resource, group: int):
	world = scene
	spec = data
	pack = group
	home = position
	side = -1 if int(home.x)%3==0 else 1
	stats = preload("res://combat/vitals.gd").new(spec.hp)
	add_child(weapon)
	weapon.configure(self,false)
	art.setup(self)

func enter(next: State):
	state = next
	age = 0
	motion.refresh = 0
	if next==State.DEATH:
		collision_layer = 0
		weapon.hurt.collision_layer = 0
		world.drop(self)

func receive(amount: int, source: Vector2):
	if not stats.hp or world.safe(source): return
	if state==State.BLOCK and face.dot(position.direction_to(source))>=0.5:
		world.fx.impact(position,0)
		return
	if state in [State.IDLE,State.PATROL]: Sight.alert(self)
	stats.adjust(-amount)
	impulse = source.direction_to(position)*155
	world.fx.impact(position,amount,false,impulse.normalized())
	enter(State.HURT if stats.hp else State.DEATH)

func chase(dt: float):
	var d: float = position.distance_to(world.hero.position)
	if tactic<=0 and d<spec.detection and weapon.clear_line(world.hero.position):
		side *= -1
		match spec.kind:
			"wolf","goblin":
				tactic = 2.2
				enter(State.REPOSITION)
				return
			"bone":
				if d<78:
					tactic = 3.6
					face = position.direction_to(world.hero.position)
					enter(State.BLOCK)
					return
			"archer":
				if d<spec.keep_distance:
					tactic = 1.3
					enter(State.RETREAT)
					return
	if d<=spec.trigger and Strike.try_attack(self): return
	if d>spec.trigger*0.8 or not weapon.clear_line(world.hero.position):
		motion.go(self,world.hero.position,1,dt)
	elif spec.kind=="wolf": motion.flank(self,false,dt)

func _physics_process(dt):
	if world.fx.freeze>0: return
	age += dt
	cool -= dt
	tactic -= dt
	velocity = Vector2.ZERO
	motion.lift = 0
	if state not in [State.IDLE,State.PATROL,State.HURT,State.DEATH,State.RETURN] and Sight.lost(self):
		enter(State.RETURN)
	match state:
		State.IDLE,State.PATROL:
			if Sight.sees(self,spec.detection): Sight.alert(self)
			elif state==State.IDLE and age>1.5: enter(State.PATROL)
			elif state==State.PATROL:
				motion.go(self,home+Vector2(patrol_offset.x*side,patrol_offset.y),0.36,dt)
				if age>patrol_time:
					side *= -1
					enter(State.IDLE)
		State.ALERT:
			face = position.direction_to(world.hero.position)
			if age>0.26: enter(State.CHASE)
		State.CHASE: chase(dt)
		State.REPOSITION,State.RETREAT:
			motion.flank(self,state==State.RETREAT,dt)
			if age>0.48: enter(State.CHASE)
		State.BLOCK:
			if age>0.55: enter(State.CHASE)
		State.WINDUP,State.ATTACK,State.RECOVERY: Strike.step(self)
		State.HURT:
			velocity = impulse
			impulse *= exp(-13*dt)
			if age>0.22: enter(State.CHASE)
		State.RETURN:
			motion.go(self,home,1,dt)
			if position.distance_to(home)<14:
				stats.adjust(spec.hp)
				enter(State.IDLE)
	move_and_slide()
	stride += velocity.length()*dt/11
	art.update(self)
