extends StaticBody2D

func block(box:Rect2):
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = box.size
	col.position = box.get_center()
	col.shape = shape
	add_child(col)

func install(site:Dictionary):
	position = Vector2(site.entry)*32
	var left := float(site.box.position.x-site.entry.x)*32
	var right:float = left+site.box.size.x*32
	var height:float = site.box.size.y*32.0
	block(Rect2(left,-height,right-left,height-32))
	block(Rect2(left,-32,-32-left,32))
	block(Rect2(64,-32,right-64,32))
	queue_redraw()

func _draw():
	for col in get_children():
		var r := Rect2(col.position-col.shape.size/2,col.shape.size)
		draw_rect(r,Color("162630"))
		draw_rect(r.grow(-3),Color("c4c0b4"))
		draw_rect(Rect2(r.position+Vector2(3,3),Vector2(r.size.x-6,5)),Color("fff2cf"))
	draw_rect(Rect2(-32,-32,96,32),Color("73543b"))
	draw_rect(Rect2(-32,-4,96,4),Color("ffce70"))
