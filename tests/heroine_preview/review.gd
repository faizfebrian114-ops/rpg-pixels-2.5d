extends SceneTree
const Moment=preload("moments.gd")
const COLORS={"elysia":"ffda89","scarlett":"ff9c79","selene":"ddb1ff"}
const CHAPTERS=[
	[480,"scarlett","Markas Penjaga","Patroli timur terlambat lagi. Mana catatan rutenya?","Tinta di bagian jembatan ini luntur…",3],
	[600,"selene","Toko Alkemis","Kapten minta tinta tahan hujan. Dua tetes saja.","Tiga tetes… kalau dia suka peta yang bersinar.",5],
	[720,"lunch","Alun-alun","","",0],
	[810,"elysia","Gereja Rowan","Ada catatan kecil di sela buku doaku.","“Kami sudah pulang.” Syukurlah… lengkap semua.",4]
]
const TABLE=[
	["scarlett","Selene, petaku menyala di dalam tas.",5],
	["selene","Ah. Rupanya dua tetes sudah cukup.",2],
	["elysia","Jadi… semua penjaga sudah kembali?",0],
	["scarlett","Semua. Bahkan dari jauh mereka bisa melihatku.",2]
]
var world
var camera=Camera2D.new()
var layer=CanvasLayer.new()
var place=Label.new()
var nameplate=Label.new()
var line=Label.new()
var border=StyleBoxFlat.new()
var render=DisplayServer.get_name()!="headless"
var errors:=0
var cast={}

func check(ok,tag):
	if not ok:
		print("FAIL ",tag)
		errors+=1

func panel():
	layer.layer=90
	world.add_child(layer)
	var card=Panel.new()
	card.position=Vector2(34,297)
	card.size=Vector2(572,73)
	border.bg_color=Color("16161ff5")
	border.border_color=Color("87694b")
	border.set_border_width_all(1)
	border.set_corner_radius_all(5)
	card.add_theme_stylebox_override("panel",border)
	layer.add_child(card)
	for label in [place,nameplate,line]:
		card.add_child(label)
		label.add_theme_font_size_override("font_size",16 if label==line else 14)
		label.position=Vector2(18,10)
	place.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	place.size.x=536
	place.modulate=Color("d0c5b4")
	line.position.y=36
	line.modulate=Color("fff3db")

func say(id,text):
	nameplate.text=id.capitalize()
	nameplate.modulate=Color(COLORS[id])
	line.text=text
	check(line.get_theme_font("font").get_string_size(text,0,-1,16).x<536,"text fit")

func _initialize():
	change_scene_to_file("res://RowanV3.tscn")
	await scene_changed
	for i in 5: await process_frame
	world=current_scene
	world.clock.set_process(false)
	world.weather.begin("clear",950)
	world.add_child(camera)
	camera.make_current()
	for child in world.get_node("UI").get_children():
		if child is CanvasItem: child.hide()
	world.get_node("Focus").hide()
	panel()
	for id in COLORS:
		var m=Moment.new()
		m.bind(world.life.people["heroine_"+id])
		cast[id]=m
	for chapter in CHAPTERS:
		await play(chapter)
	print("Failures ",errors)
	world.queue_free()
	for i in 4: await process_frame
	quit(errors)

func play(c):
	var id=c[1]
	var group=id=="lunch"
	layer.hide()
	world.clock.jump(c[0]-world.clock.elapsed_minutes)
	world.life.refresh(true)
	# The preview supplies its own table dialogue instead of the random lunch.
	world.life.social.stop()
	world.life.social.last_check=c[0]
	var m=cast.elysia if group else cast[id]
	var actor=m.resident.actor
	var focus=actor.global_position
	if group: focus+=Vector2(32,0)
	world.hero.position=focus+Vector2(76,34)
	camera.zoom=Vector2(3,3)
	camera.position=focus+Vector2(12,-9)
	world.life.rebuild_active()
	place.text=world.clock.time_text(c[0])+"   ·   "+c[2]
	for i in 10: await process_frame
	layer.show()
	var seen={}
	var shot=false
	var start=Time.get_ticks_usec()
	var frames=TABLE.size()*76 if group else 163
	for i in frames:
		if group:
			var turn=TABLE[i/76]
			if i%76==0:
				var r=cast[turn[0]].resident
				check(r.job[0]=="lunch" and r.actor.position.distance_to(focus)<40,"table "+turn[0])
				r.actor.gesture(turn[2])
				say(turn[0],turn[1])
		elif i==0 or i==80: say(id,c[3 if i==0 else 4])
		await process_frame
		if not group:
			m.advance(1./24.,world.dialogue.active)
			if m.active: seen[m.sprite.frame%6]=true
		if render and not shot and (i==99 if group else m.active and m.sprite.frame%6==c[5] and i>18):
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png("res://docs/m943/"+id+".png")==OK,id+" screenshot")
			shot=true
	print(id," ",m.resident.job," poses ",seen.size()," ms ",(Time.get_ticks_usec()-start)/1000)
	check(not render or shot,"capture "+id)
	if not group:
		check(seen.size()==6,"poses "+id)
		m.advance(0,true)
		check(actor.body.visible and actor.shade.visible and not m.visible,"interrupt "+id)
		m.advance(.01,false)
		check(m.active,"resume "+id)
		m.stop()
