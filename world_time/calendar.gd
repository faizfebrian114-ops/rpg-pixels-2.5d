extends Resource

@export_range(0.1,240,0.1,"or_greater") var real_minutes_per_day := 48.0
@export_range(0,1439) var start_minute := 480
@export var weekdays := PackedStringArray(["Senin","Selasa","Rabu","Kamis","Jumat","Sabtu","Minggu"])
@export var phases := PackedStringArray(["Pagi","Siang","Sore","Malam"])
@export var starts := PackedInt32Array([360,600,960,1140])
@export var light_curve:Gradient

func phase(minute:int) -> int:
	for i in range(starts.size()-1,-1,-1):
		if minute>=starts[i]: return i
	return starts.size()-1
