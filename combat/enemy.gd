extends CharacterBody2D
const B = preload("res://combat/balance.gd")
const Weapon = preload("res://combat/weapon.gd")
const Vitals = preload("res://combat/vitals.gd")
enum State { IDLE, PATROL, CHASE, ATTACK, HURT, DEATH, RETURN }
var state := State.IDLE
var kind: String
var spec: Dictionary
var stats
var weapon = Weapon.new()
var home: Vector2
var face := Vector2.LEFT
var impulse := Vector2.ZERO
var age := 0.0
var patrol_sign := 1
var path_timer := 0.0
var waypoint: Vector2
var stride := 0.0
var arena
var body: Sprite2D
var shade: Sprite2D
var frames := []
var cleave := Sprite2D.new()
var bar := ProgressBar.new()
var telegraph := Label.new()

func setup(world, key: String):
	kind = key
	spec = B.FOES[key]
	arena = world
	home = position
	stats = Vitals.new(spec.hp)
	add_child(weapon)
	weapon.configure(self,false)
	body = Sprite2D.new()
	add_child(body)
	for i in 4:
		var file := "dummy" if key=="dummy" else key+str(i)
		frames.append(load("res://combat/art/"+file+".png"))
	body.texture = frames[0]
	shade = VillageArt.cast(body)
	cleave.texture = preload("res://combat/art/slash.png")
	cleave.modulate = Color(1,0.55,0.37,0.88)
	cleave.scale = Vector2.ONE*0.78
	cleave.z_index = 2
	add_child(cleave)
	bar.show_percentage = false
	bar.size = Vector2(38,5)
	bar.position = Vector2(-19,-62 if key=="dummy" else -55 if key=="bone" else -46)
	bar.max_value = spec.hp
	for tag in ["background","fill"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color("311d17") if tag=="background" else Color("e36345")
		bar.add_theme_stylebox_override(tag,box)
	add_child(bar)
	stats.changed.connect(update_health)
	update_health()
	telegraph.text = "!"
	telegraph.modulate = Color("ffc55e")
	telegraph.add_theme_constant_override("outline_size",4)
	telegraph.position = bar.position+Vector2(15,-23)
	add_child(telegraph)
	animate()

func update_health():
	bar.value = stats.hp

func enter(next: State):
	state = next
	age = 0
	path_timer = 0
	if next==State.ATTACK: weapon.begin()
	if next==State.DEATH: collision_layer = 0

func receive(amount: int, source: Vector2):
	if state==State.DEATH: return
	stats.adjust(-amount)
	arena.fx.impact(position,amount)
	impulse = (position-source).normalized()*160
	enter(State.HURT if stats.hp else State.DEATH)

func steer(target: Vector2, speed: float):
	if path_timer<=0 or position.distance_to(waypoint)<4:
		path_timer = 0.13
		waypoint = arena.next_step(position,target)
	face = position.direction_to(waypoint)
	velocity = face*speed

func _physics_process(dt):
	if arena.fx.freeze>0: return
	age += dt
	path_timer -= dt
	var hero = arena.hero
	var distance := position.distance_to(hero.position)
	var too_far: bool = home.distance_to(hero.position)>B.LEASH or hero.stats.hp==0
	velocity = Vector2.ZERO
	if state==State.DEATH:
		if age>=7:
			position = home
			stats.adjust(spec.hp)
			collision_layer = 2
			enter(State.IDLE)
	elif state==State.HURT:
		if kind!="dummy":
			velocity = impulse
			impulse = impulse.move_toward(Vector2.ZERO,1250*dt)
		if age>=0.21: enter(State.IDLE)
	elif kind=="dummy":
		if age>2 and stats.hp<spec.hp: stats.adjust(spec.hp)
	elif state==State.ATTACK:
		var timing: Vector3 = spec.timing
		if age>=timing.x and age<timing.x+timing.y:
			if age-dt<timing.x: arena.fx.sound("swing")
			velocity = face*(388 if kind=="wolf" else 56)
			weapon.sample(face,spec.reach,spec.damage)
		elif age>=timing.x+timing.y+timing.z: enter(State.CHASE)
	else:
		if state==State.CHASE and too_far: enter(State.RETURN)
		if state in [State.IDLE,State.PATROL] and distance<B.NOTICE and not too_far: enter(State.CHASE)
		match state:
			State.IDLE:
				if age>1.4: enter(State.PATROL)
			State.PATROL:
				steer(home+Vector2(38*patrol_sign,15),spec.speed*0.33)
				if age>1.8:
					patrol_sign *= -1
					enter(State.IDLE)
			State.CHASE:
				if distance<spec.trigger and weapon.clear_line(hero.position):
					face = position.direction_to(hero.position)
					enter(State.ATTACK)
				else: steer(hero.position,spec.speed)
			State.RETURN:
				steer(home,spec.speed)
				if position.distance_to(home)<7:
					stats.adjust(spec.hp)
					enter(State.IDLE)
	move_and_slide()
	stride += dt*velocity.length()/12
	animate()

func animate():
	var charge: bool = state==State.ATTACK and age<spec.timing.x
	var active: bool = state==State.ATTACK and age>=spec.timing.x and age<spec.timing.x+spec.timing.y
	cleave.visible = active and kind=="bone"
	cleave.position = Vector2(0,-18)+face*26
	cleave.rotation = face.angle()
	var index := 1 if absf(face.x)>0.4 else (0 if face.y>0 else 2)
	if (kind=="bone" and charge) or (kind=="wolf" and active): index = 3
	body.texture = frames[index]
	body.flip_h = face.x<0
	body.scale.y = 0.78 if charge and kind=="wolf" else 1.0
	telegraph.visible = charge
	bar.visible = state!=State.DEATH
	body.modulate = Color(2.8,2.4,2) if state==State.HURT and age<0.10 else Color(1.7,0.84,0.56) if charge else Color.WHITE
	var fall := minf(age*3,1) if state==State.DEATH else 0.0
	body.rotation = fall*1.57 + (0.25 if state==State.HURT else 0.0)
	body.position.y = lerpf(-body.texture.get_height()*body.scale.y/2,-6,fall)
	if velocity.length()>0: body.position.y -= absf(sin(stride))*2
	if active and kind=="bone":
		body.rotation = signf(face.x)*0.28
	if active and kind=="wolf": body.position.y -= 5
	body.visible = state!=State.DEATH or age<1.6
	shade.visible = body.visible
	shade.texture = body.texture
	shade.flip_h = body.flip_h
	shade.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),Vector2(3,3))*body.transform
