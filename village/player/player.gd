extends CharacterBody2D

const WALK := 121.0
const RUN := 205.0
var direction := 0
var phase := 0.0
var moving := false
var shade: Sprite2D

func _ready():
	shade = VillageArt.cast($Body)

func _physics_process(delta):
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if axis.is_zero_approx():
		axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	velocity = axis.normalized() * (RUN if Input.is_key_pressed(KEY_SHIFT) else WALK)
	move_and_slide()
	if not axis.is_zero_approx():
		direction = posmod(roundi(atan2(axis.x,axis.y)*4/PI),8)
	var speed := get_real_velocity().length()
	if moving != (speed > 1):
		phase = 0
		moving = not moving
	phase += delta * (speed/12.0 if moving else 1.65)
	var row := 2+int(phase)%4 if moving else int(phase)%2
	$Body.frame = direction + 8*row
	shade.frame = $Body.frame
