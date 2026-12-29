@tool
extends Node2D

const ART = {
	"door": preload("res://assets/environment/buildings/door.png"),
	"slate_roof": preload("res://assets/environment/buildings/slate_roof.png"),
	"stone_house": preload("res://assets/environment/buildings/stone_house.png"),
	"tile_roof": preload("res://assets/environment/buildings/tile_roof.png"),
	"window": preload("res://assets/environment/buildings/window.png"),
	"wood_house": preload("res://assets/environment/buildings/wood_house.png"),
	"barrel": preload("res://assets/environment/props/barrel.png"),
	"chest": preload("res://assets/environment/props/chest.png"),
	"crate": preload("res://assets/environment/props/crate.png"),
	"fence": preload("res://assets/environment/props/fence.png"),
	"log": preload("res://assets/environment/props/log.png"),
	"rocks": preload("res://assets/environment/props/rocks.png"),
	"well": preload("res://assets/environment/props/well.png"),
	"cobble": preload("res://assets/environment/terrain/cobble.png"),
	"grass": preload("res://assets/environment/terrain/grass.png"),
	"grass1": preload("res://assets/environment/terrain/grass1.png"),
	"grass2": preload("res://assets/environment/terrain/grass2.png"),
	"grass_cobble": preload("res://assets/environment/terrain/grass_cobble.png"),
	"grass_soil": preload("res://assets/environment/terrain/grass_soil.png"),
	"grass_trail": preload("res://assets/environment/terrain/grass_trail.png"),
	"soil": preload("res://assets/environment/terrain/soil.png"),
	"soil_cobble": preload("res://assets/environment/terrain/soil_cobble.png"),
	"soil_trail": preload("res://assets/environment/terrain/soil_trail.png"),
	"trail": preload("res://assets/environment/terrain/trail.png"),
	"trail_cobble": preload("res://assets/environment/terrain/trail_cobble.png"),
	"apple": preload("res://assets/environment/vegetation/apple.png"),
	"bush": preload("res://assets/environment/vegetation/bush.png"),
	"flowers": preload("res://assets/environment/vegetation/flowers.png"),
	"oak": preload("res://assets/environment/vegetation/oak.png"),
	"pine": preload("res://assets/environment/vegetation/pine.png"),
	"poppies": preload("res://assets/environment/vegetation/poppies.png"),
	"tall_grass": preload("res://assets/environment/vegetation/tall_grass.png"),
}

# Grid vertices describe the paving, clockwise from the upper left.
func road(x: int, y: int) -> bool:
	return (y in [7, 8] and x >= 4 and x <= 16) or (y >= 8 and x in [9, 10, 11]) or (y in [5, 6] and x in [5, 6, 14, 15])

func place(key: String, x: int, y: int) -> void:
	var tex: Texture2D = ART[key]
	var size := tex.get_size()
	draw_set_transform_matrix(Transform2D(Vector2(0.91, 0), Vector2(-0.36, 0.32), Vector2(x + 4, y + 4)))
	draw_texture(tex, Vector2(-size.x / 2, -size.y), Color(0.07, 0.08, 0.06, 0.46))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	draw_texture(tex, Vector2(x - size.x / 2, y - size.y))

@export var catalog := false:
	set(value):
		catalog = value
		queue_redraw()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		catalog = not catalog

func _draw() -> void:
	if catalog:
		draw_rect(Rect2(0,0,640,384), Color("252921"))
		draw_texture(ART.tile_roof, Vector2(16,0))
		draw_texture(ART.slate_roof, Vector2(218,0))
		place("door", 460, 80)
		place("window", 508, 72)
		for j in 6:
			draw_texture(ART[["grass","grass1","grass2","soil","trail","cobble"][j]],Vector2(530+35*(j%3),18+35*floori(j/3.0)))
			draw_texture(ART[["grass_soil","grass_trail","grass_cobble","soil_trail","soil_cobble","trail_cobble"][j]], Vector2(12+142*(j%3),106+138*floori(j/3.0)))
		for item in [["pine",476,232],["apple",570,232],["oak",508,369],["bush",602,357]]:
			place(item[0],item[1],item[2])
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 852
	for y in 12:
		for x in 20:
			var pos := Vector2(x, y) * 32
			var mask := int(road(x,y)) + 2*int(road(x+1,y)) + 4*int(road(x+1,y+1)) + 8*int(road(x,y+1))
			if mask == 0:
				draw_texture(ART[["grass", "grass1", "grass2"][rng.randi_range(0,2)]], pos)
			else:
				var rect := Rect2((mask%4)*32, (mask>>2)*32,32,32)
				var surface := "grass_trail" if y > 8 else "grass_cobble"
				draw_texture_rect_region(ART[surface], Rect2(pos, Vector2(32,32)), rect)
				if y == 8:
					# Follow the same grass boundary on both sides of the fork.
					for col in 32:
						var depth := 16 + roundi(3*sin((pos.x+col)*0.13)) + col%3
						var offset := Vector2(col, depth)
						var strip := Vector2(1,32-depth)
						draw_texture_rect_region(ART.grass_trail, Rect2(pos+offset,strip), Rect2(rect.position+offset,strip))
	for i in 110:
		var x := rng.randi_range(0,639)
		var y := rng.randi_range(0,383)
		if not road(roundi(x/32.0),roundi(y/32.0)):
			place(["flowers","poppies","tall_grass"][i%3],x,y)
	for item in [
		["pine",24,115],["oak",311,117],["pine",370,104],["apple",587,110],
		["wood_house",174,169],["stone_house",464,169],["bush",80,173],
		["barrel",112,184],["crate",139,185],["chest",519,184],
		["fence",246,198],["fence",393,198],["well",319,210],
		["apple",36,226],["rocks",68,241],["pine",593,237],
		["bush",567,251],["barrel",539,246],["flowers",341,219],
		["fence",183,314],["fence",247,314],["fence",407,314],
		["oak",73,362],["bush",125,363],["log",182,353],["rocks",246,359],
		["apple",475,362],["pine",570,370],["bush",604,378],["poppies",431,370]]:
		place(item[0], item[1], item[2])
