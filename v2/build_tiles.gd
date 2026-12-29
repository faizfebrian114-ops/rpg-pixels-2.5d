# Run with --headless --script v2/build_tiles.gd after importing PNGs.
extends SceneTree

func _initialize():
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(32,32)
	for id in 2:
		tiles.add_terrain_set()
		tiles.set_terrain_set_mode(id, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
		tiles.add_terrain(id)
		tiles.set_terrain_name(id,0,["Jalan tanah","Batu aus"][id])
		tiles.set_terrain_color(id,0,[Color.SANDY_BROWN,Color.SLATE_GRAY][id])
		var atlas := TileSetAtlasSource.new()
		atlas.texture = load("res://v2/ground/%s.png" % ["dust","paving"][id])
		atlas.texture_region_size = tiles.tile_size
		tiles.add_source(atlas,id)
		var index := 0
		for mask in 256:
			var valid := true
			for k in range(1,8,2):
				if mask & (1<<k) and (not mask & (1<<(k-1)) or not mask & (1<<((k+1)%8))):
					valid = false
			if not valid:
				continue
			for variant in 4:
				var pos := Vector2i(index%16,index>>4)
				atlas.create_tile(pos)
				var data := atlas.get_tile_data(pos,0)
				data.terrain_set = id
				data.terrain = 0
				for bit in 8:
					if mask & (1<<bit):
						data.set_terrain_peering_bit([0,3,4,7,8,11,12,15][bit],0)
				index += 1
		assert(index == 188)
	quit(ResourceSaver.save(tiles,"res://v2/roads.tres"))
