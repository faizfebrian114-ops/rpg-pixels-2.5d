extends Node2D
const ART = "res://review71/art/"
var depth = Node2D.new()
var hero
var king
var portal
var sky = CanvasModulate.new()
var lamps := []
var veils := []
var fires := []
var clock := 0.0
var site := 0
var dust = Node2D.new()
var air
var haze
var rng = RandomNumberGenerator.new()
var effects := true

func sprite(key,x,y,layer=0):
	var s = Sprite2D.new()
	var path = ART+key+".png"
	if key.begins_with("v2/") or key.begins_with("assets/"): path = "res://"+key+".png"
	elif not ResourceLoader.exists(path): path = "res://dungeon/art/"+key+".png"
	s.texture = load(path)
	s.position = Vector2(x,y)
	s.offset.y = -s.texture.get_height()/2.0
	s.z_index = layer
	depth.add_child(s)
	return s

func prop(key,x,y,width=0):
	var s = sprite(key,x,y)
	VillageArt.cast(s)
	if width:
		VillageArt.block(self,s.position-Vector2(0,9),Vector2(width,18))
		veils.append(s)
	return s

func surface(shader,layer):
	var rect = ColorRect.new()
	rect.size = Vector2(1024,640)
	rect.position = -rect.size*0.5
	rect.z_index = layer
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = ShaderMaterial.new()
	rect.material.shader = shader
	rect.material.set_shader_parameter("site",site)
	rect.material.set_shader_parameter("cloud",preload("res://review71/art/noise.png"))
	add_child(rect)
	return rect.material

func lamp(x,y,color,strength,scale_factor):
	VillageArt.light(self,Vector2(x,y),strength)
	var node = get_child(-1)
	node.color = Color(color)
	node.texture_scale = scale_factor
	lamps.append([node,strength])

func flame(x,y,key="fire"):
	var s = prop(key,x,y,17 if key=="fire" else 0)
	s.material = ShaderMaterial.new()
	s.material.shader = preload("res://review71/flame.gdshader")
	s.material.set_shader_parameter("seed",float(x))
	fires.append(s.material)
	lamp(x,y-(43 if key=="fire" else 28),"ff9846",1.12 if site!=0 else 0.65,3.4)

func outside():
	sky.color = Color("e2e0cd")
	for side in [-1,1]:
		for j in 4:
			var tree = prop("v2/flora/"+["oak","maple","willow","oak"][j],side*(137+j*73),-114+rng.randi_range(-23,34))
			tree.material = VillageArt.WIND
		sprite("abbey",side*201,-18,-3).flip_h = side>0
		prop("monarch",side*111,35,47).flip_h = side==1
		flame(side*62,17)
		prop("rubble",side*153,51,37)
		prop("arcade" if side==1 else "breach",side*239,91,110)
		prop("v2/flora/oak",side*331,176,24)
		prop("v2/flora/willow",side*242,271,25)
		for i in 48:
			var y = rng.randi_range(-12,220)
			var x = side*rng.randi_range(96+int(y*0.34),336)
			if y<60 and abs(x)<135: continue
			var key = ["v2/flora/fern","assets/environment/vegetation/bush","assets/environment/vegetation/flowers","assets/environment/vegetation/tall_grass"][i%4]
			sprite(key,x,y).material = VillageArt.WIND
	sprite("steps",0,67,-3)
	var mouth = Polygon2D.new()
	mouth.polygon = PackedVector2Array([Vector2(-21,-86),Vector2(21,-86),Vector2(21,-14),Vector2(-21,-14)])
	mouth.color = Color("0d0d12")
	mouth.z_index = -3
	depth.add_child(mouth)
	sprite("sanctum",0,-13,-2)
	sprite("v2/ground/shade",0,234,3).modulate.a = .46
	VillageArt.block(self,Vector2(0,-25),Vector2(543,30))
	for x in [-81,81]: VillageArt.block(self,Vector2(x,26),Vector2(18,74))

func arcade():
	for x in range(-3,4):
		sprite("vault",x*156,-84,-4).modulate = Color("abb6d7")
	for side in [-1,1]:
		for j in 3:
			var y = -8+j*112
			var side_wall = sprite("vault",side*(297+j*26),y,-3)
			side_wall.scale.x = .57
			side_wall.modulate = Color("6a7493")
			prop("pier",side*(260+j*28),y+6,51)
		for j in 2:
			var x = side*(78+156*j)
			prop("pier",x,-72,50)
			sprite("glass",side*156,-104,-2)
		VillageArt.block(self,Vector2(side*275,64),Vector2(27,325))
	VillageArt.block(self,Vector2(0,-96),Vector2(652,24))

func hall():
	sky.color = Color("aebdde")
	arcade()
	sprite("portcullis",0,-69,-2)
	sprite("dial",0,106,-4).modulate = Color("aba6ae")
	for side in [-1,1]:
		prop("pier",side*174,37,42)
		prop("pier",side*180,229,46)
		flame(side*132,26)
		lamp(side*153,-100,"75beff",1.05,4.0)
		flame(side*68,-44,"torch")
	prop("rubble",-201,57,48)
	prop("roots",-214,94,48)
	prop("monarch",-115,-32,44).modulate = Color("a0b0c6")
	prop("seraph",113,-25,49)
	sprite("bones",131,112,-2)
	prop("rubble",220,142,42)
	for spec in [["bone",-81,81],["archer",72,26]]:
		var m = Sprite2D.new()
		m.texture = load("res://forest/art/"+spec[0]+".png")
		m.modulate = Color(1.4,1.4,1.4)
		m.hframes = 6
		m.vframes = m.texture.get_height()/56
		m.position = Vector2(spec[1],spec[2])
		m.offset.y = -28
		m.flip_h = spec[1]>0
		depth.add_child(m)
		VillageArt.cast(m)

func royal():
	sky.color = Color("c7bfd0")
	arcade()
	sprite("runner",0,227,-3)
	sprite("dial",0,248,-4)
	sprite("dais",0,88,-2)
	sprite("throne",0,12,-2)
	for side in [-1,1]:
		prop("seraph",side*119,-25,56)
		flame(side*93,47)
		flame(side*243,92)
		prop("pier",side*166,166,43)
		lamp(side*152,-108,"739cee",.77,3.7)
	lamp(0,-100,"ffcd83",.83,3.8)
	prop("chest",-203,14,36)
	king = preload("res://review71/actor.gd").new()
	depth.add_child(king)
	king.modulate = Color(1.26,1.28,1.32)
	king.position = Vector2(0,0)
	portal = preload("res://review71/portal.gd").new()
	portal.position = Vector2(209,19)
	depth.add_child(portal)
	VillageArt.block(self,Vector2(209,7),Vector2(96,23))
	VillageArt.block(self,Vector2(0,-26),Vector2(96,48))

func build(n):
	site = n
	rng.seed = 71030
	add_child(sky)
	depth.y_sort_enabled = true
	add_child(depth)
	var floor_material = surface(preload("res://review71/stone.gdshader"),-8)
	for key in ["slate","marble","moss","rubble"]:
		var file = {"moss":"path","rubble":"shards"}.get(key,key)
		floor_material.set_shader_parameter(key,load(ART+file+".png"))
	floor_material.set_shader_parameter("meadow",preload("res://v2/ground/meadow.png"))
	if n==0: outside()
	elif n==1: hall()
	else: royal()
	for a in [[0,216,880,22],[-347,0,26,460],[347,0,26,460]]:
		VillageArt.block(self,Vector2(a[0],a[1]),Vector2(a[2],a[3]))
	hero = preload("res://village/player/Player.tscn").instantiate()
	hero.get_node("Camera2D").enabled = false
	hero.position = [Vector2(0,111),Vector2(30,91),Vector2(-37,122)][n]
	depth.add_child(hero)
	hero.direction = 4
	hero.modulate = Color(1.4,1.4,1.4)
	air = surface(preload("res://review71/air.gdshader"),4)
	haze = get_child(-1)
	add_child(dust)
	dust.z_index = 5
	dust.draw.connect(motes)

func motes():
	for i in 74:
		var x = fposmod(i*123.7+clock*5,760)-380+7*sin(clock+i)
		var y = fposmod(i*62.41-clock*(3+i%7),420)-210
		dust.draw_rect(Rect2(round(x),round(y),1+i%2,1),Color(1,.87,.56,.29+.24*sin(i+clock)))

func _process(dt):
	clock += dt
	air.set_shader_parameter("clock",clock)
	haze.visible = effects
	dust.visible = effects
	dust.queue_redraw()
	for mat in fires: mat.set_shader_parameter("clock",clock)
	for pair in lamps:
		pair[0].energy = pair[1]*(1+.08*sin(clock*7+pair[0].position.x))
	for obj in veils:
		var d = hero.global_position-obj.global_position
		var behind = d.y<0 and -d.y<obj.texture.get_height() and abs(d.x)<obj.texture.get_width()*.45
		obj.modulate.a = move_toward(obj.modulate.a,.32 if behind else 1.,dt*5)
