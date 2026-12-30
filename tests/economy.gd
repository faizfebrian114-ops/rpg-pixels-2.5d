extends "res://tests/combat.gd"
var b
var menu
func click(i,press):
	var e = InputEventMouseButton.new()
	e.position = menu.rect(i).get_center()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = press
	root.push_input(e,true)

func _initialize():
	change_scene_to_file("res://OpenWorld.tscn")
	await process_frame
	await wait(6)
	arena = current_scene
	h = arena.hero
	b = h.pack
	menu = arena.menu
	await tap(KEY_I)
	check(paused and menu.visible,"pause")
	click(0,true)
	click(4,false)
	check(b.cells[4].id=="health_potion" and b.cells[0].id=="bread","mouse swap")
	click(4,true)
	click(29,false)
	check(b.cells[4].is_empty() and b.cells[29].qty==3,"drag")
	menu.execute("Buang")
	menu.execute("Batal")
	check(b.count("health_potion")==3,"cancel")
	menu.execute("Buang")
	menu.execute("Ya")
	check(b.count("health_potion")==2 and get_nodes_in_group("pouches").size()==1,"drop")
	await tap(KEY_ESCAPE)
	check(not paused,"resume")
	h.stats.hp = 50
	await tap(KEY_Q)
	check(h.stats.hp==90 and h.potions==1 and b.count("health_potion")==1,"quick potion")
	h.position.x += 40
	await wait(4)
	h.position.x -= 40
	await wait(4)
	check(b.count("health_potion")==2 and not get_nodes_in_group("pouches"),"recover drop")
	check(not b.buy("Bara","steel_sword"),"insufficient gold")
	check(b.grant({"Slime gel":1,"Gold":2}),"pickup")
	var i = b.find("slime_gel")
	check(b.sell(i,"slime_gel") and not b.sell(i,"slime_gel") and b.gold==54,"sell once")
	check(not b.buy("Sari","steel_sword") and b.buy("Bara","steel_sword") and b.gold==2,"vendor")
	check(b.equip(b.find("steel_sword")) and h.attack==27,"attack")
	for j in 12:
		b.equip(b.find("leather_armor"))
		check(h.defense==3 and h.stats.max_sp==112,"bonus")
		b.equip(b.find("adventurer_outfit"))
		check(h.defense==0 and h.stats.max_sp==100,"reset")
	b.grant({"iron_armor":1,"knight_shield":1,"knight_sword":1,"iron_shield":1})
	for id in ["iron_armor","knight_shield","knight_sword"]: b.equip(b.find(id))
	check(h.stats.maximum==120 and h.guard_cost==8 and h.attack==35,"rare")
	for id in ["iron_shield","knight_shield","wooden_shield"]:
		b.equip(b.find(id))
		for dir in 8:
			h.face = Vector2.DOWN.rotated(-dir*PI/4)
			for state in [h.State.MOVE,h.State.ATTACK,h.State.BLOCK,h.State.DODGE,h.State.HURT,h.State.DEATH]:
				h.state = state
				h.elapsed = 0.1
				h.pose.animate()
				check(h.pose.shield.frame==dir and h.pose.shield.visible==(state not in [h.State.DODGE,h.State.DEATH]) and "iron_armor" in h.pose.body.texture.resource_path,"directional")
	h.state = h.State.MOVE
	check(b.unequip("Off hand") and not h.pose.shield.visible,"shield off")
	check(b.unequip("Chest") and h.stats.maximum==100,"armor off")
	h.position = Vector2(1694,1826)
	await wait(4)
	await tap(KEY_E)
	check(paused and menu.shop=="Sari","general store")
	b.grant({"Gold":100})
	check(b.buy("Sari","apple") and b.gold==98,"buy food")
	menu.close()
	b.grant({"iron_sword":b.cells.count({})})
	check(not b.buy("Bara","iron_sword") and b.gold==98,"full buy")
	check(not b.unequip("Main hand") and h.attack==35,"full unequip")
	arena.pouch(h.position+Vector2(0,5),{"Gold":5,"Tulang":1},false)
	await wait(6)
	check(b.gold==98 and get_nodes_in_group("pouches").size()==1,"full loot retained")
	b.take(b.find("iron_sword"),"iron_sword")
	await wait(32)
	check(b.gold==103 and b.count("skeleton_bone")==1 and not get_nodes_in_group("pouches"),"retry")
	print("Economy ",count," checks, ",failures," failed")
	quit(1 if failures else 0)
