extends Node2D
var zone
var marker := Vector2i.ZERO
func _draw():
	draw_rect(Rect2(0,0,640,384),Color("080b12ed"))
	var origin = Vector2(157,31)
	for t in zone.layout.tiles:
		draw_rect(Rect2(origin+Vector2(t*3),Vector2(3,3)),Color("525664"))
	for name_key in zone.layout.ROOMS:
		var p = origin+Vector2(zone.layout.ROOMS[name_key].get_center()*3)
		draw_string_outline(ThemeDB.fallback_font,p-Vector2(53,0),name_key,HORIZONTAL_ALIGNMENT_CENTER,106,11,4,Color.BLACK)
		draw_string(ThemeDB.fallback_font,p-Vector2(53,0),name_key,HORIZONTAL_ALIGNMENT_CENTER,106,11,Color("ffe2ac"))
	for id in zone.gates:
		draw_circle(origin+Vector2(zone.tile(zone.gates[id].position)*3),4,Color("ff8062"))
	draw_circle(origin+Vector2(marker*3),4,Color("71ffe5"))
	draw_string(ThemeDB.fallback_font,Vector2(0,21),"CRYPT OF THE FALLEN KING",HORIZONTAL_ALIGNMENT_CENTER,640,15,Color("edc488"))
	draw_string(ThemeDB.fallback_font,Vector2(0,370),"M   Kembali      ·      Merah   Gerbang      ·      Toska   Pemain",HORIZONTAL_ALIGNMENT_CENTER,640,12)
