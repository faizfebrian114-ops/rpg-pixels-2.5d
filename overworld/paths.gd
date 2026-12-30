extends RefCounted
# Same blob mask order as v2/build_tiles.gd. Resolve neighbors globally.
static func paint(layer: TileMapLayer, roads: Dictionary, village: Dictionary, source := 0):
	var masks := {}
	for mask in 256:
		var valid := true
		for k in range(1,8,2):
			if mask & (1<<k) and (not mask & (1<<(k-1)) or not mask & (1<<((k+1)%8))): valid = false
		if valid: masks[mask] = masks.size()*4
	var offsets := [Vector2i.RIGHT,Vector2i(1,1),Vector2i.DOWN,Vector2i(-1,1),Vector2i.LEFT,Vector2i(-1,-1),Vector2i.UP,Vector2i(1,-1)]
	for tile in roads:
		var bits := 0
		for i in 8:
			if roads.has(tile+offsets[i]) or village.has(tile+offsets[i]): bits |= 1<<i
		for i in range(1,8,2):
			if not bits & (1<<(i-1)) or not bits & (1<<((i+1)%8)): bits &= ~(1<<i)
		var n: int = masks[bits]+posmod(hash(tile),4)
		layer.set_cell(tile,source,Vector2i(n%16,n>>4))
