extends RefCounted

static func try_attack(m) -> bool:
	if m.cool>0 or m.world.gap>0 or not m.weapon.clear_line(m.world.hero.position): return false
	m.face = m.position.direction_to(m.world.hero.position)
	m.world.gap = m.spec.spacing
	m.cool = m.spec.cooldown
	m.enter(m.State.WINDUP)
	return true

static func step(m):
	var t: Vector3 = m.spec.timing
	if m.state==m.State.WINDUP and m.age>=t.x:
		m.enter(m.State.ATTACK)
		m.weapon.begin()
		m.world.fx.sound("swing")
		if m.spec.kind=="archer" and m.weapon.clear_line(m.world.hero.position):
			m.world.shoot(m)
	if m.state==m.State.ATTACK:
		if m.age>=t.y:
			m.enter(m.State.RECOVERY)
		elif m.spec.kind!="archer":
			m.velocity = m.face*m.spec.drive
			m.weapon.sample(m.face,m.spec.reach,m.spec.damage)
	elif m.state==m.State.RECOVERY and m.age>=t.z:
		m.enter(m.State.RETREAT if m.spec.kind=="goblin" else m.State.CHASE)
