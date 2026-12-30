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

# A new front-facing strip. The original sheets supply the other directions.
func work_pose(source:Image,id:int,step:int) -> Image:
	var top = [0,392,802,1254]
	var left = [0,260,491,741,989,1254]
	var src = source.get_region(Rect2i(left[step],top[id],left[step+1]-left[step],top[id+1]-top[id]))
	for y in src.get_height():
		for x in src.get_width():
			if src.get_pixel(x,y).a<0.55: src.set_pixel(x,y,Color.TRANSPARENT)
	var bounds = src.get_used_rect()
	var sprite = src.get_region(bounds)
	var h = HEIGHTS[id]
	if id==0: h -= [0,0,0,1,3][step]
	if id==1 and step==4: h+=2
	var w = roundi(h*float(bounds.size.x)/bounds.size.y)
	var foot = [[144,386,625,868,1107],[137,379,618,858,1105],[146,391,634,879,1125]][id][step]
	var anchor = roundi(float(foot-left[step]-bounds.position.x)*w/bounds.size.x)
	var crisp:Image = sprite.duplicate()
	crisp.resize(w,h,Image.INTERPOLATE_NEAREST)
	sprite.resize(w,h,Image.INTERPOLATE_LANCZOS)
	for y in h:
		for x in w:
			var sample = crisp.get_pixel(x,y)
			if sample.a>0.8: sprite.set_pixel(x,y,sprite.get_pixel(x,y).lerp(sample,0.42))
	var frame = Image.create_empty(40,48,false,Image.FORMAT_RGBA8)
	frame.blit_rect(sprite,Rect2i(0,0,w,h),Vector2i(20-anchor,47-h))
	return frame

func details(frame:Image,id:int,closed:bool):
	# Pixel accents at the final resolution, aligned to each front pose.
	var eye_y = [14,11,11][id]
	var nose_x = 19
	for dx in [-1,1]:
		frame.set_pixel(nose_x+dx,eye_y,Color("422237") if closed else [Color("367cbf"),Color("d26d26"),Color("b74bcd")][id])
		frame.set_pixel(nose_x+2*dx,eye_y,Color("512638"))
		frame.set_pixel(nose_x+dx,eye_y+1,Color("edac90") if closed else Color("f6c6ac"))
	frame.set_pixel(nose_x,eye_y+2,Color("a44f54"))
	match id:
		0:
			frame.set_pixel(24,12,Color("ffe593"))
			frame.set_pixel(20,18,Color("386aae"))
			frame.set_pixel(22,29,Color("327bda"))
			frame.set_pixel(22,28,Color("a6eaff"))
		1:
			for j in 3:
				frame.set_pixel(13+j,15+j,Color("ffda76"))
				frame.set_pixel(12+j,16+j,Color("7e4629"))
			frame.set_pixel(20,25,Color("ffce61"))
		2:
			frame.set_pixel(22,8,Color("fff29e"))
			frame.set_pixel(23,9,Color("ffd06d"))
			frame.set_pixel(24,8,Color("ffc664"))
			frame.set_pixel(16,25,Color("e07fff"))
			frame.set_pixel(19,16,Color("d65cf9"))

func finish(frame:Image,id:int):
	# Keep dark outlines and separate the cool hems from warm metal highlights.
	for y in 48:
		for x in 40:
			var c = frame.get_pixel(x,y)
			if c.a<0.43:
				frame.set_pixel(x,y,Color.TRANSPARENT)
				continue
			c.a = 1
			var v = c.get_luminance()
			var saturation = [1.27,1.12,1.19][id]
			for k in 3:
				c[k] = clampf((v+(c[k]-v)*saturation-0.43)*1.11+0.45,0.04,1.0)
			if c.b>c.r and id==0: c.b = minf(1,c.b*1.22)
			frame.set_pixel(x,y,c)

func passing_leg(cell:Image,d:int) -> Image:
	# Second passing pose: swap the weight-bearing leg, shade the far boot.
	var pose = cell.duplicate() as Image
	for y in range(29,47):
		for x in range(40):
			var c = cell.get_pixel(x,y)
			if d%4==0:
				c = cell.get_pixel(39-x,y)
			elif y>=34:
				var sign_x = 1 if d<4 else -1
				var front = (x-20)*sign_x>0
				var lift = 2 if front else 0
				var shift = roundi((y-33)/6.0)*sign_x
				c = cell.get_pixel(clampi(x+shift,0,39),mini(47,y+lift))
				if front: c = c.darkened(0.24)
			pose.set_pixel(x,y,c)
	return pose

func _initialize():
	var work = Image.load_from_file("res://docs/m81/sprites/work.png")
	for id in 3:
		var path := "res://docs/m83/source/" + str(NAMES[id])
		var sheet := Image.create_empty(320,432,false,Image.FORMAT_RGBA8)
		var walk := Image.load_from_file(path+".png")
		var poses := Image.load_from_file(path+"_actions.png")
		var cells := []
		for i in 69: cells.append(null)
		for d in 8:
			for row in 4:
				var cell := extract(walk,id,mini(d,8-d),row,false)
				if d>4: cell.flip_x()
				if d==0 and row==0: cell = work_pose(work,id,0)
				cells[[0,16,24,32][row]+d] = cell
				if row==2: cells[40+d] = passing_leg(cell,d)
				if row==0 and d>0:
					var rest := cell.duplicate() as Image
					rest.fill_rect(Rect2i(0,0,40,26),Color.TRANSPARENT)
					rest.blit_rect(cell,Rect2i(0,0,40,25),Vector2i(0,1))
					cells[8+d] = rest
		for k in 16: cells[48+k] = extract(poses,id,k%4,k/4,true)
		for k in 4:
			cells[64+k] = work_pose(work,id,k+1)
		cells[68] = cells[0].duplicate()
		for k in 69:
			if k==8:
				var resting = cells[0].duplicate()
				resting.fill_rect(Rect2i(0,0,40,26),Color.TRANSPARENT)
				resting.blit_rect(cells[0],Rect2i(0,0,40,25),Vector2i(0,1))
				cells[k] = resting
			else:
				finish(cells[k],id)
				if k in [0,68]: details(cells[k],id,k==68)
			sheet.blit_rect(cells[k],Rect2i(0,0,40,48),Vector2i(k%8*40,k/8*48))
		assert(sheet.save_png("res://heroines/art/"+str(NAMES[id])+".png")==OK)
	quit()
