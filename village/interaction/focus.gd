extends CanvasLayer

var target: Node2D
var timer := 0.0
@onready var player = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	timer -= delta
	$Message.visible = timer > 0
	target = null
	var best := 48.0
	for item in get_tree().get_nodes_in_group("usable"):
		var distance: float = player.global_position.distance_to(item.global_position)
		if distance >= best:
			continue
		var query := PhysicsRayQueryParameters2D.create(player.global_position,item.global_position,1,[player.get_rid(),item.blocker.get_rid()])
		if player.get_world_2d().direct_space_state.intersect_ray(query).is_empty():
			target = item
			best = distance
	$Hint.visible = target != null
	if target:
		var detail=target.get_meta("service_hours","")
		if not detail: detail=target.get_meta("activity","")
		$Hint.text = "[E]  "+target.prompt()+(" · "+detail if detail else "")
		var width=clampf($Hint.get_theme_font("font").get_string_size($Hint.text,0,-1,13).x+20,258,620)
		$Hint.size.x=width
		$Hint.position.x=(640-width)/2

func _unhandled_key_input(event: InputEvent):
	if target and event.pressed and not event.echo and event.keycode == KEY_E:
		if target.has_meta("speaker"):
			get_viewport().set_input_as_handled()
			var world=get_tree().current_scene
			var id=target.get_meta("speaker")
			if world.get("social_panel") and world.bonds.records[id].met:
				world.social_panel.begin(id)
			else: world.dialogue.begin(id)
			return
		var shop = target.get_meta("shop","")
		if shop:
			get_tree().current_scene.menu.open(shop)
			get_viewport().set_input_as_handled()
			return
		var response = target.use(player)
		if target.get_meta("service_hours",""): response=target.get_meta("service_hours")
		if target.has_meta("resident"): target.set_meta("talk_until",Time.get_ticks_msec()+3500)
		timer = 3.5 if response else 0.0
		$Message.text = response
		$Hint.text = "[E]  "+target.prompt()
