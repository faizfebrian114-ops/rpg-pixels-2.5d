extends SceneTree

const OUT = "res://docs/m82/"
var preview

func _initialize():
	preview = preload("res://PortraitPreview.tscn").instantiate()
	root.add_child.call_deferred(preview)
	run.call_deferred()

func rendered(count:int):
	for i in count:
		await RenderingServer.frame_post_draw

func run():
	await rendered(3)
	if "--film" in OS.get_cmdline_user_args():
		for i in 27:
			if i > 0:
				preview.select(i)
			for tick in 48:
				await rendered(1)
				var path := "user://portrait_%04d.jpg" % (48 * i + tick)
				assert(root.get_texture().get_image().save_jpg(path,0.98)==OK)
		quit()
		return
	preview._action("motion")
	var grid := Image.create_empty(2160,720,false,Image.FORMAT_RGB8)
	for size in [Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(1280,720)]:
		root.size = size
		await rendered(6)
		var img := root.get_texture().get_image()
		print("Viewport ",img.get_size())
		assert(img.get_size()==size)
		assert(img.save_png("user://rowan%d.png"%size.x)==OK)
	for i in 27:
		preview.select(i)
		await rendered(2)
		var p = preview.portrait
		assert(p.actor == i/9 and p.emotion == i%9)
		assert(p.position == Vector2.ZERO and p.ink.get_shader_parameter("blink")==0.0)
		var img := root.get_texture().get_image()
		img.convert(Image.FORMAT_RGB8)
		var y := int(p.BRIDGE[i/9].y * 0.72) - 90
		grid.blit_rect(img,Rect2i(520,y,240,240),Vector2i(240*(i%9),240*(i/9)))
		if i%9==0:
			assert(img.save_png(OUT+p.IDS[i/9]+".png")==OK)
		var font := ThemeDB.fallback_font
		assert(font.get_string_size(preview.LINES[i/9][i%9],HORIZONTAL_ALIGNMENT_LEFT,-1,23).x < 1050)
	assert(grid.save_png(OUT+"expressions27.png")==OK)
	preview._action("next")
	assert(preview.index==0)
	preview._action("motion")
	preview.portrait.age=1.34
	preview.portrait._process(0)
	assert(preview.portrait.ink.get_shader_parameter("blink")>0.99)
	preview._action("hide")
	assert(not preview.hud.visible)
	preview._action("auto")
	preview._process(4)
	assert(preview.index==1)
	print("PASS 27 expressions, widths, wrap, static mode, blink, hide, auto")
	quit()
