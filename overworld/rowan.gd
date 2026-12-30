extends "res://village/world/village.gd"

# The original lots and paths stay resident. No walls on east or south.
func _ready():
	rng.seed = 319
	village()
	farm()
	scatter()
	for layer in $Terrain.get_children():
		if layer is Sprite2D: layer.region_rect.size = Vector2(12800,12800)

func lots():
	var result = LOTS.duplicate(true)
	for person in preload("res://dialogue/catalog.gd").PEOPLE.values():
		result[person.lot][2] = "workplace"
		result[person.lot][3] = person.place
	result[0][2] = "raid"
	result[0][3] = "Guild Raid"
	result[4][2] = "church"
	result[5][2] = "guard"
	result[6][2] = "alchemy"
	return result

# A pre-M8 save may be standing in what is now a pew, wall or workbench.
func legacy_spawn(saved:Vector2, pre_dialogue:=true) -> Vector2:
	for i in [0,4,5,6]:
		if i==0 and not pre_dialogue: continue
		var home = homes[i]
		var p = saved-home.position
		for room in home.rooms:
			if room.grow(14).has_point(p): return home.position+Vector2.DOWN*32
	return saved
