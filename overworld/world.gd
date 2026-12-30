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
		if x!=0 or west_limit()==0: VillageArt.block(self,Vector2(x,6400),Vector2(48,12800))
		VillageArt.block(self,Vector2(6400,x),Vector2(12800,48))
	for key in ["bridge","cliff","tower","cart","rune","lodge","tent","fire","flag","column","gate"]:
		var folder := "overworld" if key in ["bridge","cliff","tower","cart","rune"] else "forest"
		textures[key] = load("res://"+folder+"/art/"+key+".png")
	preload("res://overworld/paths.gd").paint($Path,atlas.roads,$Depth/Rowan/Terrain.paths)
	stream.world = self
	spawner = preload("res://overworld/population.gd").new()
	spawner.register(self)
	setup_inventory()
	add_child(dialogue)
	dialogue.setup(self)
	restore_session()

func _physics_process(dt):
	if interior:
		left -= dt
		return
	stream.tick(hero.position)
	super(dt)

func _process(dt):
	var p: Vector2 = hero.position
	if interior:
		hud.zone = interior.layout.room(interior.tile(p))
		var hint = interior.prompt()
		message.text = notice if left>0 else hint
		title.modulate.a = 0
		return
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
	if near_crypt(): message.text = "[E] Crypt of the Fallen King"
	target_chest = null
	for sector in stream.live.values():
		for pos in sector.chests:
			if p.distance_to(pos)<49 and not opened_at.has(pos):
				target_chest = sector.chests[pos]
				message.text = "[E] Buka peti"

func _unhandled_key_input(event: InputEvent):
	if not event.pressed or event.echo: return
	if hero.stats.hp<=0: return
	if interior:
		if event.keycode==KEY_E: interior.use()
		elif event.keycode==KEY_M: interior.map.visible = not interior.map.visible
		return
	if event.keycode==KEY_E and near_crypt():
		enter_crypt()
		return
	if event.keycode==KEY_M:
		chart.visible = not chart.visible
		$Focus.visible = not chart.visible
	elif event.keycode==KEY_E and is_instance_valid(target_chest) and not opened_at.has(target_chest.position) and hero.stats.hp>0:
		opened_at[target_chest.position] = true
		target_chest.texture = VillageArt.texture("opened")
		collect({"Gold":30})

var pack = preload("res://inventory/bag.gd").new()
var bonds = preload("res://dialogue/bonds.gd").new()
var dialogue = preload("res://dialogue/manager.gd").new()
var menu = preload("res://inventory/menu.gd").new()

func setup_inventory():
	hero.pack = pack
	pack.changed.connect(sync_pack)
	pack.gear = {"Main hand":"iron_sword","Off hand":"wooden_shield","Chest":"adventurer_outfit"}
	pack.grant({"health_potion":3,"small_health_potion":2,"stamina_potion":2,"apple":4,"bread":2,"leather_armor":1,"ranger_boots":1,"gauntlets":1})
	var layer = CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	layer.add_child(menu)
	menu.setup(self)
	for npc in get_tree().get_nodes_in_group("usable"):
		if npc.caption in ["Bicara · Bara","Bicara · Sari"]:
			var shop = npc.caption.get_slice(" · ",1)
			npc.set_meta("shop",shop)
			npc.caption = "Berdagang · "+shop

func sync_pack():
	hero.refresh_gear()
	bag = {"Gold":pack.gold}
	for key in pack.LOOT:
		var n = pack.count(pack.LOOT[key])
		if n: bag[key] = n

func collect(table: Dictionary):
	var success = pack.grant(table)
	var parts := PackedStringArray()
	if success:
		for key in table:
			var label = "Gold" if key=="Gold" else pack.catalog[pack.LOOT.get(key,key)].title
			parts.append("+%d %s"%[table[key],label])
	notice = "    ".join(parts) if success else "Tas penuh · Loot tetap di tanah"
	left = 2.5
	return success

func pouch(pos,items,locked):
	var pickup = preload("res://forest/loot.gd").new()
	if interior and pos.x>=interior.BASE.x:
		interior.get_node("Depth").add_child(pickup)
	else: $Depth.add_child(pickup)
	pickup.setup(self,pos,items)
	pickup.locked = locked

var saves = preload("res://inventory/save.gd").new()

func save_game():
	return "Permainan disimpan." if saves.write(self) else "Gagal menyimpan permainan."

func resume_game(fresh,backup := false):
	var tree = get_tree()
	if not fresh:
		var d = saves.read(saves.path+".bak",self) if backup else saves.latest(self)
		if d.is_empty(): return "Simpanan tidak ada, rusak, atau tidak kompatibel."
		tree.root.set_meta("resume_rowan",[d,backup or saves.recovered])
	menu.close()
	if tree.reload_current_scene()!=OK:
		tree.root.remove_meta("resume_rowan")
		return "Gagal memuat Rowan."
	return ""

func restore_session():
	var root = get_tree().root
	if not root.has_meta("resume_rowan"): return
	var pending = root.get_meta("resume_rowan")
	root.remove_meta("resume_rowan")
	saves.apply(self,pending[0])
	notice = "Cadangan dipulihkan." if pending[1] else "Simpanan dimuat."
	left = 3

const Crypt = preload("res://dungeon/crypt.gd")
var interior
var crypt_flags := {}
var return_point: Vector2
var crypt_loot := []

func near_crypt():
	var gate = Atlas.center([372,34])+Vector2(0,-145)
	return hero.position.y>=gate.y and hero.position.distance_to(gate)<78

func enter_crypt(saved = null):
	if interior: return
	return_point = hero.position
	interior = preload("res://dungeon/Interior.tscn").instantiate()
	add_child(interior)
	interior.start(self,Crypt.new(),crypt_flags)
	hero.reparent(interior.get_node("Depth"))
	$Depth.process_mode = PROCESS_MODE_DISABLED
	$Depth.hide()
	$Focus.hide()
	$Focus.process_mode = PROCESS_MODE_DISABLED
	chart.hide()
	light.color = Color("dce2f5")
	hero.position = saved if saved!=null else interior.pos(52,98)
	hero.spawn = interior.pos(52,39) if crypt_flags.has("sanctuary") else interior.pos(52,98)
	fx.camera.limit_left = 16384
	fx.camera.limit_right = 19904
	fx.camera.limit_bottom = 3456
	fx.camera.reset_smoothing()
	for row in crypt_loot: pouch(row[0],row[1],row[2])
	crypt_loot.clear()
	notice = "Crypt of the Fallen King   ·   M  Peta"
	left = 2

func leave_crypt():
	crypt_loot = ground_inside()
	hero.reparent($Depth)
	$Depth.process_mode = PROCESS_MODE_INHERIT
	$Depth.show()
	$Focus.process_mode = PROCESS_MODE_INHERIT
	$Focus.show()
	interior.queue_free()
	interior = null
	hero.position = return_point
	hero.spawn = town_spawn()
	fx.camera.limit_left = west_limit()
	fx.camera.limit_right = MAP_SIZE
	fx.camera.limit_bottom = MAP_SIZE
	fx.camera.reset_smoothing()
	region_id = -1
	left = 0

func ground_inside():
	if not interior: return crypt_loot.duplicate(true)
	var drops = []
	for node in get_tree().get_nodes_in_group("pouches"):
		if interior.is_ancestor_of(node): drops.append([node.position,node.items.duplicate(),node.locked])
	return drops


func town_spawn() -> Vector2:
	return Vector2(1456,1518)

func west_limit() -> int:
	return 0
