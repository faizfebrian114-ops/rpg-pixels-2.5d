extends Node

const TRACKS = [preload("birds.wav"),preload("crickets.wav"),preload("res://weather/rain.wav"),
	preload("res://weather/mist.wav"),preload("res://weather/storm.wav")]
var world
var clock
var lamps := {}
var channels := []
var indoor_mix := 0.0
var tint := Color.WHITE
var darkness := 0.0
var transitioning := false

func setup(w):
	world = w
	clock = w.clock
	for stream in TRACKS:
		var player := AudioStreamPlayer.new()
		var sample:AudioStreamWAV = stream.duplicate()
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = roundi(sample.get_length()*sample.mix_rate)
		player.stream = sample
		player.volume_db = -80
		add_child(player)
		channels.append(player)
	clock.skipped.connect(func(_minutes): transitioning=true)
	var town = w.get_node("Depth/Rowan")
	for lamp in town.find_children("*","PointLight2D",true,false):
		# Keep sanctuary candles and alchemy lights under their own controllers.
		if lamp.get_parent()==town or lamp.get_parent() in town.buildings.values():
			lamps[lamp] = lamp.energy
	apply(0.0)

func _process(dt):
	apply(dt)

func apply(dt):
	var t:float = fmod(clock.elapsed_minutes,1440.0)
	var next:Color = clock.calendar.light_curve.sample(t/1440.0)
	var night := 1.0-smoothstep(300,435,t)+smoothstep(1005,1170,t)
	if transitioning:
		tint = tint.lerp(next,minf(1,dt*6))
		darkness = move_toward(darkness,night,dt*2.5)
		if absf(tint.r-next.r)+absf(tint.g-next.g)+absf(tint.b-next.b)<0.005 and darkness==night:
			transitioning=false
	else:
		tint = next
		darkness = night
	var inside := false
	for house in world.get_node("Depth/Rowan").buildings.values():
		if house.inside:
			inside = true
			break
	indoor_mix = move_toward(indoor_mix,1 if inside else 0,dt*4)
	world.weather.fade(dt)
	var weights:Vector4=world.weather.weights
	var outside := 0.0 if world.interior else 1.0-indoor_mix
	var filter_color:Color=world.atmosphere.veil.update_view(weights,outside,darkness,dt)
	if not world.interior:
		var base := Color("adbdce") if world.region_id==3 and world.hero.position.x>=0 else Color.WHITE
		world.light.color = (base*tint*filter_color).lerp(Color("ffedcf"),indoor_mix*0.76)
	for lamp in lamps:
		lamp.energy = lamps[lamp]*lerpf(0.16,1.45,maxf(darkness,weights.w*0.62+weights.z*0.35))
	var volume := 0.0 if world.interior else 0.085*(1.0-indoor_mix*0.94)
	var wildlife := volume*(0.18+0.82*weights.x+0.38*weights.z)
	var targets := [wildlife*(1.0-darkness),wildlife*darkness,
		volume*1.8*(weights.y+weights.w),volume*weights.z,volume*2.5*weights.w]
	for i in channels.size():
		var player:AudioStreamPlayer = channels[i]
		var target:float = targets[i]
		var level := move_toward(player.volume_linear,target,dt*0.14)
		if level>0 and not player.playing: player.play()
		player.volume_linear = level
		if level==0 and player.playing: player.stop()
