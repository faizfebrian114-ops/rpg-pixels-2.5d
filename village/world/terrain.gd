extends Node2D

var paths := {}
var stones := {}

# Coordinates describe tile centers. V2 has distinct terrain sets per material.
func trail(points: Array, radius: float, paved := false):
	for i in range(1,points.size()):
		var a := Vector2(points[i-1][0],points[i-1][1])
		var b := Vector2(points[i][0],points[i][1])
		for j in range(ceili(a.distance_to(b)*2)+1):
			var p := a.move_toward(b,j*0.5)
			for x in range(-4,5):
				for y in range(-4,5):
					var q := Vector2i(p.round())+Vector2i(x,y)
					if Vector2(q).distance_to(p)<=radius and Rect2i(0,0,100,100).has_point(q):
						paths[q] = true
						if paved:
							stones[q] = true

func _ready():
	for key in ["meadow","shade"]:
		var tile := VillageArt.draw_at(self,"ground/"+key,Vector2.ZERO,-6 if key=="meadow" else 3)
		tile.centered = false
		tile.offset = Vector2.ZERO
		tile.region_enabled = true
		tile.region_rect = Rect2(0,0,3200,3200)
		tile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	trail([[0,55],[10,56],[21,51],[28,53],[36,52],[43,48],[50,47],[57,44],[67,46],[76,50],[83,47],[89,40],[99,36]],1.32)
	trail([[42,48],[47,48],[49,47]],2.7)
	trail([[44,47],[47,48]],1.8,true)
	trail([[43,44],[43,47],[47,48],[51,46]],0.99,true)
	trail([[56,41],[56,44],[54,45]],0.96,true)
	trail([[32,50],[32,53],[35,52]],0.87,true)
	trail([[21,51],[23,44],[24,37]],1.1)
	trail([[35,52],[40,57],[40,62],[35,64],[35,63]],1.15)
	trail([[40,62],[47,61],[51,57],[51,55]],1.0)
	trail([[47,61],[54,65],[53,71],[59,71],[59,70]],1.14)
	trail([[54,71],[47,78],[44,89],[46,99]],1.43)
	trail([[60,45],[60,51],[65,53],[65,51]],1.0)
	trail([[65,53],[72,60],[78,58],[76,50]],0.94)
	trail([[67,46],[71,39],[76,35],[76,33]],0.88)
	trail([[60,45],[63,34],[57,26],[46,20],[40,0]],1.24)
	var dirt: Array[Vector2i] = []
	var rock: Array[Vector2i] = []
	dirt.assign(paths.keys())
	rock.assign(stones.keys())
	$Dust.set_cells_terrain_connect(dirt,0,0,false)
	$Paving.set_cells_terrain_connect(rock,1,0,false)
