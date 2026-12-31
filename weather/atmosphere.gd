extends Node

const QUALITY_PATH = "user://rowan_weather.cfg"
const TIERS = ["Minimal","Ringan","Penuh"]
var veil = preload("veil.gd").new()
var world
var forecast

func setup(w):
	world=w
	forecast=w.weather
	w.get_node("UI").add_child(veil)
	w.get_node("UI").move_child(veil,0)
	var config := ConfigFile.new()
	if config.load(QUALITY_PATH)==OK:
		var tier=config.get_value("effects","quality",2)
		if tier is int: veil.quality=clampi(tier,0,2)
	var reactions = preload("responses.gd").new()
	add_child(reactions)
	reactions.setup(w)

func _unhandled_key_input(event):
	if event is InputEventKey and event.keycode==KEY_F4 and event.pressed and not event.echo:
		veil.quality=(veil.quality+1)%3
		var config := ConfigFile.new()
		config.set_value("effects","quality",veil.quality)
		world.notice="Efek cuaca · "+TIERS[veil.quality]
		if config.save(QUALITY_PATH)!=OK: world.notice+=" (sesi ini saja)"
		world.left=2
		get_viewport().set_input_as_handled()
