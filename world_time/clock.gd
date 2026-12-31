extends Node

signal minute_changed(day:int, minute:int)
signal day_changed(day:int)
signal phase_changed(index:int)
signal skipped(minutes:float)

const Calendar = preload("calendar.gd")
const DAY = 1440
@export var calendar:Calendar = preload("rowan.tres")
var elapsed_minutes := 0.0
var day:int:
	get: return 1+floori(elapsed_minutes/DAY)
var minute:int:
	get: return floori(elapsed_minutes)%DAY
var phase:int:
	get: return calendar.phase(minute)

func _ready():
	process_mode = Node.PROCESS_MODE_PAUSABLE
	restore({})

func _process(delta):
	advance(delta*24.0/calendar.real_minutes_per_day)

func advance(amount:float):
	if amount<=0 or not is_finite(amount): return
	var previous := floori(elapsed_minutes)
	elapsed_minutes += amount
	if floori(elapsed_minutes)==previous: return
	if previous/DAY!=day-1: day_changed.emit(day)
	if calendar.phase(previous%DAY)!=phase: phase_changed.emit(phase)
	minute_changed.emit(day,minute)

func jump(amount:float):
	if amount<=0 or not is_finite(amount): return
	advance(amount)
	skipped.emit(amount)

func until_morning() -> float:
	var target := calendar.starts[0]-fmod(elapsed_minutes,DAY)
	return target if target>0 else target+DAY

func time_text(total:float) -> String:
	var m := floori(total)%DAY
	return "%02d:%02d"%[m/60,m%60]

func weekday(total:float) -> String:
	return calendar.weekdays[floori(total/DAY)%calendar.weekdays.size()]

func capture() -> Dictionary:
	return {"version":1,"minutes":elapsed_minutes}

static func valid(data) -> bool:
	if not data is Dictionary or data.get("version")!=1: return false
	var n = data.get("minutes")
	return (n is float or n is int) and is_finite(n) and n>=0 and n<1.0e12

func restore(data:Dictionary):
	elapsed_minutes = float(data.minutes) if valid(data) else float(calendar.start_minute)
	minute_changed.emit(day,minute)
