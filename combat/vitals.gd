extends RefCounted

signal changed
const B = preload("res://combat/balance.gd")
var hp: int
var maximum: int
var max_sp := B.MAX_SP
var stamina := B.MAX_SP
var delay := 0.0
var exhausted := false

func _init(amount: int):
	maximum = amount
	hp = amount

func adjust(amount: int):
	hp = clampi(hp+amount,0,maximum)
	changed.emit()

func spend(amount: float) -> bool:
	if exhausted or stamina < amount:
		return false
	stamina -= amount
	delay = 0.55
	exhausted = stamina < 1
	changed.emit()
	return true

func regenerate(dt: float, multiplier:=1.0):
	delay -= dt
	if delay<=0 and stamina<max_sp:
		stamina = minf(max_sp,stamina+B.REGEN*dt*multiplier)
		if stamina>=25: exhausted = false
		changed.emit()
