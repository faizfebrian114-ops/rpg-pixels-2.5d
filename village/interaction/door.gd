extends VillageInteractive

var permission:Callable
var opened := false

func install(title: String):
	setup("legacy/buildings/door",title,"",Vector2(32,14))
	sprite.scale = Vector2(0.96,0.84)
	shade.hide()

func prompt() -> String:
	return ("Tutup · " if opened else "Buka · ")+caption

func use(player: Node2D) -> String:
	if not opened and permission.is_valid():
		var reason=permission.call()
		if reason: return reason
	if opened and abs(player.global_position.x-global_position.x)<23 and abs(player.global_position.y-global_position.y+7)<22:
		return "Mundur sedikit untuk menutup pintu."
	if permission.is_valid() and opened and Rect2(-97,-130,194,132).has_point(player.global_position-global_position):
		return "Tutup pintu setelah keluar."
	opened = not opened
	sprite.visible = not opened
	blocker.collision_layer = 0 if opened else 1
	return ""
