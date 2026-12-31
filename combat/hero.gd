extends CharacterBody2D

const B = preload("res://combat/balance.gd")
const Vitals = preload("res://combat/vitals.gd")
const Weapon = preload("res://combat/weapon.gd")
const Pose = preload("res://combat/pose.gd")
enum State { MOVE, ATTACK, DODGE, BLOCK, HURT, DEATH }
var state := State.MOVE
var stats = Vitals.new(B.HP)
var weapon = Weapon.new()
var pose = Pose.new()
var face := Vector2.RIGHT
var elapsed := 0.0
var combo := 0
var buffered := false
var potions := B.CHARGES
var flash := 0.0
var impulse := Vector2.ZERO
var spawn: Vector2
var fx
@export_range(0,360,1) var protection_degrees := 120.0
var guard := false
var raise := 0.0
var impact_left := 0.0

var queued := ""
var queue_left := 0.0
var roll_axis := Vector2.ZERO
var active := false
var cursor: Vector2
var stride := 0.0

func direction_index() -> int:
	return posmod(roundi(atan2(face.x,face.y)*4/PI),8)

func protects(incoming: Vector2) -> bool:
	return state==State.BLOCK and face.dot(incoming.normalized())+0.00001 >= cos(deg_to_rad(protection_degrees/2))

func movement() -> Vector2:
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if axis.is_zero_approx():
		axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	return axis.normalized()

func invulnerable() -> bool:
	return state==State.DODGE and elapsed>=B.EVADE_START and elapsed<B.EVADE_START+B.INVULNERABLE

func can_cancel() -> bool:
	var times: Vector3 = B.SWINGS[combo]
	return state==State.ATTACK and elapsed>=times.x+times.y+times.z*B.CANCEL

# Integral of 20u(1-u)^3. Finite differences keep distance independent of tick rate.
func travel(t: float) -> float:
	var u := clampf(t/B.ROLL_TIME,0,1)
	return B.ROLL_DISTANCE*(1.0-pow(1-u,4)*(1+4*u))

func request(action: String):
	if state==State.DEATH: return
	queued = action
	queue_left = B.BUFFER
	if action=="roll":
		roll_axis = movement()
		if roll_axis.is_zero_approx(): roll_axis = face


func _ready():
	spawn = position
	add_child(weapon)
	weapon.configure(self,true)
	add_child(pose)
	pose.attach(self)
	cursor = get_viewport_rect().size/2+Vector2.RIGHT*60

func aim() -> Vector2:
	var d := get_global_transform_with_canvas().affine_inverse()*cursor + Vector2(0,18)
	if d.length_squared()<4: return face
	return Vector2.RIGHT.rotated(roundf(d.angle()*4/PI)*PI/4)

func _input(event):
	if event is InputEventMouse:
		cursor = event.position
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT: guard = event.pressed and pose.defended
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			if state!=State.ATTACK: request("attack")
			elif combo<2 and elapsed>=B.SWINGS[combo].x:
				buffered = true
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_SPACE: request("roll")
		if event.keycode==KEY_Q and state==State.MOVE and potions>0 and stats.hp<stats.maximum:
			if pack:
				pack.consume(pack.find("health_potion"),stats)
				return
			potions -= 1
			stats.adjust(B.POTION)

func enter(next: State):
	state = next
	elapsed = 0
	buffered = false
	active = false
	if next!=State.BLOCK: impact_left = 0
	if next!=State.MOVE: queued = ""
	if state==State.ATTACK:
		weapon.begin()
		face = aim()
	if state==State.DODGE: fx.sound("roll")

var retry_wait := false

func receive(amount: int, source: Vector2, unblockable := false):
	if state in [State.DEATH,State.HURT] or invulnerable(): return
	var away := (position-source).normalized()
	if not unblockable and protects(-away) and stats.spend(guard_cost):
		impact_left = 0.14
		pose.animate()
		fx.impact(position+pose.shield.position+Vector2(0,20),0,false,away)
		return
	amount = maxi(1,amount-defense)
	stats.adjust(-amount)
	fx.impact(position,amount,true,away)
	flash = 0.10
	impulse = away*154
	enter(State.HURT if stats.hp else State.DEATH)

func _physics_process(dt):
	if fx.freeze>0: return
	elapsed += dt
	impact_left = maxf(0,impact_left-dt)
	flash = maxf(0,flash-dt)
	var axis := movement()
	velocity = Vector2.ZERO
	if state==State.ATTACK:
		var times: Vector3 = B.SWINGS[combo]
		if elapsed>=times.x+times.y+times.z:
			if buffered and queued!="roll":
				combo += 1
				enter(State.ATTACK)
			else: enter(State.MOVE)
	elif (state==State.DODGE and elapsed>=B.ROLL_TIME) or (state==State.HURT and elapsed>=0.29):
		enter(State.MOVE)
	elif state==State.BLOCK and not guard: enter(State.MOVE)

	var free := state in [State.MOVE,State.BLOCK]
	if queued=="roll" and (free or can_cancel()) and stats.spend(B.ROLL_COST):
		face = roll_axis
		enter(State.DODGE)
	elif queued=="attack" and free:
		combo = 0
		enter(State.ATTACK)
	elif guard and state==State.MOVE and not stats.exhausted: enter(State.BLOCK)
	queue_left -= dt
	if queue_left<=0: queued = ""

	match state:
		State.MOVE:
			if not axis.is_zero_approx(): face = axis
			var run := not axis.is_zero_approx() and Input.is_key_pressed(KEY_SHIFT) and stats.spend(dt*B.RUN_DRAIN)
			velocity = axis*(205 if run else 121)
		State.ATTACK:
			var timing: Vector3 = B.SWINGS[combo]
			var progress := (elapsed-timing.x)/timing.y
			if progress>=0 and progress<1:
				if not active: fx.sound("swing")
				active = true
				velocity = face*[95,108,139][combo]*sin(PI*progress)
				weapon.sample(face,B.REACH,attack)
			else: active = false
		State.DODGE:
			velocity = face*(travel(elapsed+dt)-travel(elapsed))/dt
			for time in [0.045,0.245]:
				if elapsed<=time and elapsed+dt>time: fx.dust(position,face)
		State.BLOCK:
			face = aim()
			velocity = axis*52
			if not stats.spend(dt*B.GUARD_DRAIN): enter(State.MOVE)
		State.HURT:
			velocity = impulse
			impulse *= exp(-14*dt)
		State.DEATH:
			if elapsed>B.RESPAWN and not retry_wait:
				position = spawn
				stats = Vitals.new(B.HP)
				potions = B.CHARGES
				if pack:
					refresh_gear()
					stats.hp = stats.maximum
					stats.stamina = stats.max_sp
				$Camera2D.reset_smoothing()
				enter(State.MOVE)
	if state not in [State.DODGE,State.BLOCK]: stats.regenerate(dt,1.15 if meal_effects.has("rest") else 1.0)
	raise = move_toward(raise,1.0 if state==State.BLOCK else 0.0,dt/0.1)
	move_and_slide()
	stride += dt*(velocity.length()/12 if velocity.length()>0 else 1.6)
	pose.animate()

var pack
var meal_effects := {}
var attack := B.BLADE
var defense := 0
var guard_cost := B.GUARD_HIT

func refresh_gear():
	var bonus = pack.bonuses()
	stats.maximum = B.HP+bonus.hp
	stats.max_sp = B.MAX_SP+bonus.sp
	if meal_effects.has("soup"): stats.maximum=roundi(stats.maximum*1.1)
	if meal_effects.has("bread"): stats.max_sp=roundf(stats.max_sp*1.1)
	stats.hp = mini(stats.hp,stats.maximum)
	stats.stamina = minf(stats.stamina,stats.max_sp)
	attack = B.BLADE-8+bonus.attack
	if meal_effects.has("steak"): attack=roundi(attack*1.1)
	defense = bonus.def
	guard_cost = maxf(1,B.GUARD_HIT+2-bonus.block)
	potions = pack.count("health_potion")
	if not pack.gear.has("Off hand"):
		guard = false
		if state==State.BLOCK: enter(State.MOVE)
	pose.dress(pack)
