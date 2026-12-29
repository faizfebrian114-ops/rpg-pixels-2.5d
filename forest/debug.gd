extends Node2D
func _draw():
	var w = get_parent()
	for slot in w.spawner.slots:
		draw_circle(slot.home,slot.zone.radius,Color.GOLD,false,1)
	for m in w.foes:
		if not m.is_physics_processing(): continue
		draw_circle(m.position,m.spec.aggro,Color(1,0.5,0.1,0.55),false,1)
		draw_circle(m.position,m.spec.detection,Color(1,1,0.8,0.45),false,1)
		if m.motion.path.size()>1: draw_polyline(m.motion.path,Color.AQUA,2)
		draw_string(ThemeDB.fallback_font,m.position+Vector2(-30,19),m.State.keys()[m.state],HORIZONTAL_ALIGNMENT_LEFT,-1,11)
		if m.state in [m.State.WINDUP,m.State.ATTACK]:
			if m.spec.kind=="archer":
				draw_line(m.position,m.position+m.face*m.spec.reach,Color.RED,1)
			else:
				draw_arc(m.position,m.spec.reach,m.face.angle()-acos(0.32),m.face.angle()+acos(0.32),24,Color.RED,2)
