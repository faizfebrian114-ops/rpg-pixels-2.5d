extends RefCounted
# Tile coordinates are relative to the instance. IDs survive layout changes.
const ID = "fallen_king"
const BOSS = "king.throne"
const ENTRY = Vector2i(52,98)
const SHRINE = Vector2i(52,39)
const ROOMS = {
	"Entrance":Rect2i(43,89,19,15),
	"Forgotten Hall":Rect2i(40,66,25,17),
	"Royal Crypt":Rect2i(13,65,19,19),
	"Vault of Ash":Rect2i(5,90,15,10),
	"Chapel of Keys":Rect2i(10,44,23,13),
	"Guardian Chamber":Rect2i(78,65,21,18),
	"Watch Gallery":Rect2i(76,43,18,14),
	"Sanctuary":Rect2i(43,33,19,12),
	"Throne Room":Rect2i(37,4,31,23)
}
const LINKS = [
	Rect2i(50,82,5,8),Rect2i(32,73,8,5),Rect2i(10,72,5,4),
	Rect2i(10,50,5,24),Rect2i(25,56,5,10),Rect2i(11,83,4,8),Rect2i(11,80,6,4),
	Rect2i(65,73,13,5),Rect2i(85,56,5,10),Rect2i(69,48,8,5),
	Rect2i(66,37,5,16),Rect2i(61,37,6,5),Rect2i(50,44,5,23),Rect2i(50,26,5,8),
	Rect2i(94,48,10,4),Rect2i(100,48,4,30),Rect2i(98,74,5,4)
]
const DOORS = {"iron":[71,75,0],"secret":[13,86,1],"shortcut":[52,54,1],"oath":[68,44,1],"crown":[52,30,1]}
const CHESTS = {
	"provisions":[47,94,{"health_potion":2}],
	"key":[21,49,{"Gold":16}],
	"ashes":[11,94,{"knight_shield":1,"Gold":45}],
	"tithe":[92,78,{"Gold":18,"stamina_potion":2}],
	"sentinel":[90,47,{"iron_armor":1}]
}
const TRAPS = [[52,85],[36,75],[27,61],[12,61],[75,75],[87,60],[102,57],[68,49]]
const HOST = {
	"sentinel":[49,73],"bow":[57,70],"warden":[21,73],"bones":[28,69],
	"crypt_bow":[14,51],"deacon":[25,51],"shade":[15,95],
	"elite":[87,74],"high_bow":[92,69],"sentry":[83,50],"last_bow":[101,63]
}
var tiles := {}
func _init():
	for r in ROOMS.values()+LINKS:
		for x in range(r.position.x,r.end.x):
			for y in range(r.position.y,r.end.y): tiles[Vector2i(x,y)] = true

func room(t):
	for key in ROOMS:
		if ROOMS[key].has_point(t): return key
	return "King’s Passage"
