extends RefCounted

const B = preload("res://combat/balance.gd")
const VERSION = 2
var path := "user://rowan.sav"
var recovered := false

func capture(w):
	var stats = w.hero.stats
	var data = {
		version=VERSION,pos=w.hero.position,hp=stats.hp,sp=stats.stamina,
		delay=stats.delay,exhausted=stats.exhausted,shake=w.fx.shaking,debug=w.hud.debug_enabled,
		gold=w.pack.gold,cells=w.pack.cells.duplicate(true),gear=w.pack.gear.duplicate(),
		chests=w.opened_at.keys(),open=[],loot=[],nests=[]
	}
	data.studio_revision = 1
	data.relationships = w.bonds.records.duplicate(true)
	data.crypt = {id=w.Crypt.ID,flags=w.crypt_flags.duplicate(),spot=null,ground=w.ground_inside()}
	if w.interior:
		data.pos = w.return_point
		data.crypt.spot = w.hero.spawn if w.interior.seal else w.hero.position
	for obj in w.get_tree().get_nodes_in_group("usable"):
		if obj.get("opened"): data.open.append(obj.global_position)
	for obj in w.get_tree().get_nodes_in_group("pouches"):
		# The old interior can still be queued for deletion during portal autosave.
		if not w.get_node("Depth").is_ancestor_of(obj): continue
		data.loot.append([obj.position,obj.items.duplicate(),obj.locked])
	for slot in w.spawner.slots:
		var mob = slot.mob
		var row = [slot.home,slot.pos,slot.hp,slot.delay,false]
		if mob:
			if mob.stats.hp:
				row = [slot.home,mob.position,mob.stats.hp,0.0,true]
			else:
				# Death has already emitted its loot, even before despawn.
				row = [slot.home,slot.home,mob.spec.hp,mob.spec.respawn,false]
		data.nests.append(row)
	return data

func point(p):
	return p is Vector2 and p.is_finite() and Rect2(0,0,12800,12800).has_point(p)

func number(n):
	return (n is int or n is float) and is_finite(n)

func meal_limits(_data):
	return {}

func valid(d,w):
	if not d is Dictionary or d.get("version")!=VERSION or not point(d.get("pos")): return false
	if not preload("res://dialogue/bonds.gd").valid(d.get("relationships",{})): return false
	for key in ["cells","chests","open","loot","nests"]:
		if not d.get(key) is Array: return false
	for key in ["shake","debug","exhausted"]:
		if not d.get(key) is bool: return false
	if not d.get("gear") is Dictionary or not d.get("gold") is int or d.gold<0: return false
	if d.cells.size()!=w.pack.SIZE or d.nests.size()!=w.spawner.slots.size(): return false
	var db = w.pack.catalog
	if not d.get("crypt") is Dictionary: return false
	var crypt = d.crypt
	if not crypt.get("flags") is Dictionary or not crypt.get("ground") is Array or not crypt.has("spot"): return false
	var layout = preload("res://dungeon/crypt.gd").new()
	if crypt.get("id",layout.ID)!=layout.ID: return false
	for key in ["king.throne","portal"]:
		if crypt.flags.has(key)!=crypt.flags.has("completed"): return false
	if crypt.flags.has("claimed") and not crypt.flags.has("completed"): return false
	for id in crypt.flags:
		if id not in layout.DOORS and id not in layout.CHESTS and id not in layout.HOST and id not in ["sanctuary","king.throne","completed","portal","claimed"]: return false
		if not crypt.flags[id] is bool or not crypt.flags[id]: return false
	if crypt.spot!=null and not interior_point(crypt.spot,layout): return false
	for c in d.cells:
		if not c is Dictionary: return false
		if c.is_empty(): continue
		if not db.has(c.get("id")) or not c.get("qty") is int or c.qty<1 or c.qty>db[c.id].limit: return false
	var hp = B.HP
	var sp = B.MAX_SP
	for key in d.gear:
		if key not in w.pack.SLOTS or not db.has(d.gear[key]): return false
		var item = db[d.gear[key]]
		if key!=item.slot: return false
		hp += item.mods.get("hp",0)
		sp += item.mods.get("sp",0)
	var effects=meal_limits(d)
	if effects.has("soup"): hp=roundi(hp*1.1)
	if effects.has("bread"): sp=roundf(sp*1.1)
	if not d.get("hp") is int or d.hp<=0 or d.hp>hp or not number(d.get("sp")) or d.sp<0 or d.sp>sp or not number(d.get("delay")): return false
	for p in d.open+d.chests:
		if not point(p): return false
	for ground in [false,true]:
		for drop in (crypt.ground if ground else d.loot):
			if not drop is Array or drop.size()!=3 or not drop[1] is Dictionary or not drop[2] is bool: return false
			if ground:
				if not interior_point(drop[0],layout): return false
			elif not point(drop[0]): return false
			for key in drop[1]:
				if key!="Gold" and not db.has(w.pack.LOOT.get(key,key)): return false
				if not drop[1][key] is int or drop[1][key]<=0: return false
	for i in d.nests.size():
		var row = d.nests[i]
		var slot = w.spawner.slots[i]
		if not row is Array or row.size()!=5 or row[0]!=slot.home or not point(row[1]): return false
		if not row[2] is int or row[2]<1 or row[2]>slot.zone.species.hp or not number(row[3]) or row[3]<0 or not row[4] is bool: return false
	return true

func interior_point(p,layout):
	return p is Vector2 and p.is_finite() and Vector2i((p-Vector2(16384,0))/32) in layout.tiles

func digest(bytes):
	var hash = HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return hash.finish()

func read(file,w):
	if not FileAccess.file_exists(file): return {}
	var f = FileAccess.open(file,FileAccess.READ)
	if not f or f.get_length()<=32 or f.get_length()>16777216: return {}
	var checksum = f.get_buffer(32)
	var bytes = f.get_buffer(f.get_length()-32)
	if checksum!=digest(bytes): return {}
	var d = bytes_to_var(bytes)
	if d is Dictionary and d.get("version")==1:
		d.crypt = {flags={},spot=null,ground=[]}
		d.version = VERSION
	return d if valid(d,w) else {}

func latest(w):
	var d = read(path,w)
	recovered = d.is_empty()
	return read(path+".bak",w) if recovered else d

func write(w):
	var tmp = path+".tmp"
	var f = FileAccess.open(tmp,FileAccess.WRITE)
	if not f: return false
	var bytes = var_to_bytes(capture(w))
	f.store_buffer(digest(bytes))
	f.store_buffer(bytes)
	f.close()
	if read(tmp,w).is_empty(): return false
	if not read(path,w).is_empty():
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(tmp,path)==OK

func apply(w,d):
	w.bonds.restore(d.get("relationships",{}))
	w.pack.cells = d.cells
	w.pack.gear = d.gear
	w.pack.gold = d.gold
	w.pack.changed.emit()
	w.hero.position = d.pos
	if d.get("studio_revision",0)!=1 and d.crypt.spot==null:
		w.hero.position = w.get_node("Depth/Rowan").legacy_spawn(d.pos,not d.has("relationships"))
	elif d.crypt.spot==null:
		# Work routes restart at the greeting position on reload.
		for place in w.dialogue.places.values():
			var greeting = place.home.global_position+place.actor.home
			if greeting.distance_to(d.pos)<14:
				w.hero.position = greeting+Vector2.DOWN*24
				break
	w.hero.stats.hp = d.hp
	w.hero.stats.stamina = d.sp
	w.hero.stats.delay = d.delay
	w.hero.stats.exhausted = d.exhausted
	w.fx.shaking = d.shake
	w.hud.debug_enabled = d.debug
	for p in d.chests: w.opened_at[p] = true
	for obj in w.get_tree().get_nodes_in_group("usable"):
		if obj.global_position in d.open:
			if obj.get_script()==preload("res://village/interaction/chest.gd"): obj.reveal()
			elif obj.get_script()==preload("res://village/interaction/door.gd"): obj.use(w.hero)
	for row in d.loot: w.pouch(row[0],row[1],row[2])
	w.stream.select(d.pos)
	while not w.stream.queue.is_empty(): w.stream.tick(d.pos)
	for i in d.nests.size():
		var row = d.nests[i]
		var slot = w.spawner.slots[i]
		slot.pos = row[1]
		slot.hp = row[2]
		slot.delay = row[3]
		if row[4]:
			var m = w.spawn_at(slot.zone.species,slot.pos,slot.zone.pack)
			m.home = slot.home
			m.stats.adjust(slot.hp-m.spec.hp)
			m.set_physics_process(m.position.distance_to(d.pos)<w.wake_radius)
			slot.mob = m
	w.fx.camera.reset_smoothing()
	w.crypt_flags = d.crypt.flags
	w.crypt_loot = d.crypt.ground
	if d.crypt.spot!=null: w.enter_crypt(d.crypt.spot)
