extends Control
const ART = "res://combat/art/"
const GOLD = Color("c79c56")
const IVORY = Color("fff0c3")
const INK = Color("171615ec")
var hero
var zone := ""
var near_gate := false
var paused := false
var debug_enabled := false

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(_dt):
	queue_redraw()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_ESCAPE:
			paused = not paused
			get_tree().paused = paused
			hero.guard = false
			hero.queued = ""
			get_viewport().set_input_as_handled()
		if event.keycode==KEY_F3: debug_enabled = not debug_enabled
		if event.keycode==KEY_C:
			hero.fx.shaking = not hero.fx.shaking

func label(text: String,x: int,y: int,px := 11,col := IVORY):
	draw_string_outline(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,3,Color.BLACK)
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func panel(rect: Rect2):
	draw_rect(rect,INK)
	draw_rect(rect,GOLD,false,1.0)

func gauge(y: int, value: float, maximum: float, color: Color):
	panel(Rect2(44,y,132,12))
	draw_rect(Rect2(46,y+2,128*value/maximum,8),color)
	draw_rect(Rect2(46,y+2,128*value/maximum,2),color.lightened(0.26))
	label(str(ceili(value)),104,y+10,10)

func _draw():
	if not hero: return
	gauge(14,hero.stats.hp,hero.stats.maximum,Color("ac3332"))
	gauge(29,hero.stats.stamina,hero.stats.max_sp,Color("589450"))
	draw_texture(preload("res://combat/art/portrait.png"),Vector2(11,10))
	draw_texture(preload("res://combat/art/rim.png"),Vector2(7,6))
	label("Lv. 1",22,57,10)
	if hero.get("pack"): label("I   Tas",int(size.x)-134,41,10)
	label(zone,int(size.x)-155,24,12)
	label("Esc   Jeda",int(size.x)-77,41,10)
	var y := int(size.y)-36
	panel(Rect2(10,y-5,57,32))
	draw_texture(preload("res://combat/art/potion.png"),Vector2(16,y+1))
	label("Q  ×"+str(hero.potions),34,y+15)
	var actions := ["LMB  Tebas","RMB  Blok","Spasi  Elak"]
	for i in 3:
		var x := int(size.x)-269+86*i
		var active: bool = hero.state==[hero.State.ATTACK,hero.State.BLOCK,hero.State.DODGE][i]
		panel(Rect2(x,y,82,23))
		if active: draw_rect(Rect2(x+1,y+1,80,21),Color("774720"))
		label(actions[i],x+9,y+16)
	if near_gate: label("[E]  Kembali ke Rowan",90,y+17)
	if hero.stats.hp==0 and not hero.retry_wait: label("Gugur · Kembali ke gerbang…",211,161,15)
	if paused:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,0.55))
		panel(Rect2(180,113,280,151))
		label("Latihan dijeda",252,145,18)
		label("Esc   Lanjutkan",204,174,13)
		label("C       Getaran kamera   "+("aktif" if hero.fx.shaking else "mati"),204,199,13)
		label("Shift   Sprint     ·     Q   Ramuan",204,230,12)
	if debug_enabled:
		label("%s  frame %d  SP %.1f  i-frame %s  cancel %s" % [hero.State.keys()[hero.state],hero.pose.phase,hero.stats.stamina,hero.invulnerable(),hero.can_cancel()],120,78,12)
		var p: Vector2 = hero.get_global_transform_with_canvas().origin
		draw_circle(p,10,Color.CYAN if hero.invulnerable() else GOLD,false,1)
		if hero.active:
			var angle: float = hero.face.angle()
			var arc := acos(0.32)
			var radius: float = hero.weapon.shape.radius
			draw_arc(p,radius,angle-arc,angle+arc,32,Color.RED,1)
			for sign_dir in [-1,1]:
				draw_line(p,p+Vector2.RIGHT.rotated(angle+sign_dir*arc)*radius,Color.RED)
