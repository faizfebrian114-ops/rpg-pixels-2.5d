extends RefCounted

const STEP=16
const BASE=Vector2(-8192,0)
const Schedule=preload("schedule.gd")
const SPOTS={
	"tegar/drill":["watch",32,80],
	"bayu/clinic":["clinic",32,112],
	"ayu/market":["market",80,96]
}
var grid=AStarGrid2D.new()
var town
var homes={}
var posts={}
var queries:=0
var usec:=0

func cell(p:Vector2)->Vector2i:
	return Vector2i(((p-BASE)/STEP).round())

func point(c:Vector2i)->Vector2:
	return BASE+Vector2(c)*STEP

func build(t,people):
	town=t
	grid.region=Rect2i(0,0,512,448)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	var ignored=[]
	var occupied={}
	for id in people:
		var r=people[id]
		ignored.append(r.actor.blocker)
		posts[id]=r.actor.global_position
		var house=Schedule.PEOPLE.data[id][2]
		var n=occupied.get(house,0)
		occupied[house]=n+1
		homes[id]=town.entry(house)+Vector2(-32 if n%2==0 else 32,-80+32*(n/2))
	for house in town.buildings.values(): ignored.append(house.door.blocker)
	for y in 224:
		for x in 256:
			var p=Vector2i(x,y)
			var kind=t.grid.tile(p)
			if kind in [t.grid.WATER,t.grid.FOREST]:
				grid.fill_solid_region(Rect2i(p*2,Vector2i(2,2)))
			elif kind<t.grid.PLAZA or kind==t.grid.WALL:
				grid.fill_weight_scale_region(Rect2i(p*2,Vector2i(2,2)),3)
	for body in t.find_children("*","StaticBody2D",true,false):
		if body in ignored or not body.collision_layer&1: continue
		for col in body.get_children():
			if not col is CollisionShape2D: continue
			var rect=col.global_transform*col.shape.get_rect()
			rect=rect.grow(8)
			var low=Vector2i(((rect.position-BASE)/STEP).ceil())
			var high=Vector2i(((rect.end-BASE)/STEP).floor())
			grid.fill_solid_region(Rect2i(low,high-low+Vector2i.ONE).intersection(grid.region))

func nearest(p:Vector2)->Vector2i:
	var c=cell(p)
	for radius in 9:
		for y in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				var n=c+Vector2i(x,y)
				if grid.is_in_boundsv(n) and not grid.is_point_solid(n): return n
	return c

func destination(id:String,site:String,slot:int)->Vector2:
	var plaza=point(town.grid.fountain*2+Vector2i(1,9))
	var offset=Vector2((slot%5-2)*32,(slot/5)*32)
	var target:Vector2
	var spot=SPOTS.get(id+"/"+site)
	if spot: return point(nearest(town.entry(spot[0])+Vector2(spot[1],spot[2])))
	match site:
		"work": return posts[id]
		"home": target=homes[id]
		"lunch": target=plaza+Vector2([-32,32,0][slot],16 if slot==2 else 32)
		"square": target=plaza+offset+Vector2(0,112)
		"drill": target=town.entry("watch")+offset+Vector2(0,80)
		"gate": target=town.entry("post")+offset+Vector2(0,80)
		"herbs": target=town.entry("lab")+Vector2(-160,80)
		"stroll": target=town.entry("gazebo")+offset+Vector2(144,112)
		"pier": target=town.entry("pier")+offset+Vector2(0,110)
		"garden": target=town.entry("gazebo")+offset+Vector2(0,96)
		"cafe": target=town.entry("inn")+offset+Vector2(0,96)
		_: target=town.entry(site)+offset+Vector2(0,96)
	return point(nearest(target))

func path(start:Vector2,goal:Vector2,avoid=null)->PackedVector2Array:
	var stamp=Time.get_ticks_usec()
	queries+=1
	var first=nearest(start)
	var end=nearest(goal)
	var temp=[]
	for obstacle in (avoid if avoid is Array else ([] if avoid==null else [avoid])):
		for x in range(-1,2):
			for y in range(-1,2):
				var p=cell(obstacle)+Vector2i(x,y)
				if grid.is_in_boundsv(p) and p!=first and p!=end and not grid.is_point_solid(p):
					temp.append(p)
					grid.set_point_solid(p)
	var cells=grid.get_id_path(first,end)
	for p in temp: grid.set_point_solid(p,false)
	var result=PackedVector2Array()
	for i in cells.size():
		if i>0 and i+1<cells.size() and cells[i]-cells[i-1]==cells[i+1]-cells[i]: continue
		result.append(point(cells[i]))
	if not result.is_empty() and result[-1]!=goal: result.append(goal)
	usec+=Time.get_ticks_usec()-stamp
	return result
