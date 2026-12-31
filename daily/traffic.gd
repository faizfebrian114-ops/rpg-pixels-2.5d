extends RefCounted
# One reservation per doorway, discarded on reassignment or load.
func cancel(r):
	yielding.erase(r)
	cooldown.erase(r.id)
	for door in passage.keys():
		if passage[door]==r: passage.erase(door)

const SPACE=21.0
const LOOK=88.0
var passage={}
var cooldown={}
var yielding={}
var waits:=0
var detours:=0

func free_passages():
	for door in passage.keys():
		var owner=passage[door]
		if owner.tier==2 or not owner.walking or owner.actor.global_position.distance_to(door.global_position)>52:
			passage.erase(door)

func next_direction(r)->Vector2:
	for p in r.path:
		if r.actor.global_position.distance_to(p)>=1:
			return r.actor.global_position.direction_to(p)
	return Vector2.ZERO

func reserve(sim,r,p:Vector2,heading:Vector2)->bool:
	var key=sim.routes.cell(p)
	for offset in range(-3,4):
		var door=sim.doors.get(key+Vector2i(0,offset))
		if not door: door=sim.doors.get(key+Vector2i(1,offset))
		if not door: door=sim.doors.get(key+Vector2i(-1,offset))
		if not door: continue
		var d:Vector2=door.global_position-p
		if d.dot(heading)<=0 or d.length()>51 or absf(heading.y)<0.5: continue
		if not passage.has(door): passage[door]=r
		if passage[door]!=r:
			var owner=passage[door]
			var side:float=owner.actor.global_position.y-door.global_position.y
			if side*d.y>0 and next_direction(owner).y*heading.y<0:
				# Give an outgoing resident priority while the entrant is still outside.
				var waiting=r
				if side>35:
					passage[door]=r
					waiting=owner
				for x in [32,-32]:
					var bay=door.global_position+Vector2(x,48 if waiting.actor.global_position.y>door.global_position.y else -48)
					var cell=sim.routes.cell(bay)
					if sim.routes.grid.is_point_solid(cell): continue
					var path=sim.routes.path(waiting.actor.global_position,bay)
					if path.is_empty(): continue
					yielding[waiting]=[door,bay]
					waiting.path=path
					break
			waits+=1
			return false
	return true

func pass_around(sim,r,obstacle:Vector2):
	if cooldown.get(r.id,0)>0: return
	cooldown[r.id]=1.5
	# Leave room for a lateral first step when the two actors are already close.
	var start:Vector2=r.actor.global_position
	if start.distance_to(obstacle)<30:
		obstacle=start+start.direction_to(obstacle)*32
	var obstacles=[obstacle]
	for other in sim.active:
		if other!=r and not other.walking and other.actor.global_position.distance_to(start)<96 and other.actor.global_position.distance_to(obstacle)>24:
			obstacles.append(other.actor.global_position)
	var hero=sim.world.hero.global_position
	if start.distance_to(hero)<96 and hero.distance_to(obstacle)>24: obstacles.append(hero)
	var route=sim.routes.path(start,r.goal,obstacles)
	if route.size()<2: return
	# Avoid reversing to the centre of the current grid square.
	if route[0].distance_to(r.actor.global_position)<8.1: route.remove_at(0)
	r.path=route
	detours+=1

func permit(sim,r,others,dt:float)->bool:
	cooldown[r.id]=maxf(0,cooldown.get(r.id,0)-dt)
	var p:Vector2=r.actor.global_position
	if yielding.has(r):
		var ticket=yielding[r]
		if not passage.has(ticket[0]) or passage[ticket[0]]==r:
			yielding.erase(r)
			r.travel(sim)
			return false
		if p.distance_to(ticket[1])<1:
			waits+=1
			return false
		return true
	var heading=next_direction(r)
	if heading==Vector2.ZERO: return true
	if not reserve(sim,r,p,heading): return false
	var hero:Vector2=sim.world.hero.global_position
	if (hero-p).dot(heading)>0 and p.distance_to(hero)<64 and absf((hero-p).cross(heading))<SPACE:
		pass_around(sim,r,hero)
	for other in others:
		if other==r: continue
		var q:Vector2=other.actor.global_position
		var delta=q-p
		if delta.length()>LOOK or delta.dot(heading)<=0: continue
		var facing=next_direction(other)
		if absf(delta.cross(heading))<SPACE:
			if not other.walking: pass_around(sim,r,q)
			elif r.slot<other.slot and facing.dot(heading)<-0.8:
				pass_around(sim,r,(p+q)*0.5)
		var predicted=p.move_toward(p+next_direction(r)*16,dt*55)
		if predicted.distance_to(q)<minf(SPACE,delta.length()):
			if r.slot<other.slot and facing.dot(delta)<0 and not passage.values().has(r):
				pass_around(sim,r,q)
			waits+=1
			return false
	return true
