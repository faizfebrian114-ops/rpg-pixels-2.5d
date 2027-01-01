extends SceneTree
const Session=preload("session.gd")
var checks:=0
var failures:=0
var render:=DisplayServer.get_name()!="headless"
func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func press(key):
	for down in [true,false]:
		var e=InputEventKey.new()
		e.keycode=key
		e.pressed=down
		root.push_input(e,true)

func select_action(action):
	var slot=current_scene.choices.find(action)
	check(slot>=0,"missing "+action)
	if slot<0: return
	for i in posmod(slot-current_scene.selected,current_scene.choices.size()): press(KEY_DOWN)
	press(KEY_ENTER)

func capture(title):
	if not render: return
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://docs/m96/"+title+".png")==OK,title)

func _initialize():
	for actor in 3:
		var s=Session.new()
		s.actor=actor
		var item=Session.FAVORITE[actor]
		var count=s.pack.count(item)
		var other=s.bonds.records[Session.IDS[(actor+1)%3]].duplicate(true)
		check("help" in s.actions(),"work")
		s.respond("gift",item)
		check(s.pack.count(item)==count-1 and s.r.affection==48 and s.r.stage=="Friend","gift gate")
		s.respond("gift",item)
		check(s.pack.count(item)==count-1,"daily limit")
		s.day+=1
		s.respond("gift",item)
		check(s.r.affection==51 and s.r.personal.social.gifts.size()==2,"repeat")
		s.respond("help")
		check(s.r.stage=="Close Friend" and s.r.events.helped,"help")
		s.period=1
		s.sky=2
		var before=s.r.duplicate(true)
		s.respond("date")
		check(before==s.r,"refusal")
		s.sky=0
		s.respond("date")
		check(s.r.acceptance.date and s.r.personal.social.dates.size()==1,"accepted")
		s.respond("meal")
		check(s.r.personal.social.last.has("meal"),"lunch")
		s.won=true
		check(s.respond("talk")==Session.People[s.id].after,"king")
		s.day+=1
		check(s.respond("talk")!=Session.People[s.id].after,"memory")
		check(s.bonds.records[Session.IDS[(actor+1)%3]]==other,"independent")
		s.r.affection=100
		s.r.trust=100
		check(Session.stage(s.r)=="Love Interest","consent gate")
		check(s.bonds.valid(s.bonds.records),"schema")
		var copy=Session.Bonds.new()
		copy.restore(bytes_to_var(var_to_bytes(s.bonds.records)))
		check(copy.records==s.bonds.records,"snapshot")
	var elysia=Session.new()
	elysia.period=2
	elysia.respond("walk")
	check(elysia.r.personal.social.last.has("walk"),"garden")
	var scarlett=Session.new()
	scarlett.actor=1
	scarlett.respond("help")
	scarlett.period=2
	check("Reguku" in scarlett.respond("date"),"still drilling")
	scarlett.period=3
	check(scarlett.respond("date")==Session.REPLIES.date[1],"after shift")
	change_scene_to_file("res://tests/social/SocialPreview.tscn")
	await scene_changed
	await process_frame
	await capture("elysia")
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(current_scene.gift,"open gifts")
	await capture("bag")
	press(KEY_ENTER)
	check(current_scene.session.pack.count("bread")==4,"gift applied")
	await capture("gift")
	press(KEY_2)
	press(KEY_DOWN)
	press(KEY_DOWN)
	press(KEY_ENTER)
	check(current_scene.session.r.stage=="Close Friend","work")
	await capture("scarlett")
	press(KEY_T)
	press(KEY_C)
	select_action("date")
	check(current_scene.session.r.personal.social.dates.is_empty() and "Cuaca buruk" in current_scene.reply,"rain")
	await capture("rain")
	press(KEY_3)
	press(KEY_T)
	press(KEY_T)
	press(KEY_T)
	press(KEY_C)
	press(KEY_C)
	press(KEY_DOWN)
	press(KEY_DOWN)
	press(KEY_ENTER)
	press(KEY_T)
	select_action("date")
	check(current_scene.session.r.personal.social.dates.size()==1,"Selene accepts")
	await capture("selene")
	print("Social review ",checks," checks, ",failures," failures")
	quit(int(failures>0))
