extends VillageInteractive

var opened := false

func install(title: String):
	setup("legacy/buildings/door",title,"",Vector2(32,14))
	sprite.scale = Vector2(0.96,0.84)
	shade.hide()

func prompt() -> String:
	return ("Tutup · " if opened else "Buka · ")+caption

func use(player: Node2D) -> String:
	if opened and abs(player.global_position.x-global_position.x)<23 and abs(player.global_position.y-global_position.y+7)<22:
		return "Mundur sedikit untuk menutup pintu."
	opened = not opened
	sprite.visible = not opened
	blocker.collision_layer = 0 if opened else 1
	return ""
