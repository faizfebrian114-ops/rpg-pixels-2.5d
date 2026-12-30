extends RefCounted
const Plan = preload("plan.gd")
const SIZE = Vector2i(256,224)
enum {LAND, FOREST, WATER, WARD, GARDEN, CROP, PLAZA, LANE, ROAD, BRIDGE, WALL}
const COLORS = ["394e49","233835","20445a","4a5b57","435f51","766749","97876b","998d77","cdb68c","a87950","252e34"]
var plan:Plan
var sites:Dictionary
var tiles := PackedByteArray()
var nav := AStarGrid2D.new()
var routes := []
var alternate:PackedVector2Array
var gate:Vector2i
var fountain:Vector2i
var pillars:Array[Rect2i] = []
var spots:Array[Vector2i] = []

func tile(p:Vector2i) -> int:
	return tiles[p.y*SIZE.x+p.x]

func paint(box:Rect2i,k:int):
	var area := box.intersection(Rect2i(Vector2i.ZERO,SIZE))
	for y in range(area.position.y,area.end.y):
		for x in range(area.position.x,area.end.x):
			tiles[y*SIZE.x+x] = k

func zone(x:int,y:int,w:int,h:int) -> Rect2i:
	var a := plan.at(x,y)
	return Rect2i(a,plan.at(x+w,y+h)-a)

func stroke(a:Vector2i,b:Vector2i,width:int):
	var n := maxi(1,ceili(a.distance_to(b)))
	for i in n+1:
		var p := Vector2i(Vector2(a).lerp(Vector2(b),float(i)/n).round())
		var k := ROAD if width>=5 else LANE
		for y in range(maxi(0,p.y-width/2),mini(SIZE.y,p.y-width/2+width)):
			for x in range(maxi(0,p.x-width/2),mini(SIZE.x,p.x-width/2+width)):
				var idx := y*SIZE.x+x
				tiles[idx] = BRIDGE if tiles[idx]==WATER else maxi(k,tiles[idx])

func street(points:Array,width:int):
	var prev := Vector2i.ZERO
	for point in points:
		var q := plan.at(point[0],point[1])
		if prev!=Vector2i.ZERO: stroke(prev,q,width)
		prev = q

func _init(index:int):
	plan = Plan.new(index)
	sites = plan.lots()
	fountain = plan.at(128,115)
	gate = Vector2i(128,221)
	tiles.resize(SIZE.x*SIZE.y)
	for y in SIZE.y:
		for x in SIZE.x:
			var edge := minf(mini(x,255-x),mini(y,223-y))
			var border := 10+3*sin(x*0.21+y*0.12)+2*cos(y*0.35-x*0.19)
			if index==0: border+=13
			if edge<border: tiles[y*SIZE.x+x] = FOREST
	for d in Plan.DISTRICTS:
		paint(zone(d[4],d[5],d[6],d[7]),GARDEN if d[0] in ["H","I"] else WARD)
	paint(zone(12,159,20,30),CROP)
	paint(zone(103,97,51,37),PLAZA)
	for y in SIZE.y:
		var river := plan.at(241,0).x+roundi(3*sin(y*0.09))
		for x in SIZE.x:
			var v := Vector2(Vector2i(x,y)-plan.at(222,182))
			if abs(x-river)<4 or (v/Vector2(22 if index!=0 else 17,14 if index!=0 else 11)).length()<1+0.07*sin(x*0.5):
				tiles[y*SIZE.x+x]=WATER
	for i in Plan.LOCAL.size():
		if index==1 and i in [1,5,6,7,8,11]: continue
		street(Plan.LOCAL[i],4)
	for line in Plan.MAIN: street(line,7 if index==2 else 6)
	stroke(plan.at(128,0),Vector2i(128,0),6)
	stroke(plan.at(128,223),Vector2i(128,223),6)
	for y in [73,151]: stroke(plan.at(228,y),Vector2i(255,plan.at(228,y).y),4)
	if index==1:
		street([[28,115],[39,124],[61,124],[89,115]],4)
		street([[72,193],[80,202],[108,202],[128,193]],4)
		street([[171,161],[160,177],[164,188],[171,193]],4)
		street([[54,73],[49,55],[54,36],[75,32],[110,34],[128,41],[165,35],[198,40],[201,73]],4)
		street([[28,73],[22,88],[28,115],[20,132],[28,151],[83,151]],4)
		street([[162,73],[169,86],[169,99],[162,115]],4)
		street([[228,73],[232,91],[228,115],[229,151],[228,161],[171,161],[171,193]],4)
		street([[21,193],[52,193],[69,190],[96,193],[128,193],[162,196],[181,193],[192,193],[193,200],[218,205],[234,202]],4)
		street([[34,151],[37,159],[42,178],[34,193]],4)
		street([[155,151],[142,166],[128,172]],4)
	if index==2:
		street([[162,151],[162,161],[199,161]],7)
		street([[148,125],[228,125]],6)
		street([[176,125],[176,151]],4)
		street([[199,125],[199,151]],4)
	for expansion in Plan.EXPANSION:
		var land := zone(expansion[0],expansion[1],expansion[2],expansion[3])
		paint(land,GARDEN)
	for site in sites.values():
		stroke(site.entry,site.street,3)
	stroke(sites.pier.entry,sites.pier.entry+Vector2i.DOWN*3,4)
	paint(Rect2i(fountain-Vector2i(3,3),Vector2i(7,7)),WALL)
	for site in sites.values():
		paint(site.box,WALL)
		paint(Rect2i(site.entry-Vector2i(1,1),Vector2i(3,1)),LANE)
	var threshold := plan.at(128,206)
	for dx in [-8,4]:
		var column := Rect2i(threshold+Vector2i(dx,0),Vector2i(4,5))
		pillars.append(column)
		paint(column,WALL)
	nav.region = Rect2i(Vector2i.ZERO,SIZE)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	nav.update()
	for y in SIZE.y:
		for x in SIZE.x:
			var p := Vector2i(x,y)
			var k := tile(p)
			if k<PLAZA or k==WALL: nav.set_point_solid(p)
			elif k==LANE: nav.set_point_weight_scale(p,1.15)
	for group in Plan.ROUTES:
		var path := PackedVector2Array()
		for i in range(1,group.size()):
			var segment := nav.get_point_path(sites[group[i-1]].entry,sites[group[i]].entry)
			if not path.is_empty(): segment.remove_at(0)
			path.append_array(segment)
		routes.append(path)
	# Block the southern trunk and find a bypass for a delivery from the gate.
	var barrier := Rect2i(plan.at(128,161)-Vector2i(4,0),Vector2i(9,1))
	nav.fill_solid_region(barrier,true)
	alternate = nav.get_point_path(gate,sites.market.entry)
	for x in range(barrier.position.x,barrier.end.x):
		var p := Vector2i(x,barrier.position.y)
		nav.set_point_solid(p,tile(p)<PLAZA or tile(p)==WALL)
	for id in sites:
		if id not in ["player","pier","depot"]:
			spots.append(sites[id].entry+Vector2i.DOWN*2)
