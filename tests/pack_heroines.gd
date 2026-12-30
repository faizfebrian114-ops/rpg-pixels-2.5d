extends SceneTree
# Build fixed-footprint 40x48 frames from the dedicated pixel art sources.
const NAMES = ["elysia","scarlett","selene"]
const HEIGHTS = [39,42,44]

func extract(src:Image, id:int, col:int, row:int, actions:bool) -> Image:
	var columns := 4 if actions else 5
	var x := roundi(src.get_width()*float(col)/columns)
	var y := roundi(src.get_height()*float(row)/4)
	var cell := src.get_region(Rect2i(x,y,src.get_width()/columns,src.get_height()/4))
	for j in cell.get_height():
		for i in cell.get_width():
			if cell.get_pixel(i,j).a < 0.56:
				cell.set_pixel(i,j,Color.TRANSPARENT)
	var rect := cell.get_used_rect()
	var sprite := cell.get_region(rect)
	var height:int = HEIGHTS[id]
	if actions and row == 1 and col == 2:
		height -= 2
	if not actions and row == 2:
		height -= 1
	var width := roundi(height*rect.size.x/float(rect.size.y))
	assert(width<39 and width>10)
	sprite.resize(width,height,Image.INTERPOLATE_LANCZOS)
	var result := Image.create_empty(40,48,false,Image.FORMAT_RGBA8)
	var center := width/2
	if actions:
		center = roundi((cell.get_width()/2.0-rect.position.x)*width/rect.size.x)
	for j in height:
		for i in width:
			var c := sprite.get_pixel(i,j)
			if c.a > 0.44:
				c.a = 1
				for component in 3:
					c[component] = clampf((c[component]-0.44)*1.14+0.44,0,1)
				result.set_pixel(20-center+i,47-height+j,c)
	if not actions and id==0 and col==1:
		result.flip_x()
	return result

func _initialize():
	for id in 3:
		var path := "res://docs/m83/source/" + str(NAMES[id])
		var sheet := Image.create_empty(320,384,false,Image.FORMAT_RGBA8)
		var walk := Image.load_from_file(path+".png")
		var poses := Image.load_from_file(path+"_actions.png")
		for d in 8:
			var col := mini(d,8-d)
			for row in 4:
				var cell := extract(walk,id,col,row,false)
				if d>4:
					cell.flip_x()
				sheet.blit_rect(cell,Rect2i(0,0,40,48),Vector2i(d*40,[0,2,3,4][row]*48))
				if row==0:
					# Breathe at shoulder height, keeping boots planted.
					var rest := cell.duplicate() as Image
					rest.fill_rect(Rect2i(0,0,40,27),Color.TRANSPARENT)
					rest.blit_rect(cell,Rect2i(0,0,40,26),Vector2i(0,1))
					sheet.blit_rect(rest,Rect2i(0,0,40,48),Vector2i(d*40,48))
					sheet.blit_rect(cell,Rect2i(0,0,40,48),Vector2i(d*40,240))
		for k in 16:
			var pose := extract(poses,id,k%4,k/4,true)
			sheet.blit_rect(pose,Rect2i(0,0,40,48),Vector2i(k%8*40,(6+k/8)*48))
		assert(sheet.save_png("res://heroines/art/"+str(NAMES[id])+".png")==OK)
	quit()
