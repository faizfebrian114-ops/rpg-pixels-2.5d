extends Node2D
const Grid = preload("grid.gd")
const Site = preload("Site.tscn")
const ORIGIN = Vector2(40,126)
var grid:Grid
var atlas := TileSet.new()
var overview := true
var show_routes := true
var selected := 0
var build_us := 0
var clock := 0.0

func _ready():
	get_window().content_scale_size = Vector2i(2048,1536)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_stretch = Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	$Player/Camera2D.enabled = false
	var img := Image.create_empty(32*Grid.COLORS.size(),32,false,Image.FORMAT_RGB8)
	for i in Grid.COLORS.size():
		img.fill_rect(Rect2i(32*i,0,32,32),Color(Grid.COLORS[i]))
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(img)
	source.texture_region_size = Vector2i(32,32)
	atlas.tile_size = Vector2i(32,32)
	atlas.add_physics_layer()
	atlas.add_source(source,0)
	for i in Grid.COLORS.size():
		var p := Vector2i(i,0)
		source.create_tile(p)
		if i in [Grid.FOREST,Grid.WATER]:
			var data := source.get_tile_data(p,0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0,0,PackedVector2Array([Vector2(-16,-16),Vector2(16,-16),Vector2(16,16),Vector2(-16,16)]))
	$Terrain.tile_set = atlas
	$Terrain.visibility_layer = 2
	build(1)

func build(index:int):
	var start := Time.get_ticks_usec()
	for child in $Sites.get_children(): child.free()
	grid = Grid.new(index)
	queue_redraw()
	for y in Grid.SIZE.y:
		for x in Grid.SIZE.x:
			var p := Vector2i(x,y)
			$Terrain.set_cell(p,0,Vector2i(grid.tile(p),0))
	for id in grid.sites:
		var site = Site.instantiate()
		site.name = id
		$Sites.add_child(site)
		site.install(grid.sites[id])
	for rect in grid.pillars:
		var column := StaticBody2D.new()
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = Vector2(rect.size)*32
		column.position = Vector2(rect.position)*32+shape.shape.size/2
		column.add_child(shape)
		$Sites.add_child(column)
	var font := StaticBody2D.new()
	var col := CollisionShape2D.new()
	col.shape = RectangleShape2D.new()
	col.shape.size = Vector2(224,224)
	font.position = Vector2(grid.fountain)*32+Vector2(16,16)
	font.add_child(col)
	$Sites.add_child(font)
	build_us = Time.get_ticks_usec()-start
	visit(selected)

func visit(index:int):
	selected = posmod(index,grid.sites.size())
	var lot = grid.sites.values()[selected]
	$Player.position = Vector2(lot.entry)*32+Vector2(16,88)
	refresh()

func refresh():
	$Player.set_physics_process(not overview)
	get_viewport().canvas_cull_mask = 1 if overview else 3
	if overview != was_overview:
		was_overview = overview
		queue_redraw()
	var zoom := 6.0/32 if overview else 3.0
	var pos:Vector2 = ORIGIN if overview else Vector2(1024,920)-$Player.position*zoom
	get_viewport().canvas_transform = Transform2D(0,Vector2.ONE*zoom,0,pos)
	$Labels/Map.queue_redraw()

func _process(dt):
	clock += dt
	if overview:
		if show_routes: $Labels/Map.queue_redraw()
	else:
		$Player.position = $Player.position.clamp(Vector2(8,8),Vector2(Grid.SIZE)*32-Vector2(8,8))
		refresh()

func _unhandled_key_input(e):
	if not e.pressed or e.echo: return
	match e.keycode:
		KEY_1,KEY_2,KEY_3: build(e.keycode-KEY_1)
		KEY_TAB:
			overview = not overview
			refresh()
		KEY_R:
			show_routes = not show_routes
			refresh()
		KEY_Q: visit(selected-1)
		KEY_E: visit(selected+1)

var was_overview := true

# At six pixels per tile, batch adjacent cells of the same material.
# Physics stays on the TileMapLayer and the walking view uses that layer directly.
func _draw():
	if not overview: return
	for y in Grid.SIZE.y:
		var x := 0
		while x<Grid.SIZE.x:
			var start := x
			var material_id := grid.tile(Vector2i(x,y))
			x+=1
			while x<Grid.SIZE.x and grid.tile(Vector2i(x,y))==material_id:
				x+=1
			draw_rect(Rect2(start*32,y*32,(x-start)*32,32),Color(Grid.COLORS[material_id]))
