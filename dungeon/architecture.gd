extends RefCounted
const ROOT = "res://review71/art/"
var z
var veils = []
var haze
var flames = []

func decor(key,p,layer=0,width=0):
	var s = Sprite2D.new()
	s.texture = load(ROOT+key+".png")
	s.offset.y = -s.texture.get_height()/2.
	s.position = p
	s.z_index = layer
	z.get_node("Depth").add_child(s)
	if width:
		z.block(p-Vector2(0,8),Vector2(width,16))
		VillageArt.cast(s)
		veils.append(s)
	return s

func build(zone):
	z = zone
	var bed = Sprite2D.new()
	bed.texture = preload("res://review71/art/shards.png")
	bed.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	bed.region_enabled = true
	bed.region_rect = Rect2(0,0,4000,3800)
	bed.position = z.BASE+Vector2(1800,1700)
	bed.modulate = Color("34364a")
	bed.z_index = -7
	z.add_child(bed)
	for room in z.layout.ROOMS:
		var r = z.layout.ROOMS[room]
		var c = r.get_center()
		var top = z.pos(c.x,r.position.y)
		var mid = z.pos(c.x,c.y)
		for sign_x in [-1,1]:
			var side = Vector2(sign_x,0)
			var wing = top+side*156
			decor("glass",wing,-2)
			decor("pier",top+side*222+Vector2(0,23),0,41)
			if room in ["Chapel of Keys","Sanctuary","Throne Room","Forgotten Hall"]:
				decor("seraph" if sign_x>0 or room!="Forgotten Hall" else "monarch",top+side*117+Vector2(0,64),0,44)
				VillageArt.light(z,wing-Vector2(0,42),.94)
				var lamp = z.get_child(-1)
				lamp.color = Color("81beff")
				lamp.texture_scale = 4
				z.lamps.append(lamp)
			if room in ["Throne Room","Forgotten Hall"]:
				for y in [5,11]:
					decor("pier",top+Vector2(sign_x*(182 if room=="Forgotten Hall" else 270),32*y),0,42)
			if room in ["Entrance","Guardian Chamber"]:
				decor("monarch",top+side*128+Vector2(0,80),0,43).flip_h = sign_x>0
		match room:
			"Forgotten Hall":
				decor("dial",z.pos(52,74),-4)
				decor("breach",z.pos(42,71),0,64)
			"Royal Crypt":
				decor("arcade",z.pos(25,67),0,82)
			"Throne Room":
				decor("dial",mid+Vector2(0,80),-5)
				decor("dais",z.pos(52,7)+Vector2(0,87),-3)
				decor("throne",z.pos(52,7)+Vector2(0,12),-2)
				z.block(z.pos(52,7)-Vector2(0,14),Vector2(92,33))
				for side in [-1,1]: z.prop("fire",52+side*3,9,22)
			"Sanctuary","Chapel of Keys":
				decor("dial",mid+Vector2(0,79),-5)
			"Entrance":
				decor("steps",z.pos(52,94),-3)
				decor("portcullis",z.pos(52,103),-2)
			"Watch Gallery": decor("breach",z.pos(91,46),0,63)
			"Vault of Ash": decor("arcade",z.pos(8,91),0,63)
	for node in z.get_node("Depth").get_children():
		if node is Sprite2D and node.texture.resource_path.get_file() in ["torch.png","fire.png"]:
			node.material = ShaderMaterial.new()
			node.material.shader = preload("res://review71/flame.gdshader")
			node.material.set_shader_parameter("seed",node.position.x)
			flames.append(node)
	for lamp in z.lamps:
		if z.layout.room(z.tile(lamp.position)) in ["Royal Crypt","Sanctuary"]:
			lamp.color = Color("6bcaff")
	haze = ColorRect.new()
	haze.size = Vector2(1024,640)
	haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	haze.material = ShaderMaterial.new()
	haze.material.shader = preload("res://review71/air.gdshader")
	haze.material.set_shader_parameter("cloud",preload("res://review71/art/noise.png"))
	haze.z_index = 3
	z.add_child(haze)

func tick(dt):
	var p = z.hero.position
	haze.position = p.round()-haze.size/2
	haze.material.set_shader_parameter("clock",z.clock)
	haze.material.set_shader_parameter("site",2 if z.tile(p).y<31 else 1)
	for s in flames:
		if s.position.distance_squared_to(p)<190000: s.material.set_shader_parameter("clock",z.clock)
	for s in veils:
		var d = p-s.position
		var behind = d.y<0 and -d.y<s.texture.get_height() and abs(d.x)<s.texture.get_width()*.45
		s.modulate.a = move_toward(s.modulate.a,.3 if behind else 1.,dt*6)
