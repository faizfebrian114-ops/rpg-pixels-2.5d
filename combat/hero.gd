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
var guard := false
var queued := ""
var cursor: Vector2
var stride := 0.0

func _ready():
	spawn = position
	add_child(weapon)
	weapon.configure(self,true)
	add_child(pose)
	pose.attach(self)
	cursor = get_viewport_rect().size/2+Vector2.RIGHT*60

func aim() -> Vector2:
	var d := cursor - get_global_transform_with_canvas().origin + Vector2(0,18)
	if d.length_squared()<4: return face
	return Vector2.RIGHT.rotated(roundf(d.angle()*4/PI)*PI/4)

func _input(event):
	if event is InputEventMouse:
		cursor = event.position
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_RIGHT: guard = event.pressed
		if event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
			if state==State.MOVE: queued = "attack"
			elif state==State.ATTACK and combo<2 and elapsed>=B.SWINGS[combo].x:
				buffered = true
	if event is InputEventKey and event.pressed and not event.echo and state==State.MOVE:
		if event.keycode==KEY_SPACE: queued = "roll"
		if event.keycode==KEY_Q and potions>0 and stats.hp<B.HP:
			potions -= 1
			stats.adjust(B.POTION)

func enter(next: State):
	state = next
	elapsed = 0
	buffered = false
	queued = ""
	if state==State.ATTACK:
		weapon.begin()
		face = aim()
	if state==State.DODGE: fx.sound("roll")

func receive(amount: int, source: Vector2):
	if state in [State.DEATH,State.HURT] or (state==State.DODGE and elapsed<B.INVULNERABLE): return
	var away := (position-source).normalized()
	if state==State.BLOCK and face.dot(-away)>0.15 and stats.spend(B.GUARD_HIT):
		fx.impact(position,0)
		return
	stats.adjust(-amount)
	fx.impact(position,amount,true)
	flash = 0.10
	impulse = away*154
	enter(State.HURT if stats.hp else State.DEATH)

func _physics_process(dt):
	if fx.freeze>0: return
	elapsed += dt
	flash = maxf(0,flash-dt)
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if axis.is_zero_approx():
		axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
	velocity = Vector2.ZERO
	if state==State.MOVE:
		if queued=="attack":
			combo = 0
			enter(State.ATTACK)
		elif queued=="roll" and stats.spend(B.ROLL_COST):
			face = aim() if axis.is_zero_approx() else axis.normalized()
			enter(State.DODGE)
		elif guard and not stats.exhausted: enter(State.BLOCK)
		queued = ""
	match state:
		State.MOVE:
			if not axis.is_zero_approx(): face = axis.normalized()
			var run := not axis.is_zero_approx() and Input.is_key_pressed(KEY_SHIFT) and stats.spend(dt*B.RUN_DRAIN)
			velocity = axis*(205 if run else 121)
		State.ATTACK:
			var timing: Vector3 = B.SWINGS[combo]
			if elapsed>=timing.x and elapsed<timing.x+timing.y:
				if elapsed-dt<timing.x: fx.sound("swing")
				velocity = face*65
				weapon.sample(face,B.REACH,B.BLADE)
			elif elapsed>=timing.x+timing.y+timing.z:
				if buffered:
					combo += 1
					enter(State.ATTACK)
				else: enter(State.MOVE)
		State.DODGE:
			velocity = face*300*(1.0-elapsed/B.ROLL_TIME*0.55)
			if elapsed>=B.ROLL_TIME: enter(State.MOVE)
		State.BLOCK:
			face = aim()
			velocity = axis*52
			if not guard or not stats.spend(dt*B.GUARD_DRAIN): enter(State.MOVE)
		State.HURT:
			velocity = impulse
			impulse = impulse.move_toward(Vector2.ZERO,1200*dt)
			if elapsed>=0.29: enter(State.MOVE)
		State.DEATH:
			if elapsed>B.RESPAWN:
				position = spawn
				stats = Vitals.new(B.HP)
				potions = B.CHARGES
				$Camera2D.reset_smoothing()
				enter(State.MOVE)
	if state not in [State.DODGE,State.BLOCK]: stats.regenerate(dt)
	move_and_slide()
	stride += dt*(velocity.length()/12 if velocity.length()>0 else 1.6)
	pose.animate()
