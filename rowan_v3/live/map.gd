extends "res://overworld/chart.gd"

func _draw():
	if world.hero.position.x>=0:
		super()
		label(Vector2(34,103),"← Rowan V3",Color.WHITE)
		return
	draw_rect(Rect2(0,0,640,384),Color("101914fb"))
	var g = world.get_node("Depth/Rowan/Terrain").grid
	var start = Vector2(14,26)
	const S = 1.47
	for y in 224:
		var x := 0
		while x<256:
			var first := x
			var k:int = g.tile(Vector2i(x,y))
			x+=1
			while x<256 and g.tile(Vector2i(x,y))==k: x+=1
			draw_rect(Rect2(start+Vector2(first,y)*S,Vector2(x-first,1)*S),Color(g.COLORS[k]))
	var i := 0
	for item in g.sites.values():
		i+=1
		if i>21: break
		var p = start+Vector2(item.box.get_center())*S
		label(p-Vector2(5,-4),str(i),Color.WHITE,10)
		label(Vector2(404,39+i*14),"%02d   %s"%[i,item.title],Color("f3c6d5") if i<=6 else GOLD,11)
	var pin = start+(world.hero.position/32+Vector2(256,0))*S
	draw_circle(pin,5,Color.BLACK)
	draw_circle(pin,3,Color.CYAN)
	label(Vector2(404,32),"ROWAN   /   UTARA ↑",GOLD,16)
	label(Vector2(404,359),"M   Tutup    •    Timur → hutan",Color.WHITE,11)
