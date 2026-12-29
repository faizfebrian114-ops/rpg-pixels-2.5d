extends CharacterBody2D

var stride := 0.0

func _physics_process(delta: float):
	var axis := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if axis == Vector2.ZERO:
		axis = Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	velocity = axis.normalized()*136
	move_and_slide()
	if velocity.length_squared() > 0:
		$Body.frame = posmod(roundi(atan2(axis.x,axis.y)*4/PI),8)
		stride += delta*14
	$Body.position.y = -round(abs(sin(stride))*2) if get_real_velocity().length() > 1 else 0
	position = position.clamp(Vector2(10,40),Vector2(2550,1654))
