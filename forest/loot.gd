extends Sprite2D
var world
var items: Dictionary

func setup(scene,p: Vector2,table: Dictionary):
	world = scene
	position = p
	items = table
	texture = preload("res://forest/art/pouch.png")
	offset.y = -7
	var shadow := VillageArt.cast(self)
	tree_exiting.connect(shadow.queue_free)

func _physics_process(_dt):
	if world.hero.stats.hp>0 and position.distance_to(world.hero.position)<29 and world.hero.weapon.clear_line(position):
		world.collect(items)
		queue_free()
