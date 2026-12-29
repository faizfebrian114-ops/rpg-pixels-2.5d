extends RefCounted
var body := Sprite2D.new()
var shadow: Sprite2D
var warning := Label.new()
var bar := ProgressBar.new()

func setup(m):
	m.add_child(body)
	body.texture = m.spec.atlas
	body.hframes = 6
	body.vframes = m.spec.atlas.get_height()/56
	shadow = VillageArt.cast(body)
	bar.show_percentage = false
	bar.size = Vector2(34,4)
	bar.position = Vector2(-17,-34 if m.spec.kind=="slime" else -45 if m.spec.kind=="wolf" else -61)
	bar.max_value = m.spec.hp
	for key in ["background","fill"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("301814") if key=="background" else Color("ee6846")
		bar.add_theme_stylebox_override(key,style)
	m.add_child(bar)
	warning.position = bar.position+Vector2(14,-22)
	warning.add_theme_constant_override("outline_size",5)
	m.add_child(warning)
	update(m)

# Each sequence spans its entire combat phase, even with non-default timings.
const ATTACKS = {
	"orc": [[6,12,13,13],[14,7],[7,15,15,0]],
	"archer": [[12,13,6,14],[15],[15,7,1]],
	"goblin": [[12,6,13],[7,14],[15,12,1]],
	"slime": [[2,6,6],[3,7],[5,2,0]]
}

func frame(m) -> int:
	if m.spec.kind in ["wolf","bone"]:
		var bone: bool = m.spec.kind=="bone"
		match m.state:
			m.State.DEATH: return 13+mini(2,int(m.age*6))
			m.State.HURT: return 12
			m.State.BLOCK: return 7
			m.State.WINDUP: return 6+mini(2,int(m.age*3/m.spec.timing.x)) if bone else 6
			m.State.ATTACK: return (9 if bone else 7)+mini(2,int(m.age*3/m.spec.timing.y))
			m.State.RECOVERY: return 11 if bone else (10 if m.age<0.2 else 11)
		return int(m.stride)%6 if m.velocity.length()>1 else int(m.age*2)%2
	var part := [m.State.WINDUP,m.State.ATTACK,m.State.RECOVERY].find(m.state)
	if part>=0:
		var seq: Array = ATTACKS[m.spec.kind][part]
		return seq[mini(seq.size()-1,int(m.age*seq.size()/m.spec.timing[part]))]
	match m.state:
		m.State.DEATH: return 9+mini(2,int(m.age*6))
		m.State.HURT: return 8
		m.State.PATROL,m.State.CHASE,m.State.RETREAT,m.State.REPOSITION,m.State.RETURN:
			if m.spec.kind=="slime": return 2+mini(3,int(m.motion.cycle/0.15))
			if m.velocity.length()>1: return 2+int(m.stride)%4
	return int(m.age*3)%2

func update(m):
	var dead: bool = m.state==m.State.DEATH
	var wind: bool = m.state==m.State.WINDUP
	bar.visible = not dead
	bar.value = m.stats.hp
	warning.visible = wind or m.state in [m.State.ALERT,m.State.BLOCK]
	warning.text = "!" if wind else "◆" if m.state==m.State.BLOCK else "?"
	warning.modulate = Color.ORANGE if wind else Color.SKY_BLUE
	body.frame = frame(m)
	body.position.y = -28-m.motion.lift
	if m.state==m.State.ATTACK and m.spec.kind=="wolf": body.position.y -= 9*sin(PI*m.age/m.spec.timing.y)
	body.modulate = Color(1.55,0.87,0.62) if wind else Color(2,1.7,1.4) if m.state==m.State.HURT else Color.WHITE
	body.flip_h = m.face.x<0
	shadow.flip_h = body.flip_h
	shadow.frame = body.frame
	shadow.position = Vector2(13,-7)
	shadow.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),shadow.position)
