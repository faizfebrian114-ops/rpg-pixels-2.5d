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

const WALK = preload("res://village/art/walk.png")
const ROLL = preload("res://combat/art/roll.png")
const STRIKE = preload("res://combat/art/strike.png")
var phase := 0

func sheet(texture: Texture2D, rows: int, frame: int):
	for s in [body,shadow]:
		if s.texture!=texture:
			s.frame = 0
			s.texture = texture
			s.vframes = rows
		s.frame = frame

func animate():
	var face: Vector2 = hero.face
	var dir := posmod(roundi(atan2(face.x,face.y)*4/PI),8)
	var t: float = hero.elapsed
	var pivot := Vector2(0,-24)
	var blade := face.rotated(-0.72)
	var side := Vector2(face.y,-face.x)
	var extension := 12.0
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
			var wind := clampf(t/timing.x,0,1)
			var swing := clampf((t-timing.x)/timing.y,0,1)
			var rest := clampf((t-timing.x-timing.y)/timing.z,0,1)
			phase = mini(2,int(wind*3)) if wind<1 else (3+mini(2,int(swing*3)) if swing<1 else (6 if rest<0.55 else 7))
			sheet(STRIKE,24,8*(dir+hero.combo*8)+phase)
			var bias := -1.0 if hero.combo==1 else 1.0
			var arc := lerpf(-0.72,-1.34,wind)+2.65*smoothstep(0,1,swing)
			arc = lerpf(arc,-0.72*bias,smoothstep(0,1,rest))
			var drive := sin(PI*swing)
			if hero.combo==2:
				# High guard into a narrow descending cleave.
				arc = -0.72-0.84*wind+2.03*swing-1.19*rest
				pivot.y += -4*wind+8*swing-4*rest
				extension += 6*drive
			blade = face.rotated(bias*arc)
			body.rotation = bias*arc*0.10*(1-rest)
			pivot += face*drive*3
			shield.position = pivot-side*8+Vector2(0,6)-face*drive*3
			slash.visible = hero.active
			var trail := face.rotated(bias*arc*0.43)
			slash.rotation = trail.angle()
			slash.position = pivot+Vector2(0,6)+trail*(extension+18)
			slash.modulate.a = 0.38+0.62*drive
			slash.flip_v = bias<0
			slash.scale = Vector2(1.2,0.83) if hero.combo==2 else Vector2.ONE
		hero.State.DODGE:
			phase = mini(7,int(t/B.ROLL_TIME*8))
			sheet(ROLL,8,dir*8+phase)
			shield.hide()
			sword.hide()
			pivot.y += 2
		hero.State.HURT:
			var recoil := sin(PI*pow(clampf(t/0.29,0,1),0.6))
			phase = 1 if t<0.14 else 0
			sheet(STRIKE,24,dir*8+phase)
			body.rotation = -0.32*recoil
			pivot -= face*recoil*4
			blade = face.rotated(-1.7*recoil)
			shield.position.y += recoil*6
		hero.State.DEATH:
			shield.hide()
			sword.hide()
			var fall := smoothstep(0.13,0.57,t)
			phase = 7 if t<0.10 else (0 if t<0.32 else 6)
			sheet(ROLL,8,dir*8+phase)
			body.rotation = fall*1.34
			pivot += Vector2(9*fall,13*fall+sin(fall*PI)*3)
		_:
			phase = 2+int(hero.stride)%4 if hero.velocity.length()>1 else int(hero.stride)%2
			sheet(WALK,6,dir+8*phase)
			if hero.state==hero.State.BLOCK:
				shield.position = Vector2(0,-18)+face*11
				shield.scale = Vector2.ONE
				blade = face.rotated(-1.25)
				body.scale.y = 0.93
				pivot.y += 2
	body.position = pivot
	sword.rotation = blade.angle()+PI/2
	sword.position = pivot+Vector2(0,6)+blade*extension
	shadow.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),Vector2(3,3))*body.transform
