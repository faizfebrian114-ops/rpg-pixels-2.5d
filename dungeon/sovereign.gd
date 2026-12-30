extends CharacterBody2D
# Clip, first contact frame, damage, range and half angle in radians.
const MOVES = {
	"slash":[7,5,25,88,1.18], "sweep":[8,6,29,101,2.24],
	"heavy":[9,7,42,114,.58], "slam":[10,7,45,118,PI],
	"wave":[11,6,34,219,.72], "summon":[12,7,0,0,0]
}
const PATTERNS = [
	["slash","sweep","heavy","slash","heavy"],
	["slam","summon","slash","wave","sweep","heavy"],
	["wave","slash","sweep","slam","heavy","slash","summon"]
]
const NAMES = ["Fallen Warrior","Undead King","King’s Wrath"]
var world
var hero
var actor = preload("res://review71/actor.gd").new()
var weapon = preload("res://combat/weapon.gd").new()
var hp = 1200
var phase = 0
var turn = 0
var state = "sleep"
var age = 0.
var pace = 1.
var move = ""
var face = Vector2.DOWN
var home
var motion = preload("res://forest/motion.gd").new()
var spec = preload("res://forest/species/bone.tres")
var landed = false
var follow = false
var chain = false
var flash = 0.

func setup(area):
	world = area
	hero = world.hero
	add_child(actor)
	add_child(weapon)
	weapon.configure(self,false)
	weapon.hurt.get_child(0).shape.radius = 16
	motion_mode = MOTION_MODE_FLOATING
	collision_mask = 3
	var feet = CollisionShape2D.new()
	feet.shape = CircleShape2D.new()
	feet.shape.radius = 12
	add_child(feet)
	home = world.pos(52,7)+Vector2(0,16)
	reset()

func reset():
	hp = 1200
	turn = 0
	phase = 0
	position = home
	actor.scale.x = 1
	collision_layer = 2
	weapon.hurt.collision_layer = 0
	chain = false
	motion.refresh = 0
	change("sleep",0)

func change(next,clip):
	state = next
	age = 0.
	actor.select(clip)
	queue_redraw()

func engage():
	world.fx.camera.zoom = Vector2.ONE
	world.fx.camera.position = Vector2.ZERO
	weapon.hurt.collision_layer = 8
	world.music(preload("res://dungeon/oath.ogg"))
	change("seek",4)

func receive(amount,source):
	if not hp or not weapon.hurt.collision_layer or not weapon.clear_line(source): return
	hp = maxi(0,hp-amount)
	world.fx.impact(position,amount,false,source.direction_to(position))
	flash = .1
	if not hp:
		weapon.hurt.collision_layer = 0
		collision_layer = 0
		world.clear_minions()
		world.score.stop()
		change("death",16)
	elif phase<2 and hp<=[780,360][phase]:
		phase += 1
		turn = 0
		chain = false
		world.say(NAMES[phase])
		change("phase",14)
	elif state=="recover" and age<.3:
		actor.select(13)

func start_attack(key,combo=false):
	move = key
	face = position.direction_to(hero.position)
	actor.scale.x = -1 if face.x<0 else 1
	landed = false
	chain = combo
	follow = not combo and key=="slash" and (phase>0 or turn==4)
	pace = [1.,1.09,1.21][phase]
	change("wind",6)

func strike():
	var a = MOVES[move]
	world.fx.sound("swing")
	if move=="summon":
		world.summon(position)
		return
	var diff = hero.position-position
	if diff.length()>a[3] or abs(face.angle_to(diff))>a[4] or not weapon.clear_line(hero.position): return
	hero.receive(a[2],position,move=="slam")

func _physics_process(dt):
	if world.fx.freeze>0 or not hero.stats.hp or state=="done": return
	age += dt
	flash = maxf(0,flash-dt)
	actor.modulate = Color(1.95,.72,.63) if flash>0 else Color(1.26,1.27,1.31)
	var d = position.distance_to(hero.position)
	var offset = hero.position-position
	if offset.y<0 and offset.y> -108 and abs(offset.x)<35: actor.modulate.a = .52
	match state:
		"sleep":
			if d<167 and world.flags.has("crown"):
				world.lock_arena()
				world.fx.camera.zoom = Vector2.ONE*1.13
				world.sfx.play()
				change("intro",1)
		"intro":
			world.fx.camera.position = (position-hero.position).limit_length(140)*smoothstep(0,.42,age)*(1.-smoothstep(2.26,2.9,age))
			if age>=1.5 and actor.clip==1: actor.select(2)
			if age>=2.9: engage()
		"seek":
			var pattern = PATTERNS[phase]
			var next = pattern[turn%pattern.size()]
			var distance = 184 if next in ["wave","summon"] else 71
			if d<distance and weapon.clear_line(hero.position):
				turn += 1
				start_attack(next)
			else:
				motion.go(self,hero.position,1+phase*.23,dt)
				actor.scale.x = -1 if face.x<0 else 1
				move_and_slide()
		"wind":
			if age>(.14 if chain else .31)/pace: change("strike",MOVES[move][0])
		"strike":
			var a = MOVES[move]
			actor.cursor = minf(age*10*pace,actor.CLIPS.values()[a[0]].size()-.01)
			actor.sample()
			if actor.step>=a[1] and not landed:
				landed = true
				strike()
			if actor.cursor>=actor.CLIPS.values()[a[0]].size()-.02:
				if follow and d<96: start_attack("heavy" if phase<2 else "sweep",true)
				else: change("recover",15)
		"phase","recover","death":
			var duration = 1.8 if state=="death" else 1.5 if state=="phase" else [.9,.72,.53][phase]
			if age>=duration:
				if state=="death":
					state = "done"
					hide()
					world.complete()
					return
				change("seek",4)
	if state!="strike":
		actor.cursor = minf(actor.cursor+dt*(9 if state=="seek" else 10),actor.CLIPS.values()[actor.clip].size()-.01)
		if state=="seek": actor.cursor = fposmod(age*9,12)
		actor.sample()
	queue_redraw()

func _draw():
	if state not in ["wind","strike"] or landed: return
	var a = MOVES[move]
	var origin = face.angle()
	var color = Color("ffad55") if move!="slam" else Color("f56afa")
	if move=="summon":
		draw_arc(Vector2.ZERO,52,0,TAU,64,Color.CYAN,2)
		return
	var arc = PackedVector2Array([Vector2.ZERO])
	for j in 49:
		arc.append(Vector2.from_angle(origin-a[4]+j*a[4]/24.)*a[3])
	draw_colored_polygon(arc,Color(color,.22))
	draw_arc(Vector2.ZERO,a[3],origin-a[4],origin+a[4],48,color,2)
	if move=="slam":
		draw_string(ThemeDB.fallback_font,Vector2(-60,-111),"DODGE  •  TAK BISA DIBLOK",0,-1,10,color)
