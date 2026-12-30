extends SceneTree

const OUT = "res://docs/m81/sprites/"
const RECT = Rect2i(0,0,40,48)

func tile(sheet:Image,k:int):
	return sheet.get_region(Rect2i(k%8*40,k/8*48,40,48))

func _initialize():
	var poses = Image.create_empty(280,144,false,Image.FORMAT_RGBA8)
	var steps = Image.create_empty(320,576,false,Image.FORMAT_RGBA8)
	poses.fill(Color("202032"))
	steps.fill(Color("202032"))
	for i in 3:
		var id = ["elysia","scarlett","selene"][i]
		var old = Image.load_from_file(OUT+"before/"+id+".png")
		var sheet = load("res://heroines/art/"+id+".png").get_image()
		poses.blend_rect(old,RECT,Vector2i(0,i*48))
		var col = 1
		for k in [0,68,64,65,66,67]:
			poses.blend_rect(tile(sheet,k),RECT,Vector2i(40*col,i*48))
			col+=1
		for d in 8:
			var legs = []
			for f in 4:
				var pose:Image = tile(sheet,16+f*8+d)
				var lower = pose.get_region(Rect2i(0,31,40,17)).get_data()
				assert(not legs.has(lower))
				legs.append(lower)
				steps.blend_rect(pose,RECT,Vector2i(d*40,(i*4+f)*48))
		print(id," 8 directions x 4 distinct lower-body frames")
	poses.resize(1400,720,Image.INTERPOLATE_NEAREST)
	steps.resize(960,1728,Image.INTERPOLATE_NEAREST)
	assert(poses.save_png(OUT+"poses.png")==OK)
	assert(steps.save_png(OUT+"steps.png")==OK)
	quit()
