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
	arena.fx.impact(position,amount,false,position.direction_to(source)*-1)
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
			impulse *= exp(-13*dt)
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
	var sheet = preload("res://combat/art/bone_motion.png") if kind=="bone" else preload("res://combat/art/wolf_motion.png")
	var use_sheet := kind!="dummy" and (state==State.ATTACK or velocity.length()>1 or state==State.DEATH)
	var phase := int(stride)%6
	var texture = sheet
	if not use_sheet:
		texture = frames[1 if absf(face.x)>0.4 else (0 if face.y>0 else 2)]
		phase = 0
	elif state==State.ATTACK:
		var timing: Vector3 = spec.timing
		if charge:
			phase = 6+mini(2,int(age/timing.x*3)) if kind=="bone" else 6
		elif active:
			phase = (9 if kind=="bone" else 7)+mini(2,int((age-timing.x)/timing.y*3))
		else:
			var rest := (age-timing.x-timing.y)/timing.z
			phase = (11 if rest<0.55 else 0) if kind=="bone" else (10 if rest<0.14 else (11 if rest<0.6 else 0))
	elif state==State.DEATH: phase = 11
	elif state==State.HURT: phase = 1
	for sprite in [body,shade]:
		if sprite.texture!=texture:
			sprite.frame = 0
			sprite.texture = texture
			sprite.hframes = 6 if use_sheet else 1
			sprite.vframes = 2 if use_sheet else 1
		sprite.frame = phase
	body.flip_h = face.x<0
	telegraph.visible = charge
	bar.visible = state!=State.DEATH
	body.modulate = Color(2.8,2.4,2) if state==State.HURT and age<0.10 else Color(1.6,0.89,0.66) if charge else Color.WHITE
	var fall := smoothstep(0,0.48,age) if state==State.DEATH else 0.0
	body.rotation = fall*(1.48 if kind=="bone" else 0.26)
	if state==State.HURT: body.rotation = 0.31*sin(PI*age/0.21)
	body.position.y = lerpf(-26 if use_sheet else -body.texture.get_height()/2.0,-7 if kind=="bone" else -20,fall)
	if active and kind=="wolf": body.position.y -= 9*sin(PI*(age-spec.timing.x)/spec.timing.y)
	body.visible = state!=State.DEATH or age<1.6
	shade.visible = body.visible
	shade.flip_h = body.flip_h
	shade.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),Vector2(3,3))*body.transform
