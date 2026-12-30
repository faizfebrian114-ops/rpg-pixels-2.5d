extends "res://village/buildings/hall.gd"

# Coordinates are measured from the door. Physical footprints only cover
# the bases of the furnishings so the player can pass behind high objects.
const ATLAS = preload("res://village/art/workshops.png")
const FITTINGS = [
	Rect2(75,1,257,335),Rect2(464,0,223,337),Rect2(850,2,207,332),Rect2(1205,0,267,336),
	Rect2(99,340,201,336),Rect2(390,354,372,283),Rect2(794,344,334,333),Rect2(1208,342,273,337),
	Rect2(22,681,351,340),Rect2(393,696,373,325),Rect2(833,682,259,337),Rect2(1196,681,290,340)]
const FURNITURE = preload("res://dialogue/furnishings.png")
const AMBER = Color("ffad52")
const VIOLET = Color("b67bff")
var flowers := []
var lamps := []
var elapsed := 0.0
var mask := ShaderMaterial.new()
var camera_owned := false
var old_zoom := Vector2.ONE
var old_position := Vector2.ZERO
var front: Sprite2D

func build(kind:String,title:String):
	interior.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if kind=="church":
		super.build(kind,title)
		sanctuary()
	else:
		y_sort_enabled = true
		interior.y_sort_enabled = true
		add_child(interior)
		var style = "stone" if kind=="guard" else "timber"
		studio(style)
		if kind=="guard": barracks()
		else: apothecary()
		front = VillageArt.draw_at(self,"buildings/"+style+"_front",Vector2.ZERO)
		front.scale = Vector2(1.25,1.16)
		roof = VillageArt.draw_at(self,"buildings/"+style+"_roof",Vector2(0,1))
		roof.scale = Vector2(1.25,1.48)
		roof.offset.y -= 19
		shadow = VillageArt.cast(roof)
		shadow.scale *= roof.scale
		door = DOOR.instantiate()
		add_child(door)
		door.install(title)
		var gap = 36
		door.blocker.get_child(0).shape.size.x = gap
		door.sprite.scale.x = float(gap)/door.sprite.texture.get_width()
	door.sprite.z_index = 1
	var veil = Polygon2D.new()
	veil.polygon = PackedVector2Array([Vector2(-1100,-1200),Vector2(1100,-1200),Vector2(1100,660),Vector2(-1100,660)])
	veil.z_index = 9
	mask.shader = preload("res://village/buildings/interior.gdshader")
	mask.set_shader_parameter("chapel",chapel)
	mask.set_shader_parameter("ambient",Color("391457") if kind=="alchemy" else Color("241927"))
	veil.material = mask
	interior.add_child(veil)
	interior.hide()

func prop(tex:Texture2D,x,y,w,h,depth):
	var s = piece(tex,x,y,w,h)
	if depth:
		solid(x,y,w-5,depth)
		var shade = piece(tex,x+3,y+3,w,h,-1)
		shade.transform = Transform2D(Vector2(s.scale.x,0),Vector2(-s.scale.y*0.32,s.scale.y*0.38),shade.position)
		shade.modulate = Color("120e24a1")
	return s

func fixture(i,x,y,w,h,depth:=0):
	return prop(cut(ATLAS,FITTINGS[i]),x,y,w,h,depth)

func old(i,x,y,w,h,depth):
	prop(cut(FURNITURE,Rect2(i%3*418,i/3*418,418,418)),x,y,w,h,depth)

func glow(x,y,color,strength,radius):
	VillageArt.light(interior,Vector2(x,y),strength)
	var lamp = interior.get_child(-1)
	lamp.color = color
	lamp.texture_scale = radius/32.0
	lamps.append([lamp,strength])

func candles(x,y):
	fixture(1,x,y,19,31)
	glow(x,y-22,AMBER,0.66,57)

func sanctuary():
	# The existing nave, pulpit, vestibule and western side room retain their passages.
	fixture(0,0,-521,39,53)
	for side in [-1,1]:
		fixture(3,side*69,-522,40,55)
		glow(side*68,-508,Color("75bffc"),0.35,48)
		candles(side*52,-466)
		for row in 6:
			var base = -123-row*39
			var shade = piece(cut(FURNITURE,Rect2(418,0,418,418)),side*57+4,base+7,80,24,-1)
			shade.modulate = Color("0f0d22c0")
		for y in [-119,-240,-362]:
			candles(side*103,y)
	# A bed and medicine stand to the east of the dais.
	fixture(2,83,-409,34,60,49)
	old(8,88,-471,30,32,13)
	glow(81,-441,Color("ffcf91"),0.35,48)
	candles(-206,-338)
	candles(-148,-441)
	for x in [-92,92]:
		for y in [-326,-175]:
			piece(preload("res://dungeon/art/banner.png"),x,y,19,37)
	for x in [-70,70]:
		var glass = piece(cut(ATLAS,FITTINGS[3]),x+8,-440,39,76,-1)
		glass.skew = -0.32
		glass.modulate = Color("becffa50")
		glass.flip_v = true
	piece(preload("res://dungeon/art/rug.png"),0,-381,101,79,-1).modulate = Color("ffcfb9")
	for y in [-145,-256,-345]:
		glow(0,y,AMBER,0.19,80)

func studio(style):
	room(-138,-193,276,193)
	var rear = piece(VillageArt.texture("buildings/"+style+"_walls"),0,-8,280,231,-1)
	rear.modulate = Color("baad9d")
	# The tall back wall is drawn above its footing. Leave the east road
	# clear behind the roof, including the radius of the player collider.
	rooms[0] = Rect2(-126,-174,252,174)
	solid(0,-163,260,11)
	for side in [-1,1]:
		solid(side*125,0,10,174)
		solid(side*74,0,112,19)
	piece(VillageArt.texture("buildings/"+style+"_front"),0,0,280,27)
	piece(preload("res://dungeon/art/runner.png"),0,-19,40,125,-1).modulate = Color("aa8070") if style=="stone" else Color("8365d8")
	candles(-114,-153)
	candles(114,-153)

func barracks():
	fixture(5,0,-174,65,51)
	fixture(6,-78,-158,51,53,8)
	fixture(4,89,-135,35,60,16).modulate = Color("d9d9e9")
	prop(VillageArt.texture("weapons"),47,-144,48,42,13)
	old(4,-72,-101,75,65,32)
	old(5,-35,-144,30,50,8)
	piece(preload("res://dungeon/art/rug.png"),78,-24,83,60,-1).modulate = Color("db9f79")
	fixture(7,85,-42,39,50,14)
	prop(VillageArt.texture("legacy/props/crate"),-98,-32,30,27,16)
	prop(VillageArt.texture("legacy/props/barrel"),-74,-35,21,29,16)
	glow(-72,-128,AMBER,0.45,67)
	glow(68,-62,AMBER,0.32,68)
	glow(53,-172,Color("87baff"),0.28,63)

func apothecary():
	fixture(8,-77,-153,63,64,10)
	fixture(8,78,-153,63,64,10)
	fixture(3,0,-176,39,52)
	old(6,-71,-91,78,70,31)
	fixture(9,59,-110,43,40,17)
	fixture(11,99,-83,33,40,15)
	fixture(10,77,-35,32,41,14)
	old(8,-98,-34,34,43,14)
	old(7,-50,-29,42,49,11)
	piece(preload("res://dungeon/art/rug.png"),-73,-71,95,67,-1).modulate = Color("8154db")
	for point in [Vector2(76,-59),Vector2(-96,-57),Vector2(60,-139)]:
		glow(point.x,point.y,VIOLET,0.77,64)
		var sparks = CPUParticles2D.new()
		sparks.position = point
		sparks.amount = 9
		sparks.lifetime = 2.5
		sparks.preprocess = 1.5
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		sparks.emission_rect_extents = Vector2(14,5)
		sparks.direction = Vector2.UP
		sparks.gravity = Vector2.ZERO
		sparks.initial_velocity_min = 7
		sparks.initial_velocity_max = 16
		sparks.color_ramp = Gradient.new()
		sparks.color_ramp.colors = PackedColorArray([Color.TRANSPARENT,Color("ffeda7"),Color("d395ff"),Color.TRANSPARENT])
		sparks.scale_amount_max = 2.0
		interior.add_child(sparks)
	glow(-68,-120,AMBER,0.53,67)
	glow(0,-161,VIOLET,0.47,76)

func _process(delta):
	super(delta)
	var amount = 1.0-roof.modulate.a
	for flower in flowers: flower.visible = not inside
	if front:
		front.modulate.a = roof.modulate.a
		var p = to_local(player.global_position)
		var passing = p.y < -174 and p.y > -282 and abs(p.x)<155
		roof.self_modulate.a = move_toward(roof.self_modulate.a,0.32 if passing else 1.0,delta*5)
		door.sprite.modulate.a = 1.0
	if interior.visible:
		mask.set_shader_parameter("fade",amount)
		elapsed += delta
		for i in lamps.size():
			lamps[i][0].energy = lamps[i][1]*(1+0.085*sin(elapsed*6+i)+0.04*sin(elapsed*13+2*i))
	if inside and not camera_owned:
		old_zoom = player.get_node("Camera2D").zoom
		old_position = player.get_node("Camera2D").position
		camera_owned = true
	if camera_owned:
		var camera = player.get_node("Camera2D")
		var target = Vector2.ONE*(1.28 if chapel else 1.26) if inside else old_zoom
		camera.zoom = camera.zoom.move_toward(target,delta*1.65)
		var look = Vector2(0,-59 if chapel else -38) if inside else old_position
		camera.position = camera.position.move_toward(look,delta*176)
		if not inside and camera.zoom==old_zoom and camera.position==old_position: camera_owned = false
