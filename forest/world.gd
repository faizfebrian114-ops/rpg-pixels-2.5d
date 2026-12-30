extends "res://combat/arena.gd"
const MONSTER = preload("res://forest/Monster.tscn")
const BOUNDS = Vector2i(2304,1440)
const CHEST = Vector2(784,293)
@export var zones: Array[Resource] = []
@export var population_limit := 16
@export var wake_radius := 560.0
var spawner = preload("res://forest/spawns.gd").new()
var debug = preload("res://forest/debug.gd").new()
var gap := 0.0
var bag := {}
var message := Label.new()
var notice := ""
var left := 0.0
var chest: Sprite2D
var opened := false

func safe(p: Vector2) -> bool:
	return p.x<320

func _ready():
	hero.fx = fx
	fx.camera = hero.get_node("Camera2D")
	fx.camera.limit_right = BOUNDS.x
	fx.camera.limit_bottom = BOUNDS.y
	fx.camera.make_current()
	hero.position = Vector2(215,528)
	hero.spawn = hero.position
	hud.hero = hero
	$UI.add_child(message)
	message.position = Vector2(85,310)
	message.add_theme_font_size_override("font_size",12)
	message.add_theme_constant_override("outline_size",4)
	add_child(debug)
	debug.z_index = 8
	preload("res://forest/land.gd").new().build(self)
	nav.cell_size = Vector2(16,16)
	nav.offset = Vector2(8,8)
	build_grid(BOUNDS)
	spawner.register(self)

func spawn_at(data: Resource, p: Vector2, group: int):
	var m = MONSTER.instantiate()
	$Depth.add_child(m)
	m.position = p
	m.setup(self,data,group)
	foes.append(m)
	return m

func _physics_process(dt):
	gap = maxf(0,gap-dt)

	spawner.tick(dt)
	left -= dt

func shoot(m):
	var arrow = preload("res://forest/arrow.gd").new()
	$Depth.add_child(arrow)
	arrow.launch(self,m)

func drop(m):
	var pickup = preload("res://forest/loot.gd").new()
	$Depth.add_child(pickup)
	pickup.setup(self,m.position,m.spec.loot)

func collect(table: Dictionary):
	var parts := PackedStringArray()
	for key in table:
		bag[key] = bag.get(key,0)+table[key]
		parts.append("+%d %s (%d)"%[table[key],key,bag[key]])
	notice = "    ".join(parts)
	left = 2.5
	return true

func _process(_dt):
	var p: Vector2 = hero.position
	hud.near_gate = p.distance_to(GATE)<53
	hud.zone = "Gerbang Rowan" if safe(p) else "Reruntuhan" if p.x>1380 and p.y<650 else "Kemah Orc" if p.x>1760 else "Kemah Goblin" if p.x>1330 else "Sarang serigala" if p.x>930 else "Rimba Rowan"
	message.text = notice if left>0 else ""
	if p.distance_to(CHEST)<48 and not opened: message.text = "[E]  Buka peti"
	if p.distance_to(Vector2(2032,270))<86: message.text = "Gerbang bawah tanah tersegel"
	if p.distance_to(Vector2(1280,656))<56: message.text = "Utara · Reruntuhan      Tenggara · Perkemahan"
	debug.visible = hud.debug_enabled
	if debug.visible: debug.queue_redraw()

func _unhandled_key_input(event: InputEvent):
	if get_tree().paused or hero.stats.hp<=0: return
	if event.pressed and not event.echo and event.keycode==KEY_E and hero.position.distance_to(CHEST)<48 and not opened:
		opened = true
		chest.texture = VillageArt.texture("opened")
		collect({"Gold": 30})
	elif hero.position.distance_to(GATE)<53:
		super(event)
