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
var bag = Bag.new()
var chest = Bag.new()
var clock = Clock.new()
var stats = preload("res://combat/vitals.gd").new(Balance.HP)
var until := {}
var attack := Balance.BLADE
var regen := 1.0
var previous := 0

func _init():
	for id in ["soup","steak","tea"]:
		var item = preload("res://inventory/item.gd").new()
		item.id = id
		item.title = EFFECTS[id][0]
		item.description = EFFECTS[id][2]
		item.icon = "res://tests/housing/art/"+id+".png"
		item.category = "Consumable"
		item.limit = 20
		bag.catalog[id] = item
		chest.catalog[id] = item
	bag.grant({soup=3,steak=2,bread=4,tea=3})
	chest.grant({apple=5,bread=2})
	stats.hp = 72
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

func use(id:String) -> bool:
	if id=="rest":
		clock.jump(clock.until_morning())
	elif id not in MEALS or bag.find(id)<0 or not bag.take(bag.find(id),id):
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
		if ticks>0: stats.adjust(ticks)
	previous = now
	for id in until.keys():
		if until[id]<=now: until.erase(id)
	_apply()

func _apply():
	stats.maximum = roundi(Balance.HP*1.1) if until.has("soup") else Balance.HP
	stats.max_sp = Balance.MAX_SP*(1.1 if until.has("bread") else 1.0)
	attack = roundi(Balance.BLADE*1.1) if until.has("steak") else Balance.BLADE
	regen = 1.15 if until.has("rest") else 1.0
	stats.hp = mini(stats.hp,stats.maximum)
	stats.stamina = minf(stats.stamina,stats.max_sp)

func capture():
	return {level=HOUSE.level,time=clock.capture(),bag=bag.cells,chest=chest.cells,
		until=until,hp=stats.hp,sp=stats.stamina}.duplicate(true)

func restore(data) -> bool:
	if not data is Dictionary or data.get("level")!=HOUSE.level or not Clock.valid(data.get("time")): return false
	for key in ["bag","chest"]:
		if not data.get(key) is Array or data[key].size()!=Bag.SIZE: return false
		for c in data[key]:
			if not c is Dictionary: return false
			if c.is_empty(): continue
			if typeof(c.get("id")) not in [TYPE_STRING, TYPE_STRING_NAME] or not bag.catalog.has(c.id) or not c.get("qty") is int: return false
			if c.qty<1 or c.qty>bag.catalog[c.id].limit: return false
	if not data.get("until") is Dictionary: return false
	var now := floori(data.time.minutes)
	for id in data.until:
		if typeof(id) not in [TYPE_STRING, TYPE_STRING_NAME] or not EFFECTS.has(id) or not data.until[id] is int: return false
		if data.until[id]<=now or data.until[id]>now+EFFECTS[id][1]: return false
	if not data.get("hp") is int or not data.get("sp") is float or not is_finite(data.sp): return false
	if data.hp<1 or data.sp<0: return false
	bag.cells = data.bag.duplicate(true)
	chest.cells = data.chest.duplicate(true)
	until = data.until.duplicate()
	stats.hp = data.hp
	stats.stamina = data.sp
	previous = now
	clock.restore(data.time)
	return true
