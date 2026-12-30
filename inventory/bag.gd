extends RefCounted
signal changed
const SIZE = 30
const PATH = "res://inventory/items/"
const SLOTS = ["Head","Chest","Legs","Hands","Boots","Main hand","Off hand","Necklace","Ring"]
const LOOT = {"Tulang":"skeleton_bone","Kulit serigala":"wolf_pelt","Besi orc":"orc_material","Kain goblin":"goblin_material","Slime gel":"slime_gel"}
var catalog := {}
var cells := []
var gold := 0
var gear := {}

func _init():
	for file in ResourceLoader.list_directory(PATH):
		if not file.ends_with(".tres"): continue
		var item = load(PATH+file)
		assert(not catalog.has(item.id) and item.limit>0 and (not item.slot or item.slot in SLOTS))
		catalog[item.id] = item
	for i in SIZE: cells.append({})

func count(id):
	var n := 0
	for c in cells:
		if c.get("id")==id: n += c.qty
	return n

func find(id):
	return cells.find_custom(func(c): return c.get("id")==id)

# Stage the entire pouch, including currency, before publishing a change.
func grant(table: Dictionary, cost := 0) -> bool:
	if cost<0 or gold<cost: return false
	var trial := cells.duplicate(true)
	for key in table:
		var n = table[key]
		if typeof(n)!=TYPE_INT or n<=0: return false
		if key=="Gold": continue
		var id = LOOT.get(key,key)
		if not catalog.has(id): return false
		for fill in [true,false]:
			for c in trial:
				if n==0: break
				if (c.get("id")!=id if fill else not c.is_empty()): continue
				var q = mini(n,catalog[id].limit-c.get("qty",0))
				c.id = id
				c.qty = c.get("qty",0)+q
				n -= q
		if n: return false
	cells = trial
	gold += table.get("Gold",0)-cost
	changed.emit()
	return true

func move(a,b):
	if a==b or cells[a].is_empty(): return
	var c = cells[a]
	if cells[b].get("id")==c.id:
		var n = mini(c.qty,catalog[c.id].limit-cells[b].qty)
		cells[b].qty += n
		c.qty -= n
		if not c.qty: cells[a] = {}
	else:
		cells[a] = cells[b]
		cells[b] = c
	changed.emit()

func split(i) -> bool:
	var dest = cells.find({})
	if dest<0 or cells[i].get("qty",0)<2: return false
	var half = cells[i].qty >> 1
	cells[i].qty -= half
	cells[dest] = {id=cells[i].id,qty=half}
	changed.emit()
	return true

func sort_items():
	cells.sort_custom(func(a,b): return a.get("id","~")<b.get("id","~"))
	changed.emit()

func equip(i) -> bool:
	if cells[i].is_empty(): return false
	var id = cells[i].id
	var slot = catalog[id].slot
	if not slot: return false
	cells[i] = {id=gear[slot],qty=1} if gear.has(slot) else {}
	gear[slot] = id
	changed.emit()
	return true

func unequip(slot) -> bool:
	var dest = cells.find({})
	if dest<0 or not gear.has(slot): return false
	cells[dest] = {id=gear[slot],qty=1}
	gear.erase(slot)
	changed.emit()
	return true

func bonuses():
	var totals = {hp=0,sp=0,attack=0,def=0,block=0}
	for id in gear.values():
		for key in catalog[id].mods: totals[key] += catalog[id].mods[key]
	return totals

func take(i,id) -> bool:
	if cells[i].get("id")!=id or not id: return false
	cells[i].qty -= 1
	if not cells[i].qty: cells[i] = {}
	changed.emit()
	return true

func consume(i,stats) -> bool:
	if i<0 or cells[i].is_empty() or stats.hp<=0: return false
	var item = catalog[cells[i].id]
	var hp = mini(stats.maximum-stats.hp,item.restore.get("hp",0))
	var sp = minf(stats.max_sp-stats.stamina,item.restore.get("sp",0))
	if hp+sp<=0: return false
	stats.stamina += sp
	if stats.stamina>=25: stats.exhausted = false
	stats.adjust(hp)
	return take(i,item.id)

func buy(vendor,id) -> bool:
	if not catalog.has(id): return false
	var item = catalog[id]
	return item.vendor==vendor and item.buy>0 and grant({id:1},item.buy)

func sell(i,id) -> bool:
	if cells[i].get("id")!=id or not id or catalog[id].sell<=0: return false
	gold += catalog[id].sell
	return take(i,id)
