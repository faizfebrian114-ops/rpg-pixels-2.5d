extends VillageInteractive
var action := ""
var destination := Vector2.ZERO

func use(player:Node2D) -> String:
	match action:
		"clinic":
			player.stats.adjust(player.stats.maximum)
			return "Luka dirawat. HP pulih."
		"rest":
			player.stats.stamina = player.stats.max_sp
			player.stats.exhausted = false
			return "Beristirahat sejenak. Stamina pulih."
		"sleep":
			get_tree().current_scene.dial.request(true)
		"Peti","Meja","Kalender":
			get_tree().current_scene.household.request(action)
		"ledger":
			return get_tree().current_scene.save_game()
		"route":
			if player.state!=player.State.MOVE: return "Tunggu hingga gerakan selesai."
			player.position = destination
			player.get_node("Camera2D").reset_smoothing()
	return message
