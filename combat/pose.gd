extends Node
const B = preload("res://combat/balance.gd")
const Grips = preload("res://combat/grips.gd")
const WALK = preload("res://village/art/walk.png")
const ROLL = preload("res://combat/art/roll.png")
const STRIKE = preload("res://combat/art/strike.png")
const EAST = preload("res://combat/art/east.png")

var hero
var body: Sprite2D
var shadow: Sprite2D
var sword: Sprite2D
var shield: Sprite2D
var forearm: Sprite2D
var trail := Line2D.new()
var phase := 0
var equipped := true
var show_trail := true
var last_tip := Vector2.ZERO
var winding := false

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
	forearm = sprite("east")
	forearm.region_enabled = true
	forearm.region_rect = Rect2(6*48+33,22,11,4)
	forearm.offset.x = -5
	shield = sprite("guard")
	shield.hframes = 8
	trail.top_level = true
	trail.width = 2.5
	trail.width_curve = Curve.new()
	trail.width_curve.add_point(Vector2.ZERO)
	trail.width_curve.add_point(Vector2.ONE)
	trail.default_color = Color(1,0.88,0.57,0.7)
	hero.add_child(trail)
	sword = sprite("sword")
	sword.offset.y = -11

func sheet(texture: Texture2D, rows: int, frame: int):
	var columns := 12 if texture==EAST else 8
	texture = wardrobe.get(texture,texture)
	for s in [body,shadow]:
		if s.texture!=texture:
			s.frame = 0
			s.texture = texture
			s.hframes = columns
			s.vframes = rows
		s.frame = frame

# Reorder locally, so equipment stays inside the player's Y-sort group.
func layer(item: Sprite2D, front: bool):
	if (item.get_index()>body.get_index())!=front:
		hero.move_child(item,body.get_index())

func animate():
	var face: Vector2 = hero.face
	var dir: int = hero.direction_index()
	var t: float = hero.elapsed
	var pivot := Vector2(0,-24)
	var blade := Vector2(signf(face.x) if absf(face.x)>0.1 else -face.y,-0.78).normalized()
	var hands: Vector4 = Grips.REST[dir]
	var guard_front := dir in [0,1,6,7]
	var blade_front := dir in [0,1,2,3,7]
	var tuck: bool = hero.state in [hero.State.DODGE,hero.State.DEATH]
	body.rotation = 0
	body.scale = Vector2.ONE
	body.self_modulate = Color(3,2,2) if hero.flash>0 else Color.WHITE
	match hero.state:
		hero.State.ATTACK:
			var timing: Vector3 = B.SWINGS[hero.combo]
			var wind := clampf(t/timing.x,0,1)
			var swing := clampf((t-timing.x)/timing.y,0,1)
			var rest := clampf((t-timing.x-timing.y)/timing.z,0,1)
			if dir==2:
				# Align first damage with forward extension, especially the high chop.
				var contact: int = [5,5,7][hero.combo]
				var follow: int = [8,9,9][hero.combo]
				if wind<1: phase = int(wind*contact)
				elif swing<1: phase = contact+int(swing*(follow-contact))
				else: phase = mini(11,follow+int(rest*(12-follow)))
				var index: int = hero.combo*12+phase
				sheet(EAST,3,index)
				hands = Grips.EAST_HANDS[index]
				blade = Vector2.from_angle(deg_to_rad(Grips.ANGLE[hero.combo][phase]))
			else:
				phase = int(wind*3) if wind<1 else (3+int(swing*3) if swing<1 else (6 if rest<0.55 else 7))
				sheet(STRIKE,24,8*(dir+hero.combo*8)+phase)
				hands = Grips.legacy(dir,phase)
				var bias := -1.0 if hero.combo==1 else 1.0
				var arc := lerpf(-0.72,-1.34,wind)+2.65*smoothstep(0,1,swing)
				if hero.combo==2: arc = -0.72-0.84*wind+2.03*swing
				blade = face.rotated(bias*arc).slerp(blade,smoothstep(0,1,rest))
				body.rotation = bias*arc*0.10*(1-rest)
				blade_front = blade.y>0 or blade_front
		hero.State.DODGE:
			phase = mini(7,int(t/B.ROLL_TIME*8))
			sheet(ROLL,8,dir*8+phase)
			pivot.y += 2
		hero.State.HURT:
			var recoil := sin(PI*pow(clampf(t/0.29,0,1),0.6))
			phase = 1 if t<0.14 else 0
			sheet(STRIKE,24,dir*8+phase)
			hands = Grips.legacy(dir,phase)
			body.rotation = -0.32*recoil
			pivot -= face*recoil*4
			blade = blade.rotated(-0.7*recoil)
		hero.State.DEATH:
			var fall := smoothstep(0.13,0.57,t)
			phase = 7 if t<0.10 else (0 if t<0.32 else 6)
			sheet(ROLL,8,dir*8+phase)
			body.rotation = fall*1.34
			pivot += Vector2(9*fall,13*fall+sin(fall*PI)*3)
		_:
			phase = 2+int(hero.stride)%4 if hero.velocity.length()>1 else int(hero.stride)%2
			sheet(WALK,6,dir+8*phase)
			hands = Grips.stride(dir,phase)
			var lift := smoothstep(0,1,hero.raise)
			body.scale.y -= 0.07*lift
			pivot.y += 2*lift
			var brace: Vector2 = face*(12.0-3.0*hero.impact_left/0.14)+Vector2(face.y*6,1+Grips.STEP[phase])
			hands.z = lerpf(hands.z,brace.x,lift)
			hands.w = lerpf(hands.w,brace.y,lift)
			var low := Vector2(-1 if dir in [0,1,2,3] else 1,0.52).normalized()
			blade = blade.slerp(low,lift)
	body.position = pivot
	# The far hand needs clearance for the rim when seen edge-on.
	if dir==2: hands.z = maxf(hands.z,8)
	if dir==6: hands.z = minf(hands.z,-7)
	shield.frame = dir
	shield.position = (body.transform*Vector2(hands.z,hands.w)).round()
	shield.self_modulate = Color(1.7,1.5,1.2) if hero.impact_left>0.09 else Color.WHITE
	sword.rotation = blade.angle()+PI/2
	sword.position = (body.transform*Vector2(hands.x,hands.y)).round()
	# Foreshorten downward sweeps in the ground plane, keeping the grip fixed.
	sword.scale.y = clampf((4-sword.position.y)/(28*maxf(0.01,blade.y)),0.5,1.0)
	sword.visible = equipped and armed and not tuck
	shield.visible = equipped and defended and not tuck
	forearm.position = shield.position
	forearm.rotation = (shield.position-pivot).angle()
	forearm.visible = shield.visible and (dir in [2,6] or hero.raise>0) and (shield.position-pivot).length()>6
	layer(forearm,guard_front)
	layer(shield,guard_front)
	if forearm.get_index()>shield.get_index(): hero.move_child(forearm,shield.get_index())
	layer(sword,blade_front)
	var world_tip := sword.to_global(Vector2(0,-27))
	if hero.active and show_trail and sword.visible:
		# Keep past tips in world space while the actor steps forward.
		if winding: trail.add_point(trail.to_local(last_tip))
		var tip := trail.to_local(world_tip)
		if trail.points.is_empty() or trail.points[-1]!=tip:
			trail.add_point(tip)
			if trail.get_point_count()>3: trail.remove_point(0)
	else:
		trail.clear_points()
	winding = hero.state==hero.State.ATTACK and hero.elapsed<B.SWINGS[hero.combo].x
	last_tip = world_tip
	shadow.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),Vector2(3,3))*body.transform

var wardrobe := {}
var armed := true
var defended := true
const ART = "res://inventory/art/"

func dress(pack):
	armed = pack.gear.has("Main hand")
	defended = pack.gear.has("Off hand")
	for slot in ["Main hand","Off hand","Chest"]:
		var visual = pack.catalog[pack.gear[slot]].visual if pack.gear.has(slot) else ""
		if slot=="Chest":
			wardrobe.clear()
			for base in [WALK,STRIKE,ROLL,EAST]:
				var path = ART+visual+"_"+base.resource_path.get_file()
				if visual and ResourceLoader.exists(path): wardrobe[base] = load(path)
			forearm.texture = wardrobe.get(EAST,EAST)
		else:
			var part = sword if slot=="Main hand" else shield
			var path = ART+visual+"_held.png"
			part.texture = load(path) if visual and ResourceLoader.exists(path) else load("res://combat/art/"+("sword" if part==sword else "guard")+".png")
	animate()
