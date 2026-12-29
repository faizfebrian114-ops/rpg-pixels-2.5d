extends Node
const B = preload("res://combat/balance.gd")
var hero
var body: Sprite2D
var shadow: Sprite2D
var sword: Sprite2D
var shield: Sprite2D
var slash: Sprite2D

func sprite(key: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://combat/art/"+key+".png")
	hero.add_child(s)
	return s

func attach(owner_body):
	hero = owner_body
	body = hero.get_node("Body")
	body.offset = Vector2.ZERO
	shadow = VillageArt.cast(body)
	sword = sprite("sword")
	sword.offset.y = -11
	shield = sprite("shield")
	slash = sprite("slash")
	slash.z_index = 2

func animate():
	var face: Vector2 = hero.face
	var dir := posmod(roundi(atan2(face.x,face.y)*4/PI),8)
	var row := 2+int(hero.stride)%4 if hero.velocity.length()>1 else int(hero.stride)%2
	var t: float = hero.elapsed
	var pivot := Vector2(0,-24)
	var blade := face.rotated(-0.72)
	var side := Vector2(face.y,-face.x)
	body.rotation = 0
	body.scale = Vector2.ONE
	body.self_modulate = Color(3,2,2) if hero.flash>0 else Color.WHITE
	slash.hide()
	shield.visible = true
	sword.visible = true
	shield.position = pivot-side*10+Vector2(0,5)
	shield.scale = Vector2.ONE*0.76
	match hero.state:
		hero.State.ATTACK:
			var timing: Vector3 = B.SWINGS[hero.combo]
			var a := clampf((t-timing.x)/timing.y,0,1)
			var sign_dir := -1 if hero.combo==1 else 1
			var sweep := lerpf(-1.32,1.32,a)
			if t<timing.x: sweep = lerpf(-0.72,-1.32,t/timing.x)
			if t>timing.x+timing.y: sweep = lerpf(1.32,0.5,(t-timing.x-timing.y)/timing.z)
			blade = face.rotated(sign_dir*sweep)
			body.rotation = sweep*0.13*sign_dir
			pivot += face*sin(a*PI)*5
			row = 2+int(a*3)
			slash.visible = a>0 and a<1
			slash.rotation = face.angle()
			slash.position = Vector2(0,-17)+face*32
			slash.modulate.a = sin(PI*a)
			slash.flip_v = sign_dir<0
			slash.scale = Vector2.ONE*(1.14 if hero.combo==2 else 1.0)
		hero.State.BLOCK:
			shield.position = Vector2(0,-18)+face*11
			shield.scale = Vector2.ONE
			blade = face.rotated(-1.25)
			body.scale.y = 0.93
			pivot.y += 2
		hero.State.DODGE:
			var f := clampf(t/B.ROLL_TIME,0,1)
			shield.hide()
			sword.hide()
			pivot.y += 6*sin(f*PI)
			body.scale.y = 1-0.41*sin(f*PI)
			if absf(face.x)>0.2:
				body.rotation = signf(face.x)*TAU*f
			else:
				body.scale.y *= 0.55+0.45*absf(cos(f*TAU))
				if cos(f*TAU)<0: body.rotation = PI
				body.skew = sin(f*TAU)*0.13
			row = 2+int(f*3)
		hero.State.HURT:
			body.rotation = -0.28*sin(t*PI/0.29)
			row = 1
		hero.State.DEATH:
			shield.hide()
			sword.hide()
			var fall := minf(1,t*2.7)
			body.rotation = -fall*PI/2
			pivot.y += fall*17
			row = 0
	if hero.state!=hero.State.DODGE: body.skew = 0
	body.position = pivot
	body.frame = dir+8*row
	sword.rotation = blade.angle()+PI/2
	sword.position = pivot+Vector2(0,6)+blade*12
	sword.show_behind_parent = false
	shadow.frame = body.frame
	shadow.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),Vector2(3,3))*body.transform
