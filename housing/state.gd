extends RefCounted

const Bag = preload("res://inventory/bag.gd")
const Clock = preload("res://world_time/clock.gd")
const Balance = preload("res://combat/balance.gd")
const Stages = preload("res://dialogue/bonds.gd").STAGES
const HOUSE = {level=1, slots=Bag.SIZE, next_level=null}
const MEALS = ["soup","steak","bread","tea"]
const EFFECTS = {
	soup=["Sup sayur",240,"HP maks. +10%"],
	steak=["Steak",240,"Serangan +10%"],
	bread=["Roti",180,"Stamina maks. +10%"],
	tea=["Teh herbal",120,"+1 HP tiap 10 menit"],
	rest=["Tidur",480,"Regen stamina +15%"]
}
var bag
var stats
var clock
var hero
var chest = Bag.new()
var until := {}
var previous := 0

func bind(actor,pack,vitals,timer):
	hero=actor
	bag=pack
	stats=vitals
	clock=timer
	previous=floori(clock.elapsed_minutes)
	for id in ["soup","steak","tea"]:
		var item = preload("res://inventory/item.gd").new()
		item.id = id
		item.title = EFFECTS[id][0]
		item.description = EFFECTS[id][2]
		item.icon = "res://housing/art/"+id+".png"
		item.category = "Consumable"
		item.limit = 20
		item.vendor = "Sari"
		item.rarity = "Common"
		item.buy = {"soup":14,"steak":18,"tea":10}[id]
		item.sell = item.buy/2
		bag.catalog[id] = item
		chest.catalog[id] = item
	clock.minute_changed.connect(_tick)

static func can_visit(invited:bool, stage:String, available:bool) -> bool:
	return invited and available and Stages.find(stage) >= Stages.find("Friend")

func transfer(deposit:bool, i:int) -> bool:
	var src = bag if deposit else chest
	var dst = chest if deposit else bag
	if i<0 or i>=Bag.SIZE or src.cells[i].is_empty(): return false
	var id = src.cells[i].id
	if not dst.grant({id:1}): return false
	return src.take(i,id)

func use(id:String,slot:=-1) -> bool:
	if stats.hp<=0: return false
	if slot<0: slot=bag.find(id)
	if id=="rest":
		clock.jump(clock.until_morning())
	elif id not in MEALS or slot<0 or slot>=Bag.SIZE or not bag.take(slot,id):
		return false
	if id=="bread": stats.adjust(bag.catalog[id].restore.hp)
	until[id] = floori(clock.elapsed_minutes)+EFFECTS[id][1]
	_apply()
	return true

func _tick(_day:int,_minute:int):
	var now := floori(clock.elapsed_minutes)
	if until.has("tea"):
		var start:int = until.tea-EFFECTS.tea[1]
		var ticks := floori((min(now,until.tea)-start)/10.0)-floori((previous-start)/10.0)
		if ticks>0 and stats.hp>0: stats.adjust(ticks)
	previous = now
	var expired=false
	for id in until.keys():
		if until[id]<=now:
			until.erase(id)
			expired=true
	if expired: _apply()

func _apply():
	hero.meal_effects=until
	hero.refresh_gear()

func snapshot():
	var remaining={}
	for id in until:
		remaining[id]=until[id]-floori(clock.elapsed_minutes)
	return {version=1,level=HOUSE.level,chest=chest.cells.duplicate(true),remaining=remaining}

func valid(data):
	if not data is Dictionary or data.get("version")!=1 or data.get("level")!=HOUSE.level: return false
	if not data.get("chest") is Array or data.chest.size()!=HOUSE.slots: return false
	for c in data.chest:
		if not c is Dictionary: return false
		if c.is_empty(): continue
		if typeof(c.get("id")) not in [TYPE_STRING,TYPE_STRING_NAME] or not bag.catalog.has(c.id): return false
		if not c.get("qty") is int or c.qty<1 or c.qty>bag.catalog[c.id].limit: return false
	if not data.get("remaining") is Dictionary: return false
	for id in data.remaining:
		if typeof(id) not in [TYPE_STRING,TYPE_STRING_NAME] or not EFFECTS.has(id): return false
		var n=data.remaining[id]
		if not n is int or n<=0 or n>EFFECTS[id][1]: return false
	return true

func load_snapshot(data):
	previous=floori(clock.elapsed_minutes)
	until.clear()
	if data:
		chest.cells=data.chest.duplicate(true)
		for id in data.remaining: until[id]=previous+data.remaining[id]
	_apply()
