extends RefCounted
var path := PackedVector2Array()
var refresh := 0.0
var cycle := 0.0
var lift := 0.0

func go(m, goal: Vector2, factor: float, dt: float):
	refresh -= dt
	if refresh<=0:
		path = m.world.nav.get_point_path(m.world.nearest(m.position),m.world.nearest(goal))
		refresh = 0.19
	while path.size()>1 and m.position.distance_to(path[0])<12: path.remove_at(0)
	var heading: Vector2 = m.position.direction_to(path[0] if path.size()>0 else goal)
	var repel := Vector2.ZERO
	for other in m.world.foes:
		if other==m or not other.stats.hp: continue
		var d: Vector2 = m.position-other.position
		if d.length()<35: repel += d.normalized()*(35-d.length())/15
	m.face = (heading+repel).normalized()
	if m.spec.kind=="slime":
		cycle = fposmod(cycle+dt,0.60)
		var arc := maxf(0,sin((cycle-0.12)*PI/0.48))
		lift = arc*9
		factor *= arc*2
	m.velocity = m.face*m.spec.speed*factor

func flank(m, retreat: bool, dt: float):
	var radial: Vector2 = m.world.hero.position.direction_to(m.position)
	var dest: Vector2 = m.position+radial.orthogonal()*m.side*56+radial*(82 if retreat else -12)
	go(m,dest,0.88,dt)
