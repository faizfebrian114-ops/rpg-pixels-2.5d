extends Node2D

const RESIDENT = preload("res://heroines/Resident.tscn")
# Clockwise loop around the cobbles, offset for each resident.
const ROUTE = [Vector2(0,22),Vector2(16,38),Vector2(38,38),Vector2(54,22),
	Vector2(54,0),Vector2(38,-16),Vector2(16,-16),Vector2.ZERO]
var cast := []
var stop := -1
var age := 0.0
var stage := -1
var automatic := true
var cards := []
@onready var hero = $Rowan/Depth/Player
@onready var camera = hero.get_node("Camera2D")

func _ready():
	$Rowan/Focus.hide()
	$Rowan/Focus.process_mode = Node.PROCESS_MODE_DISABLED
	$Review/Legend.move_to_front()
	hero.position = Vector2(1374,1503)
	camera.offset = Vector2(80,-16)
	camera.reset_smoothing()
	for id in 3:
		var resident = RESIDENT.instantiate()
		resident.actor = id
		resident.position = Vector2(1418+46*id,1503)
		$Rowan/Depth.add_child(resident)
		cast.append(resident)
		add_reference(resident)
	show_stage(0)

func show_stage(next:int):
	stage = next
	for card in cards:
		card.visible = stage == 1
	age = 0
	stop = 0 if stage==2 else -1
	if automatic:
		camera.zoom = Vector2.ONE * (1 if stage==0 else (2 if stage==2 else 3))
	for resident in cast:
		resident.gesture(stage-3 if stage>=3 else -1)

func _physics_process(delta):
	age += delta
	var arrived := true
	for resident in cast:
		var target:Vector2 = resident.home
		if stop>=0:
			target += ROUTE[stop]
		resident.tick(delta,target)
		if resident.position.distance_to(target)>0.8:
			arrived = false
	if stop>=0 and arrived:
		stop += 1
		if stop==ROUTE.size():
			stop = -1
			show_stage(3 if automatic else 1)
	elif automatic and (age>=2.8 if stage!=2 else age>=10):
		show_stage((stage+1)%11)
	var names := PackedStringArray()
	for resident in cast:
		names.append(resident.NAMES[resident.actor]+" · "+resident.title())
	$Review/Legend.text = "     |     ".join(names)

func _unhandled_key_input(event):
	if not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_P:
			for card in cards:
				card.visible = not card.visible
		KEY_Z:
			for card in cards:
				card.hide()
			automatic = false
			camera.zoom = Vector2.ONE*(1+int(camera.zoom.x)%3)
		KEY_SPACE:
			automatic = not automatic
			if automatic:
				show_stage(0)
		KEY_W,KEY_A,KEY_S,KEY_D,KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN:
			automatic = false
		KEY_E:
			automatic = false
			var nearest = null
			var best := 45.0
			for resident in cast:
				var distance:float = resident.position.distance_to(hero.position)
				if distance<best:
					nearest = resident
					best = distance
			if nearest:
				stop = -1
				nearest.gesture((nearest.action+1)%8)
		KEY_T:
			automatic = false
			show_stage(2)
		KEY_ESCAPE:
			get_tree().quit()
		_:
			if event.keycode>=KEY_0 and event.keycode<=KEY_8:
				automatic = false
				show_stage(1 if event.keycode==KEY_0 else event.keycode-KEY_1+3)

# Face plates are only used by this review scene.
func add_reference(resident):
	var id:int = resident.actor
	var card := Panel.new()
	var trim := StyleBoxFlat.new()
	trim.bg_color = Color("14152b")
	trim.border_color = Color("e3bb73")
	trim.set_border_width_all(1)
	card.add_theme_stylebox_override("panel",trim)
	card.size = Vector2(100,91)
	card.position = Vector2(320+(resident.home.x-1454)*3-50,7)
	$Review.add_child(card)
	var crop := Control.new()
	crop.clip_contents = true
	crop.position = Vector2.ONE
	crop.size = card.size-Vector2(2,2)
	card.add_child(crop)
	var face := Sprite2D.new()
	face.texture = load("res://portraits/art/"+resident.NAMES[id].to_lower()+".png")
	face.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	face.centered = false
	face.scale = Vector2.ONE*0.19
	face.position = Vector2(49,46) - preload("res://portraits/portrait.gd").BRIDGE[id]*0.19
	crop.add_child(face)
	cards.append(card)
