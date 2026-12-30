extends Node2D
const Grid = preload("../grid.gd")
const Painter = preload("res://overworld/paths.gd")
const WATER = preload("res://overworld/art/water.png")
var water_mat := ShaderMaterial.new()
var grid := Grid.new(2)
var paths := {}
var roads := {}
var stone := {}

static func center(t:Vector2i) -> Vector2:
	return Vector2(t)*32+Vector2(-8176,16)

func _ready():
	water_mat.shader = preload("water.gdshader")
	for key in ["meadow","shade"]:
		var base = VillageArt.draw_at(self,"ground/"+key,Vector2(-8192,0),-6 if key=="meadow" else 3)
		base.centered = false
		base.offset = Vector2.ZERO
		base.region_enabled = true
		base.region_rect = Rect2(0,0,20992,12800)
		base.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for y in Grid.SIZE.y:
		var start := -1
		for x in range(Grid.SIZE.x+1):
			var p := Vector2i(x,y)
			var k := grid.tile(p) if x<256 else Grid.LAND
			if k==Grid.WATER:
				if start<0: start=x
			elif start>=0:
				water(start,x,y)
				start=-1
			if k in [Grid.ROAD,Grid.LANE,Grid.PLAZA,Grid.BRIDGE] or (p-grid.fountain).length()<5:
				var tile := p-Vector2i(256,0)
				roads[tile] = true
				if k==Grid.PLAZA or (k==Grid.ROAD and x>57 and x<231 and y>41 and y<203):
					stone[tile] = true
	# Keep the old world coordinates beyond the eastern bridges.
	for line in [[[0,73],[19,73],[45,49],[72,49],[99,36]],[[45,49],[46,99]],[[0,157],[20,157],[38,156]]]:
		for i in range(1,line.size()):
			var a := Vector2(line[i-1][0],line[i-1][1])
			var b := Vector2(line[i][0],line[i][1])
			for step in ceili(a.distance_to(b)*2)+1:
				var q := Vector2i(a.move_toward(b,step*0.5).round())
				for dx in range(-2,3):
					for dy in range(-2,3): paths[q+Vector2i(dx,dy)] = true
	roads.merge(paths)
	Painter.paint($Dust,roads,{})
	Painter.paint($Paving,stone,{},1)
	for y in [grid.plan.at(228,73).y,grid.plan.at(228,151).y]:
		var deck := Sprite2D.new()
		deck.texture = preload("res://overworld/art/bridge.png")
		deck.position = center(Vector2i(249+roundi(3*sin(y*0.09)),y))-Vector2(0,16)
		deck.scale = Vector2(1.45,1.24)
		deck.z_index = -2
		add_child(deck)

func water(a:int,b:int,y:int):
	var band := Sprite2D.new()
	band.texture = WATER
	band.material = water_mat
	band.texture_repeat = CanvasItem.TEXTURE_REPEAT_MIRROR
	band.position = center(Vector2i(a,y))+Vector2((b-a-1)*16,0)
	band.region_enabled = true
	band.region_rect = Rect2(a*32,y*32,(b-a)*32,32)
	band.z_index = -3
	add_child(band)
	VillageArt.block(self,band.position,band.region_rect.size)

func clear(t:Vector2i,margin:=1) -> bool:
	if t.x>=0: return not paths.has(t)
	var p := t+Vector2i(256,0)
	for y in range(maxi(0,p.y-margin),mini(224,p.y+margin+1)):
		for x in range(maxi(0,p.x-margin),mini(256,p.x+margin+1)):
			var k := grid.tile(Vector2i(x,y))
			if k>=Grid.CROP or k==Grid.WATER: return false
	return true
