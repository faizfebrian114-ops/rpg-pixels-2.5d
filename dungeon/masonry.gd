extends Node2D
# Continuous, world-aligned sampling across 16-tile quadrants.
var cells := []
const TILES = [preload("res://review71/art/slate.png"),preload("res://review71/art/marble.png"),preload("res://review71/art/path.png"),preload("res://review71/art/shards.png")]
const VAULT = preload("res://review71/art/vault.png")
const PIER = preload("res://review71/art/pier.png")
const COLD = Color("8297c3")

func _draw():
	# Group by texture before issuing commands. Debris and wall edges overlay the floor.
	var batches = [[],[],[],[]]
	var walls = []
	for cell in cells:
		var t: Vector2i = cell[0]
		var pos = Vector2(t*32)
		var world = Vector2i(position/32)+t
		var n = absi(hash(world))
		var room = cell[3]
		var royal = room in ["Throne Room","Guardian Chamber","Forgotten Hall","Chapel of Keys"]
		var cold = room in ["Royal Crypt","Sanctuary"]
		var tex = 1 if royal else 2 if room=="Entrance" else 0
		var tint = (COLD if cold else Color("c9bcc3") if royal else Color("97a2b9"))*(.83+.016*(n%8))
		var area = Rect2(pos,Vector2(32,32))
		var uv = Rect2(Vector2(world%6)*32,Vector2(32,32))
		batches[tex].append([area,uv,tint])
		if n%9<2: batches[3].append([area,uv,Color(.7,.65,.6,.45)])
		if cell[1] or cell[2] or cell[4] or cell[5]: walls.append([cell,pos,world,tint])
	for i in batches.size():
		for command in batches[i]:
			draw_texture_rect_region(TILES[i],command[0],command[1],command[2])
	for entry in walls:
		var cell = entry[0]
		var pos = entry[1]
		var world = entry[2]
		var tint = entry[3]
		if cell[1]:
			draw_texture_rect_region(VAULT,Rect2(pos-Vector2(0,125),Vector2(32,128)),Rect2(world.x%5*31,0,31,130),tint)
			draw_rect(Rect2(pos,Vector2(32,8)),Color("06091477"))
		if cell[2]: draw_rect(Rect2(pos+Vector2(0,25),Vector2(32,7)),Color("090c1455"))
		for side in [-1,1]:
			if cell[4 if side<0 else 5]:
				draw_texture_rect_region(PIER,Rect2(pos+Vector2(-16 if side<0 else 16,-8),Vector2(32,40)),Rect2(12,46,37,40),tint)
