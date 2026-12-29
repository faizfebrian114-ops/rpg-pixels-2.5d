extends Node2D

var crown: Sprite2D

func plant(species: String):
	crown = VillageArt.draw_at(self,"flora/"+species,Vector2.ZERO)
	crown.material = VillageArt.WIND
	VillageArt.cast(crown)
	VillageArt.block(self,Vector2(0,-8),Vector2(22,16))
	var visible_area := VisibleOnScreenNotifier2D.new()
	visible_area.rect = Rect2(-80,-155,160,170)
	visible_area.screen_entered.connect(set_process.bind(true))
	visible_area.screen_exited.connect(set_process.bind(false))
	add_child(visible_area)
	set_process(false)

func _process(delta):
	var local := to_local(get_tree().get_first_node_in_group("player").global_position)
	var behind: bool = local.y < 0 and local.y > -crown.texture.get_height() and absf(local.x)<crown.texture.get_width()*0.45
	crown.modulate.a = move_toward(crown.modulate.a,0.35 if behind else 1.0,delta*5)
