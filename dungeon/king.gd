extends Node2D
# Indices in king.png. Repeated frames hold load and contact longer than transit.
const CLIPS = {
	"Idle":[0,0,0,1,1,1,9,9,1,1,0,0],
	"Walk":[32,33,34,35,36,37,32,33,34,35,36,37],
	"Anticipation":[0,9,5,5,6,6,6,6],
	"Horizontal slash":[0,5,6,38,38,39,7,7,8,8,9,0],
	"Heavy slash":[0,10,11,11,25,25,25,24,26,26,14,14,9,0],
	"Ground slam":[5,10,11,12,12,12,26,13,13,13,27,27,14,5,0],
	"Summon":[0,20,21,21,22,22,22,15,15,15,21,20,0],
	"Hurt":[0,17,28,28,23,23,9,0],
	"Phase transition":[0,23,23,20,21,15,16,16,16,16,16,22,21,20,0],
	"Death":[0,17,28,28,29,29,18,18,30,30,31,31,19,19,19,19,19,19]
}
const EYES = [
	[111,61],[108,60],[118,65],[120,67],[123,63],[119,61],[128,65],[130,71],
	[117,65],[116,61],[116,64],[113,65],[119,74],[135,83],[130,79],[106,60],
	[98,56],[85,60],[137,100],[152,131],[116,61],[111,60],[107,58],[127,82],
	[107,68],[104,65],[139,80],[129,86],[100,57],[122,82],[128,96],[156,127],
	[121,65],[117,66],[116,64],[124,66],[119,65],[121,63],[125,65],[107,67]
]
var sprite = Sprite2D.new()
var glow = Sprite2D.new()
var shade
var effects := true
var index := 0
var step := 0

func _ready():
	sprite.texture = preload("res://dungeon/art/king.png")
	sprite.hframes = 8
	sprite.vframes = 5
	sprite.offset.y = -70
	add_child(sprite)
	shade = VillageArt.cast(sprite)
	var gradient = GradientTexture2D.new()
	gradient.width = 8
	gradient.height = 8
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(0.5,0.5)
	gradient.fill_to = Vector2(0.5,1)
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = PackedColorArray([Color("b5ffff"),Color("0de9ed00")])
	glow.texture = gradient
	add_child(glow)

func sample(clip,frame):
	index = clip
	step = frame
	var key = CLIPS.values()[clip][frame]
	sprite.frame = key
	shade.frame = key
	var eye = EYES[key]
	glow.position = Vector2(eye[0]-104,eye[1]-150)
	glow.visible = effects and not (clip==9 and frame>=6)
	sprite.self_modulate = Color(1.55,1.1,1.0) if effects and clip==7 and frame in [1,2] else Color.WHITE
	queue_redraw()

func _draw():
	if not effects: return
	if index==9 and step>=6: return
	if index==5 and step in [7,8,9,10]:
		draw_arc(Vector2(42,0),14+(step-7)*18,0,TAU,40,Color(1,0.74,0.35,(11-step)*0.2),1)
	if index in [6,8] and step in [5,6,7,8,9]:
		for i in 12:
			var p = Vector2(sin(i*5.7)*56,-fposmod(i*21+step*8,120))
			draw_rect(Rect2(p,Vector2(1,2)),Color("71d5da"))
