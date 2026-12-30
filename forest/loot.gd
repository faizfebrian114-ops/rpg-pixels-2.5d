extends Sprite2D
var world
var locked := false
var retry := 0.0
var items: Dictionary

func setup(scene,p: Vector2,table: Dictionary):
	world = scene
	add_to_group("pouches")
	position = p
	items = table
	texture = preload("res://forest/art/pouch.png")
	offset.y = -7
	var shadow := VillageArt.cast(self)
	tree_exiting.connect(shadow.queue_free)

func _physics_process(dt):
	var distance = position.distance_to(world.hero.position)
	if distance>=29:
		locked = false
		return
	retry -= dt
	if locked or retry>0 or world.hero.stats.hp<=0: return
	retry = 0.4
	if world.hero.weapon.clear_line(position) and world.collect(items):
		remove_from_group("pouches")
		queue_free()
