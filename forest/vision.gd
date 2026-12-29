extends RefCounted

static func sees(m, radius: float) -> bool:
	var p: Vector2 = m.world.hero.position
	return m.world.hero.stats.hp>0 and not m.world.safe(p) and m.position.distance_to(p)<=radius and m.weapon.clear_line(p)

static func lost(m) -> bool:
	var h = m.world.hero
	return h.stats.hp==0 or m.world.safe(h.position) or m.home.distance_to(h.position)>m.spec.leash or m.position.distance_to(h.position)>m.spec.aggro or m.home.distance_to(m.position)>m.spec.leash

static func alert(m):
	m.enter(m.State.ALERT)
	for ally in m.world.foes:
		if ally!=m and ally.pack==m.pack and ally.state in [m.State.IDLE,m.State.PATROL] and m.position.distance_to(ally.position)<m.spec.awareness and m.weapon.clear_line(ally.position):
			ally.enter(m.State.ALERT)
