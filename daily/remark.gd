extends Node2D

var line:String
var speaker:String
var accent:Color

func _ready():
	z_index=12
	position=Vector2(0,-56)
	# Keep the lettering inside the game viewport.
	set_process(true)

func _process(_delta):
	var pos=get_parent().get_global_transform_with_canvas().origin
	position.x=clampf(pos.x,121,519)-pos.x
	position.y=48 if pos.y<140 else -56

func _draw():
	var font=ThemeDB.fallback_font
	var width=clampf(font.get_string_size(line,0,-1,11).x+22,102,234)
	var box=Rect2(-width/2,-39,width,37)
	draw_rect(box,Color("17181df5"))
	draw_rect(box,accent,false,1)
	draw_string(font,box.position+Vector2(9,14),speaker,0,width-16,11,accent)
	draw_string(font,box.position+Vector2(9,29),line,0,width-16,11,Color("fff2d5"))
	draw_colored_polygon(PackedVector2Array([Vector2(-4,-2),Vector2(4,-2),Vector2(0,3)]),accent)

func say(who:String,words:String,color:Color):
	speaker=who
	line=words
	accent=color
	queue_redraw()
