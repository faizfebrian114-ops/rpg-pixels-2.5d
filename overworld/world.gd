extends "res://forest/world.gd"
const Atlas = preload("res://overworld/atlas.gd")
const MAP_SIZE = 12800
var atlas = Atlas.new()
var stream = preload("res://overworld/stream.gd").new()
var opened_at := {}
var textures := {}
var title := Label.new()
var region_id := -1
var display_time := 0.0
var chart = preload("res://overworld/chart.gd").new()
var light := CanvasModulate.new()
var target_chest: Sprite2D

func safe(p: Vector2) -> bool:
	return p.x<3300 and p.y<3300

func mark(p: Vector2,size: Vector2):
	var box := Rect2(p-size*0.5,size).grow(12)
	for x in range(maxi(0,floori(box.position.x/16)),mini(800,ceili(box.end.x/16))):
		for y in range(maxi(0,floori(box.position.y/16)),mini(800,ceili(box.end.y/16))):
			if box.has_point(Vector2(x*16+8,y*16+8)): nav.set_point_solid(Vector2i(x,y))

func near_road(t: Vector2i) -> bool:
	for x in range(-1,2):
		for y in range(-1,2):
			if atlas.roads.has(t+Vector2i(x,y)): return true
	return false

func _ready():
	hero.fx = fx
	fx.camera = hero.get_node("Camera2D")
	fx.camera.limit_right = MAP_SIZE
	fx.camera.limit_bottom = MAP_SIZE
	fx.camera.make_current()
	hud.hero = hero
	add_child(light)
	add_child(debug)
	debug.z_index = 8
	for label in [message,title]:
		$UI.add_child(label)
		label.add_theme_constant_override("outline_size",4)
		label.size.x = 640
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.position.y = 307
	message.add_theme_font_size_override("font_size",12)
	title.position.y = 45
	title.add_theme_font_size_override("font_size",19)
	title.modulate = Color("ffe6b4")
	$UI.add_child(chart)
	chart.world = self
	chart.hide()
	nav.region = Rect2i(0,0,800,800)
	nav.cell_size = Vector2(16,16)
	nav.offset = Vector2(8,8)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for x in [0,MAP_SIZE]:
		VillageArt.block(self,Vector2(x,6400),Vector2(48,12800))
		VillageArt.block(self,Vector2(6400,x),Vector2(12800,48))
	for key in ["bridge","cliff","tower","cart","rune","lodge","tent","fire","flag","column","gate"]:
		var folder := "overworld" if key in ["bridge","cliff","tower","cart","rune"] else "forest"
		textures[key] = load("res://"+folder+"/art/"+key+".png")
	preload("res://overworld/paths.gd").paint($Path,atlas.roads,$Depth/Rowan/Terrain.paths)
	stream.world = self
	spawner = preload("res://overworld/population.gd").new()
	spawner.register(self)

func _physics_process(dt):
	stream.tick(hero.position)
	super(dt)

func _process(dt):
	var p: Vector2 = hero.position
	var zone := Atlas.region(p)
	if zone!=region_id:
		region_id = zone
		hud.zone = Atlas.NAMES[zone]
		title.text = hud.zone
		display_time = 2.6
	display_time = maxf(0,display_time-dt)
	title.modulate.a = minf(1,display_time)
	light.color = light.color.lerp(Color("adbdce") if zone==3 else Color.WHITE,minf(1,dt*2))
	debug.visible = hud.debug_enabled
	if debug.visible: debug.queue_redraw()
	if chart.visible: chart.queue_redraw()
	message.text = notice if left>0 else ""
	for sign_pos in atlas.signs:
		if p.distance_to(sign_pos)<89: message.text = atlas.signs[sign_pos]
	if p.distance_to(Atlas.center([372,34])+Vector2(0,-145))<87: message.text = "Gerbang bawah tanah tersegel"
	target_chest = null
	for sector in stream.live.values():
		for pos in sector.chests:
			if p.distance_to(pos)<49 and not opened_at.has(pos):
				target_chest = sector.chests[pos]
				message.text = "[E] Buka peti"

func _unhandled_key_input(event: InputEvent):
	if not event.pressed or event.echo: return
	if event.keycode==KEY_M:
		chart.visible = not chart.visible
		$Focus.visible = not chart.visible
	elif event.keycode==KEY_E and is_instance_valid(target_chest) and not opened_at.has(target_chest.position) and hero.stats.hp>0:
		opened_at[target_chest.position] = true
		target_chest.texture = VillageArt.texture("opened")
		collect({"Gold":30})
