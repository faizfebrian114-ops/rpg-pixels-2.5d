extends Node2D
# Sample the actual pose controller, without advancing arena AI or dealing damage.
const B = preload("res://combat/balance.gd")
const LABELS = ["Death","Diam","Jalan","Slash","Reverse","Overhead","Block","Roll","Sprint","Hurt"]
const NAMES = ["S","SE","E","NE","N","NW","W","SW"]
@onready var h = $Arena.hero
@onready var dummy = $Arena.foes[0]
var mode := 3
var direction := 2
var slow := true
var playing := true
var guides := true
var hitbox := true
var clock := 0.0

func _ready():
	$Arena.process_mode = Node.PROCESS_MODE_DISABLED
	$Arena/UI.hide()
	h.position = Vector2(470,550)
	var cam: Camera2D = $Arena.fx.camera
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	cam.position_smoothing_enabled = false
	cam.zoom = Vector2(4,4)
	cam.offset = Vector2(0,-29)
	cam.make_current()
	$Guides.position = h.position
	$Guides.draw.connect(draw_guides)
	sample()

func select(number: int, index: int):
	mode = number
	direction = posmod(index,8)
	clock = 0
	h.pose.trail.clear_points()
	sample()

func _unhandled_key_input(e: InputEvent):
	if not e.pressed or e.echo: return
	match e.keycode:
		KEY_LEFT: select(mode,direction+1)
		KEY_RIGHT: select(mode,direction-1)
		KEY_SPACE: playing = not playing
		KEY_PERIOD, KEY_COMMA:
			playing = false
			clock += (1.0 if e.keycode==KEY_PERIOD else -1.0)/60
			h.pose.trail.clear_points()
		KEY_E: h.pose.equipped = not h.pose.equipped
		KEY_S: slow = not slow
		KEY_T: h.pose.show_trail = not h.pose.show_trail
		KEY_H: hitbox = not hitbox
		KEY_F: guides = not guides
		KEY_D: dummy.visible = not dummy.visible
		KEY_I: $Info.visible = not $Info.visible
		KEY_Z:
			var cam: Camera2D = $Arena.fx.camera
			var close_up := cam.zoom.x==4
			cam.zoom = Vector2.ONE*(2 if close_up else 4)
			cam.offset.y = -10 if close_up else -29
		_:
			if e.keycode>=KEY_0 and e.keycode<=KEY_9: select(e.keycode-KEY_0,direction)
	sample()

func _process(dt):
	if playing:
		clock += dt*(0.25 if slow else 1.0)
		sample()

func sample():
	h.face = Vector2.DOWN.rotated(-direction*PI/4)
	dummy.position = h.position+h.face*45
	h.combo = clampi(mode-3,0,2)
	var timing: Vector3 = B.SWINGS[h.combo]
	h.state = [h.State.DEATH,h.State.MOVE,h.State.MOVE,h.State.ATTACK,h.State.ATTACK,h.State.ATTACK,h.State.BLOCK,h.State.DODGE,h.State.MOVE,h.State.HURT][mode]
	var duration: float = [0.95,1.25,0.4,timing.x+timing.y+timing.z,timing.x+timing.y+timing.z,timing.x+timing.y+timing.z,1.2,B.ROLL_TIME,0.24,0.29][mode]
	clock = fposmod(clock,duration)
	h.elapsed = clock
	h.raise = minf(1,clock*10) if mode==6 else 0
	h.impact_left = 0
	h.velocity = h.face*(205 if mode==8 else 121) if mode in [2,8] else Vector2.ZERO
	h.stride = (4 if mode in [2,8] else 2)*clock/duration
	h.active = h.state==h.State.ATTACK and clock>=timing.x and clock<timing.x+timing.y
	h.pose.animate()
	$Guides.queue_redraw()
	$Info/Header.text = "ROWAN    /    %s    ·    %s    /    Pose %02d    %03d ms    /    %s    %s" % [LABELS[mode],NAMES[direction],h.pose.phase+1,clock*1000,"¼×" if slow else "1×","AKTIF" if h.active else ""]

func draw_guides():
	var g: Node2D = $Guides
	var a: float = h.face.angle()
	if guides:
		g.draw_line(Vector2.ZERO,h.face*20,Color.CYAN,0.55)
		g.draw_circle(h.face*20,1,Color.CYAN)
		if mode==6: sector(g,a,deg_to_rad(h.protection_degrees/2),31,Color.AQUAMARINE)
	if hitbox:
		g.draw_arc(dummy.position-h.position,10,0,TAU,32,Color.CORAL,0.45)
		if h.active: sector(g,a,acos(0.32),B.REACH,Color.ORANGE_RED)

func sector(g: Node2D,a: float,half: float,r: float,c: Color):
	g.draw_arc(Vector2.ZERO,r,a-half,a+half,40,c,0.55)
	for edge in [a-half,a+half]:
		g.draw_line(Vector2.ZERO,Vector2.from_angle(edge)*r,c,0.45)
