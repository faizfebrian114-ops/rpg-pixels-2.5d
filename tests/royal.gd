extends SceneTree
const PATH = "user://royal_cases.sav"
var w
var z
var b
var h

func frames(n):
	for i in n: await physics_frame

func load_game():
	w.resume_game(false)
	await scene_changed
	await frames(4)
	w = current_scene
	w.saves.path = PATH
	z = w.interior
	h = w.hero
	b = z.boss if z else null

func begin():
	h.position = z.pos(52,12)
	await frames(3)
	assert(b.state=="intro" and z.seal and not z.portal.active)
	var e = InputEventKey.new()
	e.keycode = KEY_ENTER
	e.pressed = true
	root.push_input(e,true)
	assert(b.state=="seek" and b.weapon.hurt.collision_layer==8)

func _initialize():
	change_scene_to_file("res://RowanV3.tscn" if "--v3" in OS.get_cmdline_user_args() else "res://OpenWorld.tscn")
	await scene_changed
	await frames(8)
	w = current_scene
	w.saves.path = PATH
	w.crypt_flags = {"sanctuary":true,"crown":true,"elite":true}
	w.enter_crypt()
	z = w.interior
	h = w.hero
	b = z.boss
	assert(not z.portal.active and b.state=="sleep")
	z.reward()
	assert(h.pack.count("fallen_blade")==0)
	await begin()
	assert(w.saves.write(w))
	await load_game()
	assert(h.position==z.pos(52,39) and not z.seal and b.hp==1200)
	await begin()
	b.position = h.position+Vector2.UP*53
	b.start_attack("slash")
	await frames(40)
	assert(h.stats.hp==100 and not b.landed)
	await frames(15)
	assert(h.stats.hp==75 and b.landed)
	await frames(24)
	b.set_physics_process(false)
	h.position = b.position+Vector2.DOWN*55
	h.guard = true
	h.enter(h.State.BLOCK)
	h.face = Vector2.UP
	var cover = z.block((h.position+b.position)*.5,Vector2(40,6))
	await frames(2)
	h.face = Vector2.DOWN
	b.strike()
	assert(h.stats.hp==75 and not b.weapon.clear_line(h.position))
	cover.queue_free()
	await frames(2)
	h.face = Vector2.UP
	var stamina = h.stats.stamina
	b.strike()
	assert(h.stats.hp==75 and h.stats.stamina<stamina)
	h.face = Vector2.DOWN
	b.strike()
	assert(h.stats.hp==50)
	h.enter(h.State.DODGE)
	h.elapsed = .12
	b.strike()
	assert(h.stats.hp==50)
	h.enter(h.State.BLOCK)
	h.face = Vector2.UP
	b.move = "slam"
	b.strike()
	assert(h.stats.hp==5)
	z.summon(b.position)
	z.summon(b.position)
	assert(z.minions.size()==2)
	h.enter(h.State.MOVE)
	h.receive(105,b.position)
	await frames(130)
	assert(h.retry_wait and h.stats.hp==0)
	z.retry()
	b.set_physics_process(true)
	await frames(12)
	assert(h.position==z.pos(52,39) and h.stats.hp==100 and not z.seal and not z.minions)
	assert(b.hp==1200 and b.state=="sleep")
	print("PASS intro, mid-fight load, contact, shield, roll, slam, summons, death and retry")
	await begin()
	for i in 3:
		b.receive(420,h.position)
		if i<2: assert(b.phase==i+1 and b.state=="phase")
	assert(b.state=="death" and not b.weapon.hurt.collision_layer)
	await frames(125)
	assert(z.flags.has("completed") and z.portal.active and not z.seal)
	var gold = h.pack.gold
	while h.pack.grant({"iron_sword":1}): pass
	z.reward()
	assert(not z.flags.has("claimed") and h.pack.gold==gold)
	assert(w.saves.write(w))
	await load_game()
	assert(not b and z.portal.active and not z.flags.has("claimed"))
	for i in 4: h.pack.take(h.pack.find("iron_sword"),"iron_sword")
	h.position = z.treasure.position+Vector2.DOWN*30
	z.use()
	z.reward()
	assert(h.pack.gold==gold+350 and h.pack.count("fallen_blade")==1)
	await load_game()
	assert(z.flags.has("claimed") and not b and z.portal.active)
	z.reward()
	assert(h.pack.gold==gold+350 and h.pack.count("royal_shield")==1)
	for id in ["fallen_blade","royal_shield","fallen_crown","undead_heart"]:
		assert(h.pack.equip(h.pack.find(id)))
	assert(h.pose.sword.texture.resource_path.ends_with("fallen_blade_held.png"))
	assert(h.pose.shield.texture.resource_path.ends_with("royal_shield_held.png"))
	w.pouch(z.pos(50,18),{"Gold":9},false)
	for direction in 8:
		h.face = Vector2.DOWN.rotated(direction*PI/4)
		h.pose.animate()
		assert(h.pose.shield.visible and h.pose.sword.visible)
		assert(h.pose.sword.position.distance_to(h.pose.body.position)<26)
		assert(h.pose.shield.position.distance_to(h.pose.body.position)<24)
	h.position = z.portal.position+Vector2.DOWN*32
	h.stats.delay = 5.
	h.stats.stamina = 42
	await frames(5)
	assert(w.interior)
	var obstacle = VillageArt.block(w,w.town_spawn(),Vector2(36,36))
	await frames(2)
	z.use()
	assert(w.interior and w.notice.contains("terhalang"))
	obstacle.queue_free()
	await frames(3)
	z.use()
	assert(not w.interior and h.position==w.town_spawn() and h.stats.stamina==42)
	await load_game()
	assert(not z and h.stats.stamina==42 and w.crypt_flags.has("claimed"))
	assert(w.crypt_loot.size()==1 and w.crypt_loot[0][1].Gold==9)
	w.enter_crypt()
	assert(not w.interior.boss and w.interior.portal.active and h.pack.gold==gold+350)
	print("PASS three phases, victory, full bag, unclaimed and claimed reload, gear, portal, return and re-entry")
	w.interior.score.stop()
	await frames(15)
	quit()
