extends RefCounted
# Authored in tile coordinates. Shared by the map, terrain, streaming and AI.
const LIMIT = 400
const CROSSINGS = [48,140,240,350]
const NAMES = ["Desa Rowan","Rowan Outskirts","Outer Forest","Deep Forest","Orc Territory","Ancient Ruins"]
const ROADS = [
	[[99,36],[110,36],[126,44],[149,39],[165,48],[198,48],[223,61],[245,52],[266,66],[302,61],[328,44],[353,51],[372,34]],
	[[126,44],[119,73],[128,99],[150,113],[163,140],[201,140],[226,155],[256,134],[279,150],[311,143],[337,161],[372,154]],
	[[46,99],[52,124],[82,135],[106,126],[128,99],[148,80],[149,39]],
	[[52,124],[38,156],[65,187],[51,215],[82,239],[113,231],[137,250],[161,240],[201,240],[229,218],[254,234],[278,213],[318,226],[346,205],[371,232]],
	[[106,126],[91,167],[122,185],[113,231],[100,267],[122,298],[109,336],[142,357],[162,350],[201,350],[230,329],[254,355],[291,347],[321,366],[361,346]],
	[[223,61],[205,87],[228,106],[226,155],[212,182],[229,218],[212,267],[233,290],[230,329]],
	[[302,61],[291,92],[266,104],[256,134],[263,178],[278,213],[269,262],[296,292],[291,347]],
	[[353,51],[332,88],[356,115],[337,161],[346,205],[332,264],[357,293],[361,346]],
	[[38,156],[15,193],[28,236],[19,274],[45,303],[72,292],[100,267]],
	[[45,303],[32,346],[63,371],[109,336]],
	[[137,250],[152,282],[122,298]],[[233,290],[266,307],[296,292],[318,304],[357,293]],
	[[82,239],[93,205],[65,187]],[[150,113],[132,155],[122,185]],
	[[245,52],[255,27],[285,19]],[[332,88],[307,109],[311,143]],
	[[318,226],[307,257],[332,264]],[[228,106],[240,92],[266,104]],
	[[110,36],[114,19],[136,13]],[[91,167],[61,159]],[[212,267],[200,300]],
	[[254,355],[248,382]],[[356,115],[384,97]],[[72,292],[82,321]],
	[[328,44],[317,23],[343,15],[372,34]],[[318,304],[325,330],[361,346]]]
const CAMPS = [[226,155],[212,267],[266,104],[233,290],[278,213],[254,355],[205,87]]
const ORCS = [[332,264],[318,304],[361,346],[346,205],[296,292],[321,366],[371,232]]
const RUINS = [[302,61],[328,44],[353,51],[332,88],[356,115],[372,34],[311,143],[317,23],[343,15]]
const TREASURE = [[136,13],[61,159],[200,300],[248,382],[384,97],[82,321],[151,282],[284,19],[20,274],[327,332]]
const POSTS = {
	Vector2i(110,36):"← Rowan    → Jembatan utara    ↓ Lembah",
	Vector2i(52,124):"↑ Rowan    → Hutan luar    ↓ Tebing",
	Vector2i(128,99):"← Ladang    ↑ Jembatan utara    → Sungai",
	Vector2i(223,61):"← Rowan    → Reruntuhan    ↓ Kemah goblin",
	Vector2i(226,155):"← Sungai    ↑ Reruntuhan    ↓ Rimba",
	Vector2i(229,218):"← Sungai    → Wilayah orc    ↓ Rimba",
	Vector2i(318,226):"↑ Reruntuhan    → Orc    ← Rimba",
	Vector2i(230,329):"← Jembatan selatan    → Benteng orc",
	Vector2i(113,231):"↑ Rowan    → Jembatan    ↓ Menara selatan",
	Vector2i(353,51):"↗ Crypt of the Fallen King    ← Menara    ↓ Barak"}
const HABITATS = {
	"slime":[[111,36],[121,63],[54,117],[83,137],[115,91],[134,46],[117,24],[40,141]],
	"wolf":[[149,39],[156,112],[132,155],[122,185],[66,187],[38,156],[28,236],[113,231],[151,278],[72,292],[110,335],[64,370],[145,357],[20,274],[46,303]],
	"goblin":CAMPS+[[223,61],[228,106],[212,182],[229,218],[230,329],[266,307],[291,347],[256,134],[254,234]],
	"orc":ORCS+[[307,257],[318,226],[357,293],[337,176],[326,330]],
	"bone":RUINS+[[291,92],[307,109],[337,161]],
	"archer":[[326,46],[355,49],[330,90],[370,35],[309,143],[345,16],[303,63]]}
var roads := {}
var lots := {}
var special := {}
var signs := {}
var nests := []
var bridges := []
var cache := {}
var density := FastNoiseLite.new()

static func center(t) -> Vector2:
	return Vector2(t[0],t[1])*32+Vector2(16,16)

static func river(y: float) -> float:
	return roundf(180*32+260*sin(y/960.0)+83*sin(y/350.0))

static func region(p: Vector2) -> int:
	var t := p/32
	if t.x<100 and t.y<100: return 0
	if t.x<133 and t.y<144: return 1
	if p.x<river(p.y): return 2
	if t.x>283 and t.y<167: return 5
	if t.x>286 and t.y>=167: return 4
	return 3

func reserve(p: Vector2, radius: int):
	var c := Vector2i(p/32)
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			if x*x+y*y<=radius*radius: special[c+Vector2i(x,y)] = true

func place(key: String,p: Vector2,w: int,h: int):
	var id := Vector2i(p/1024)
	if not lots.has(id): lots[id] = []
	lots[id].append([key,p,w,h])
	reserve(p,ceili(w/64.0)+2)

func _init():
	density.seed = 5161
	density.frequency = 0.002
	for road in ROADS:
		for i in range(1,road.size()):
			var a := Vector2(road[i-1][0],road[i-1][1])
			var b := Vector2(road[i][0],road[i][1])
			for j in ceili(a.distance_to(b)*2)+1:
				var t := a.move_toward(b,0.5*j)
				var tile := Vector2i(t.round())
				for x in range(-2,3):
					for y in range(-2,3):
						var c := tile+Vector2i(x,y)
						if t.distance_to(Vector2(c))<=(1.45 if road.size()>4 else 0.85):
							roads[c] = true
	for y in CROSSINGS:
		var p := Vector2(river(y*32+16),y*32+16)
		bridges.append(p)
		place("bridge",p,0,0)
		place("lamp",p+Vector2(-122,45),10,10)
	for t in POSTS:
		var p := center(t)+Vector2(-60,-57)
		signs[p] = POSTS[t]
		place("board",p,28,10)
	for t in TREASURE:
		place("chest",center(t),28,14)
	for t in CAMPS+ORCS:
		var p := center(t)
		var orc: bool = t in ORCS
		var side: int = 1 if t[1]%2 else -1
		reserve(p,9 if orc else 7)
		place("lodge" if orc else "tent",p+Vector2(78*side,-112),93,44)
		place("tent",p+Vector2(-89*side,-82),80,34)
		place("fire",p+Vector2(83*side,91),26,16)
		place("legacy/props/barrel",p+Vector2(-134*side,-53),20,12)
		if orc:
			place("lodge",p+Vector2(-217*side,42),100,42)
			place("flag",p+Vector2(166*side,-75),17,10)
			place("weapons",p+Vector2(-143*side,105),44,17)
			for j in 3: place("legacy/props/fence",p+Vector2(58*j*side,191),58,8)
	for t in RUINS:
		var p := center(t)
		reserve(p,9)
		if t==[372,34]:
			reserve(p+Vector2(0,-145),11)
			place("gate",p+Vector2(0,-145),100,42)
			continue
		for x in [-1,1]:
			for y in [-1,1]:
				place("column",p+Vector2(136*x,99*y),33,17)
				place("legacy/props/rocks",p+Vector2(153*x,99*y+8),38,12)
		place("tower",p+Vector2(0,-145),100,42)
	for t in [[151,89],[15,193],[32,346],[142,357],[240,92],[263,178],[212,182],[295,346],[356,115],[384,97],[132,155],[19,274],[118,71]]:
		place("rune",center(t)+Vector2(62,40),33,20)
	for t in [[144,42],[78,236],[205,85],[325,333],[260,31],[40,157],[59,367],[222,218],[270,262]]:
		var p := center(t)
		place("cart",p,58,18)
		place("tent",p+Vector2(-74,-54),81,38)
		place("legacy/props/crate",p+Vector2(19,30),25,12)
	for k in HABITATS:
		cache[k] = load("res://forest/species/"+k+".tres").duplicate()
		cache[k].leash *= 1.55
		cache[k].aggro *= 1.2
		for t in HABITATS[k]:
			var home := center(t)
			reserve(home,5)
			var pack := nests.size()
			nests.append([home,k,pack])
			if k in ["wolf","goblin"]: nests.append([home+Vector2(86,28),k,pack])
