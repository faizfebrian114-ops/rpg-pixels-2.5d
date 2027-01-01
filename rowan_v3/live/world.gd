extends "res://overworld/world.gd"
const Land = preload("land.gd")

var life=preload("res://daily/life.gd").new()
var weather = preload("res://weather/forecast.gd").new()
var atmosphere = preload("res://weather/atmosphere.gd").new()
var housing=preload("res://housing/state.gd").new()
var household=preload("res://housing/household.gd").new()
var social_panel=preload("res://social/panel.gd").new()
var visits=preload("res://housing/visits.gd").new()
var clock = preload("res://world_time/clock.gd").new()
var sky = preload("res://world_time/sky.gd").new()
var dial = preload("res://world_time/dial.gd").new()

func west_limit() -> int:
	return -8192

func town_spawn() -> Vector2:
	return Land.center(Vector2i(128,119))

func safe(p:Vector2) -> bool:
	return p.x<0 or super(p)

func _ready():
	add_child(clock)
	housing.bind(hero,pack,hero.stats,clock)
	preload("res://social/progress.gd").install(pack,housing.chest)
	visits.setup(self)
	weather.setup(clock)
	saves = preload("save.gd").new()
	chart.free()
	chart = preload("map.gd").new()
	hero.position = town_spawn()
	hero.spawn = hero.position
	fx.camera = hero.get_node("Camera2D")
	fx.camera.limit_left = west_limit()
	# The east bridge exits into the old meadow. Reserve the second forest trail.
	for tile in $Depth/Rowan/Terrain.paths: atlas.roads[tile]=true
	super()
	add_child(atmosphere)
	atmosphere.setup(self)
	add_child(life)
	life.setup.call_deferred(self)
	add_child(sky)
	sky.setup(self)
	$UI.add_child(dial)
	dial.setup(self)
	$UI.add_child(household)
	household.setup(self)
	var social_layer=CanvasLayer.new()
	social_layer.layer=29
	social_layer.scale=Vector2.ONE*0.5
	add_child(social_layer)
	social_panel.world=self
	social_layer.add_child(social_panel)
	fx.camera.reset_smoothing()
	for pair in [[Vector2(-8192,3584),Vector2(32,7168)],[Vector2(-4096,0),Vector2(8192,32)],[Vector2(-4096,7168),Vector2(8192,32)],[Vector2(0,9984),Vector2(32,5632)]]:
		VillageArt.block(self,pair[0],pair[1])

func _process(dt):
	super(dt)
	if interior: return
	if hero.position.x<0:
		var district = $Depth/Rowan.district(hero.position)
		hud.zone = district
		title.text = district
	elif region_id==0:
		hud.zone = "Padang Timur"
		title.text = hud.zone
