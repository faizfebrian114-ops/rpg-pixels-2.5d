extends CharacterBody2D

const NAMES = ["Elysia","Scarlett","Selene"]
const SHARED = ["Bicara","Menyapa","Senang","Malu"]
const WORK = [
	["Berdoa","Membuka buku","Meracik ramuan","Gugup"],
	["Berjaga","Melipat tangan","Memeriksa pedang","Memberi aba-aba"],
	["Membaca","Memeriksa ramuan","Meneliti relik","Menggoda"]
]
const SPEED := 42.0
var actor:int
var home:Vector2
var direction := 0
var phase := 0.0
var turn_delay := 0.0
var action := -1
var busy := false
var shade:Sprite2D
@onready var body := $Body as Sprite2D

func _ready():
	home = position
	body.texture = load("res://heroines/art/"+NAMES[actor].to_lower()+".png")
	shade = VillageArt.cast(body)
	phase = actor * 0.28

func title() -> String:
	if action < 0:
		return "Berjalan" if velocity.length_squared()>0 else "Diam"
	return SHARED[action] if action<4 else WORK[actor][action-4]

func face(target:int, delta:float):
	turn_delay -= delta
	if direction != target and turn_delay <= 0:
		direction = posmod(direction + (1 if posmod(target-direction,8)<=4 else -1),8)
		turn_delay = 0.065

func gesture(which:int):
	action = which
	phase = 0

func tick(delta:float, target:Vector2):
	var gap := target-position
	var walking := gap.length() > 0.75 and action < 0
	velocity = Vector2.ZERO
	if walking:
		var heading := posmod(roundi(atan2(gap.x,gap.y)*4/PI),8)
		face(heading,delta)
		if direction == heading:
			velocity = gap.limit_length(SPEED*delta)/delta
	elif action >= 0:
		face(0,delta)
	move_and_slide()
	var moving := get_position_delta().length_squared()>0.001
	if moving != busy:
		phase = 0
		busy = moving
	phase += delta
	if action >= 0 and direction == 0:
		var beat := int(phase*3.4)%6
		body.frame = 48 + action*2 + int(beat>=2 and beat<=4)
	elif moving:
		body.frame = 16 + 8*(int(phase*7.5)%4) + direction
	else:
		body.frame = 8*(int(phase*1.55)%2) + direction
	shade.frame = body.frame

# Focus ignores the speaker's own collision body when checking line of sight.
var blocker:CharacterBody2D:
	get: return self

func prompt():
	return "Bicara · "+NAMES[actor]
