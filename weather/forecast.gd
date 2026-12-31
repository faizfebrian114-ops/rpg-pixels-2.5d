extends RefCounted

signal changed(id:String)
const IDS = ["clear","rain","fog","storm"]
const RULES = preload("climate.json")
const BLEND_SECONDS = 4.0
var rng := RandomNumberGenerator.new()
var current := "clear"
var until := 0
var origin := Vector4(1,0,0,0)
var blend := 1.0
var weights := Vector4(1,0,0,0)

func setup(clock):
	restore({},clock.elapsed_minutes)
	clock.minute_changed.connect(func(day,minute): advance((day-1)*1440+minute))

func advance(now:int):
	if now<until: return
	var next := current
	# Walk elapsed intervals, including sleep, without replaying missed NPC events.
	while now>=until:
		var choice := rng.rand_weighted(PackedFloat32Array(RULES.data[next].next))
		next=IDS[choice]
		var span:Array=RULES.data[next].minutes
		until+=rng.randi_range(int(span[0]),int(span[1]))
	begin(next,until)

func begin(id:String,end_minute:int):
	until=end_minute
	if id==current: return
	origin=weights
	blend=0.0
	current=id
	changed.emit(id)

func fade(dt:float):
	blend=minf(1.0,blend+dt/BLEND_SECONDS)
	var target := Vector4.ZERO
	target[IDS.find(current)]=1
	weights=origin.lerp(target,smoothstep(0.0,1.0,blend))

func capture() -> Dictionary:
	return {"version":1,"id":current,"until":until,"random":rng.state,"origin":origin,"blend":blend}

static func valid(data,now:float) -> bool:
	if not data is Dictionary or data.get("version")!=1 or data.get("id") not in IDS: return false
	if not data.get("random") is int or not data.get("until") is int: return false
	if data.until<=now or data.until>now+260: return false
	if not data.get("blend") is float or not is_finite(data.blend) or data.blend<0 or data.blend>1: return false
	if not data.get("origin") is Vector4: return false
	var v:Vector4=data.origin
	return v.is_finite() and v[v.min_axis_index()]>=0 and is_equal_approx(v.x+v.y+v.z+v.w,1.0)

func restore(data:Dictionary,now:float):
	if data.is_empty():
		rng.randomize()
		current="clear"
		until=floori(now)+120
		origin=Vector4(1,0,0,0)
		blend=1.0
	else:
		current=data.id
		until=data.until
		rng.state=data.random
		origin=data.origin
		blend=data.blend
	fade(0.0)
	changed.emit(current)
