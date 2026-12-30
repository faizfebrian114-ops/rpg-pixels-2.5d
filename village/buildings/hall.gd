extends "res://village/buildings/house.gd"

# All dimensions in pixels from the southern entrance. Floor and fittings
# share this coordinate system with the collision bodies and saved doors.
const ITEMS = preload("res://village/art/hall_items.png")
const CUTS = [
	Rect2(98,4,226,368), Rect2(478,5,296,363), Rect2(944,0,217,372),
	Rect2(54,390,308,390), Rect2(460,375,333,420), Rect2(870,402,360,355),
	Rect2(87,792,213,450), Rect2(444,798,365,446), Rect2(860,796,380,444)]
const WALL = preload("res://dungeon/art/wall.png")
const STONE = preload("res://dungeon/art/stone.png")
const WOOD = preload("res://village/art/planks.png")
const RUNNER = preload("res://dungeon/art/runner.png")
var chapel: bool
var rooms: Array[Rect2] = []
var interior := Node2D.new()
var board: VillageInteractive

func piece(tex: Texture2D, x, y, w, h, layer := 0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = Vector2(x,y)
	s.offset.y = -tex.get_height()*0.5
	s.scale = Vector2(w,h)/tex.get_size()
	s.z_index = layer
	interior.add_child(s)
	return s

func cut(source,region):
	var t := AtlasTexture.new()
	t.atlas = source
	t.region = region
	t.filter_clip = true
	return t

func solid(x,y,w,h):
	VillageArt.block(self,Vector2(x,y-h*0.5),Vector2(w,h))

func item(i,x,y,w,h,depth := 0):
	piece(cut(ITEMS,CUTS[i]),x,y,w,h)
	if depth: solid(x,y,w-4,depth)

func pew(x,y):
	piece(cut(preload("res://dialogue/furnishings.png"),Rect2(418,0,418,418)),x,y+10,78,49)
	solid(x,y,62,12)

func tile(tex,box:Rect2,layer:int):
	var s := piece(tex,box.get_center().x,box.end.y,tex.get_width(),tex.get_height(),layer)
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.region_rect = Rect2(Vector2.ZERO,box.size)
	s.offset.y = -box.size.y*0.5
	return s

func room(x,y,w,h):
	var box := Rect2(x,y,w,h)
	rooms.append(box)
	tile(STONE if chapel else WOOD,box,-2).modulate = Color("ded3c1") if chapel else Color("bea999")

func wall(x,y,w,h,high := false):
	solid(x+w*0.5,y+h,w,h)
	var height = 55 if high else h+7
	tile(WALL if high else STONE,Rect2(x,y+h-height,w,height),-1).modulate = Color("fff0cf")
	if h>w:
		var coping = tile(WALL,Rect2(0,0,h,10),-1)
		coping.rotation = PI/2
		coping.position = Vector2(x,y+h*0.5)
	else:
		tile(WALL,Rect2(x,y+h-height,w,10),-1)

func church():
	room(-116,-528,232,448)
	room(-226,-470,110,156)
	room(-62,-80,124,80)
	wall(-122,-540,244,16,true)
	wall(110,-528,12,448)
	wall(-122,-528,12,109)
	wall(-122,-371,12,291)
	wall(-232,-480,122,14,true)
	wall(-232,-468,12,154)
	wall(-232,-326,122,12)
	for side in [-1,1]:
		wall(-122 if side<0 else 24,-92,98,12)
		wall(55*side-6,-80,12,80)
		for threshold in [-81,-1]:
			var leaf = piece(VillageArt.texture("legacy/buildings/door"),side*29,threshold,11,42)
			leaf.flip_h = side>0
		wall(-61 if side<0 else 24,-12,37,12)
		item(2,side*70,-525,29,53)
		VillageArt.light(interior,Vector2(side*69,-497),0.48)
		for row in 6:
			pew(side*57,-123-39*row)
		for y in [-119,-240,-362]:
			piece(preload("res://dungeon/art/torch.png"),side*106,y,14,32)
			VillageArt.light(interior,Vector2(side*102,y-22),0.4)
	for y in [-88,-229]:
		piece(RUNNER,0,y,40,143,-1)
	for y in [-378,-372]:
		tile(WALL,Rect2(-109,y,218,7),-1)
	item(0,0,-525,31,49)
	piece(cut(preload("res://dialogue/furnishings.png"),Rect2(0,0,418,418)),0,-453,89,83)
	solid(0,-462,76,24)
	item(1,-65,-375,29,36,18)
	item(7,-185,-439,58,56,21)
	piece(cut(preload("res://dialogue/furnishings.png"),Rect2(418,418,418,418)),-177,-329,65,53)
	solid(-177,-332,55,26)
	VillageArt.light(interior,Vector2(0,-470))

func guild():
	room(-246,-312,492,312)
	wall(-250,-320,500,16,true)
	for side in [-1,1]:
		wall(244*side-6,-311,12,311)
		wall(-250 if side<0 else 24,-12,226,12)
		wall(side*80-5,-310,10,108)
		wall(side*80-5,-108,10,36)
		wall(side*80-5,-30,10,30)
		VillageArt.draw_at(interior,"banner",Vector2(side*54,-267))
		VillageArt.light(interior,Vector2(side*56,-270),0.4)
	wall(-240,-214,31,12)
	wall(-164,-214,84,12)
	item(7,-198,-281,66,66,19)
	VillageArt.draw_at(interior,"council",Vector2(-125,-246))
	solid(-125,-246,64,32)
	item(3,-167,-92,84,107)
	solid(-140,-92,28,99)
	solid(-180,-92,56,34)
	item(7,-214,-170,42,45,15)
	pew(0,-277)
	piece(preload("res://dungeon/art/rug.png"),0,-85,139,125,-1)
	board = VillageInteractive.new()
	interior.add_child(board)
	board.position = Vector2(0,-136)
	board.setup("board","Baca papan Guild Raid","Patroli Rowan · Jalur timur menuju hutan. Laporkan jejak serigala di loket barat.",Vector2(68,14))
	board.sprite.texture = cut(ITEMS,CUTS[8])
	board.sprite.offset.y = -222
	board.sprite.scale = Vector2(76,68)/board.sprite.texture.get_size()
	board.shade.hide()
	for p in [Vector2(123,-208),Vector2(200,-208),Vector2(123,-25)]:
		item(4,p.x,p.y,60,82,72)
		VillageArt.light(interior,p-Vector2(0,60),0.34)
	item(5,214,-133,50,48,29)
	VillageArt.light(interior,Vector2(206,-150),0.95)
	item(6,205,-20,47,90,82)

func build(kind:String,title:String):
	chapel = kind=="church"
	y_sort_enabled = true
	interior.y_sort_enabled = true
	add_child(interior)
	if chapel: church()
	else: guild()
	door = DOOR.instantiate()
	add_child(door)
	door.install(title)
	door.blocker.get_child(0).shape.size.x = 48
	door.sprite.scale.x = 48.0/door.sprite.texture.get_width()
	roof = Sprite2D.new()
	roof.texture = cut(preload("res://village/art/halls.png"),Rect2(40,0,450,1024) if chapel else Rect2(510,120,1026,860))
	roof.offset = Vector2(-29,-430) if chapel else Vector2(12,-364)
	roof.scale = Vector2(0.8,0.66) if chapel else Vector2(0.53,0.51)
	roof.position.y = 1
	add_child(roof)
	shadow = VillageArt.cast(roof)
	shadow.scale = shadow.scale*roof.scale
	interior.hide()

func _process(delta):
	var p := to_local(player.global_position)
	inside = false
	for box in rooms:
		if box.has_point(p):
			inside = true
			break
	var reveal = inside or (door.opened and abs(p.x)<40 and p.y>=0 and p.y<48)
	roof.modulate.a = move_toward(roof.modulate.a,0.0 if reveal else 1.0,delta*7)
	shadow.modulate.a = roof.modulate.a*0.4
	interior.visible = roof.modulate.a<1
	door.sprite.modulate.a = 1.0-roof.modulate.a
