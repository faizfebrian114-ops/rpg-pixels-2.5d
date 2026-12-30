extends Sprite2D

const IDS = ["elysia", "scarlett", "selene"]
# Slots 1–4 use the approved atlas, 5–8 the second, 9–10 combine layers.
const SLOTS = [[0,1,2,9,4,5,6,7,8], [0,1,2,3,4,5,6,7,8], [0,10,2,3,4,5,6,7,8]]
const BRIDGE = [Vector2(517,247), Vector2(512,276), Vector2(501,314)]
const ANCHOR = [Vector2(320,241), Vector2(322,210), Vector2(322,210)]
const FACTOR = [Vector2(2.38,2.48), Vector2(2.42,2.68), Vector2(2.31,2.43)]
var actor := -1
var emotion := 0
var animated := true
var age := 0.0
var elapsed := 0.0
var ink := ShaderMaterial.new()

func _init():
	centered = false
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ink.shader = preload("res://portraits/face.gdshader")
	material = ink

func present(id:int, mood:int):
	var old := emotion
	if actor != id:
		actor = id
		age = 0
		old = mood
		var path := "res://portraits/art/" + str(IDS[id])
		texture = load(path + ".png")
		ink.set_shader_parameter("extra", load(path + "_extra.png"))
		ink.set_shader_parameter("faces", load(path + "_faces.png"))
		ink.set_shader_parameter("bridge", BRIDGE[id])
		ink.set_shader_parameter("tile_anchor", ANCHOR[id])
		ink.set_shader_parameter("tile_scale", FACTOR[id])
	emotion = mood
	elapsed = 0
	ink.set_shader_parameter("previous", SLOTS[id][old])
	ink.set_shader_parameter("current", SLOTS[id][emotion])
	_process(0)

func _process(delta):
	if actor < 0:
		return
	age += delta
	elapsed += delta
	var phase := fmod(age, 12.7)
	var blink := 0.0
	for when in [1.34, 5.72, 6.04, 9.42]:
		var t:float = phase - when
		blink = maxf(blink,smoothstep(-0.08,-0.016,t)*(1.0-smoothstep(0.025,0.134,t)))
	ink.set_shader_parameter("blink", blink if animated else 0.0)
	ink.set_shader_parameter("blend", smoothstep(0, 0.17, elapsed) if animated else 1.0)
	var rise := 1.5 * sin(age * (1.66+0.09*actor)) - (2.0 if emotion==0 else 4.0) * sin(PI * minf(elapsed / 0.32, 1.0))
	position.y = rise if animated else 0.0
