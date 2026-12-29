extends "res://village/world/village.gd"

# The original lots and paths stay resident. No walls on east or south.
func _ready():
	rng.seed = 319
	village()
	farm()
	scatter()
	for layer in $Terrain.get_children():
		if layer is Sprite2D: layer.region_rect.size = Vector2(12800,12800)
