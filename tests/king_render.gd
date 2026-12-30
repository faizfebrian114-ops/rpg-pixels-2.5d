extends SceneTree
func _initialize():
	change_scene_to_file("res://FallenKingPreview.tscn")
	await process_frame
	await process_frame
	var p = current_scene
	p.auto = false
	for speed in [1.0,0.25]:
		p.speed = speed
		p.king.effects = speed==1
		for j in 10:
			p.select(j)
			var prior = -1
			var seen = {}
			for i in 400:
				await process_frame
				if prior>p.king.step: break
				prior = p.king.step
				seen[prior] = true
				if speed==1 and prior==1 and j==0 and seen.size()==2:
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://docs/m7/King.png")
			print(j," ",speed," ",seen.size())
			assert(seen.size()==p.king.CLIPS.values()[j].size())
	quit()
