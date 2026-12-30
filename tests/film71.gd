extends SceneTree

func _initialize():
	change_scene_to_file("res://CryptReview.tscn")
	await scene_changed
	var p = current_scene
	var portal_mode = "--portal" in OS.get_cmdline_user_args()
	p.select(4 if portal_mode else 3)
	p.hint.add_theme_font_size_override("font_size",13)
	p.king.running = false
	p.king.cycle = false
	p.set_process(false)
	for zoom in [false,true]:
		p.zoomed = zoom
		p.focus()
		var speed = .25 if zoom else 1.
		if portal_mode:
			p.portal.speed = speed
			p.portal.activate(false)
			for i in (300 if zoom else 210):
				if i==45: p.portal.activate(true)
				p._process(1./30)
				p.hint.text = "Portal Rowan     ·     %s     ·     %s×"%["Aktif" if p.portal.active else "Dormant",speed]
				await process_frame
		else:
			p.king.effects = not zoom
			p.stage.effects = not zoom
			for j in p.king.CLIPS.size():
				p.king.select(j)
				var hz = (6. if j in [0,3] else 9. if j==4 else 10.)*speed
				for i in ceili(p.king.CLIPS.values()[j].size()*30./hz):
					p.king.cursor = i*hz/30.
					p._process(1./30)
					p.hint.text = "%02d    %s     ·     %s×     ·     FX %s"%[j+1,p.king.CLIPS.keys()[j],speed,"OFF" if zoom else "ON"]
					await process_frame
	p.score.stop()
	p.audio.stop()
	p.portal.audio.stop()
	for i in 12: await process_frame
	quit()
