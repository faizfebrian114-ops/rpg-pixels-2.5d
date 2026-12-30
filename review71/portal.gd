extends Node2D
var age := 0.0
var speed := 1.0
var running := true
var effects := true
var power := 0.0
var energy = ColorRect.new()
var audio = AudioStreamPlayer2D.new()
var lamp
var active := false
var clock := 0.0

func _ready():
	var ring = Sprite2D.new()
	ring.texture = preload("res://review71/art/portal.png")
	ring.offset.y = -58
	add_child(ring)
	VillageArt.cast(ring)
	energy.position = Vector2(-37,-99)
	energy.size = Vector2(74,74)
	energy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	energy.material = ShaderMaterial.new()
	energy.material.shader = preload("res://review71/rift.gdshader")
	energy.material.set_shader_parameter("cloud",preload("res://review71/art/noise.png"))
	add_child(energy)
	VillageArt.light(self,Vector2(0,-60),0)
	lamp = get_child(-1)
	lamp.texture_scale = 4
	lamp.color = Color("58caff")
	audio.stream = preload("res://review71/rift.ogg")
	add_child(audio)
	advance(0)

func activate(on):
	active = on
	age = 0
	power = 0
	if on: audio.play()
	else: audio.stop()

func advance(dt):
	if running:
		clock += dt*speed
		if active: age += dt*speed
	power = smoothstep(0,1.2,age) if active else 0
	energy.visible = effects and active
	energy.material.set_shader_parameter("clock",clock)
	energy.material.set_shader_parameter("power",power)
	lamp.energy = power*(0.85+0.13*sin(clock*4)) if effects else 0
	queue_redraw()

func _draw():
	if not active or not effects: return
	for i in 42:
		var f = fposmod(clock*0.37+i*0.618,1)
		var p = Vector2.from_angle(i*3.7+clock*0.7)*(24+f*30)+Vector2(0,-62-f*18)
		draw_rect(Rect2(p.round(),Vector2.ONE*(1+i%2)),Color(0.5,0.96,1,power*sin(PI*f)))
