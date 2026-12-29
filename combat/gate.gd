extends CanvasLayer

const GATE = Vector2(2448,1615)
@onready var village = get_parent()
@onready var player = village.get_node("Depth/Player")

func _ready():
	var prompt := Label.new()
	prompt.text = "[E]   Masuk arena latihan"
	prompt.position = Vector2(233,338)
	prompt.add_theme_constant_override("outline_size",6)
	prompt.add_theme_font_size_override("font_size",14)
	add_child(prompt)
	hide()

func _physics_process(_dt):
	visible = player.position.distance_to(GATE)<52

func _unhandled_key_input(event):
	if visible and event.pressed and not event.echo and event.keycode==KEY_E:
		hide()
		get_viewport().set_input_as_handled()
		call_deferred("enter")

func enter():
	hide()
	var arena = load("res://CombatTest.tscn").instantiate()
	arena.rowan = village
	village.hide()
	village.get_node("Focus").hide()
	village.process_mode = Node.PROCESS_MODE_DISABLED
	player.remove_from_group("player")
	get_tree().root.add_child(arena)
	get_tree().current_scene = arena
