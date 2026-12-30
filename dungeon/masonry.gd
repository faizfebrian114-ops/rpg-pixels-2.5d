extends Node2D
# Each quadrant is culled independently by CanvasItem.
var cells := []
var stone = preload("res://dungeon/art/stone.png")
var moss = preload("res://dungeon/art/moss.png")
var wall = preload("res://dungeon/art/wall.png")

func _draw():
	for tile in cells:
		var t: Vector2i = tile[0]
		var pos = Vector2(t*32)
		var n = absi(hash(t))
		var shade = 0.64+(n%9)*0.013
		var tint = Color(0.76,0.85,1)*shade
		draw_texture_rect_region(moss if n%7==0 else stone,Rect2(pos,Vector2(32,32)),Rect2(n%2*32,(n>>3)%2*32,32,32),tint)
		if tile[1]:
			draw_texture_rect_region(wall,Rect2(pos-Vector2(0,72),Vector2(32,72)),Rect2(posmod(t.x,3)*32,0,32,72),Color("b6bdd2"))
			draw_rect(Rect2(pos,Vector2(32,8)),Color("06091477"))
		if tile[2]: draw_rect(Rect2(pos+Vector2(0,25),Vector2(32,7)),Color("090c1455"))
