extends RefCounted

const MINIMUM = [0,10,25,45,65,85]
const TRUST = [0,1,8,18,30,50]
const GOODS = {
	"bouquet":["Buket lili","lilies",12],
	"prayer_book":["Buku doa","prayer",24],
	"service_medal":["Medali penjaga","medals",25],
	"alchemy_book":["Buku alkimia","research",24],
	"arcane_crystal":["Kristal magis","crystal",32]
}
const GIFTS=["bread","apple","gauntlets","orc_material","bouquet","prayer_book","service_medal","alchemy_book","arcane_crystal"]
const FAVORITES=[["bread","bouquet","prayer_book"],["gauntlets","service_medal"],["orc_material","alchemy_book","arcane_crystal"]]
const ACTIONS=["gift","help","talk","walk","meal","date","sweet"]

static func install(pack,chest):
	for id in GOODS:
		var spec=GOODS[id]
		var item=preload("res://inventory/item.gd").new()
		item.id=id
		item.title=spec[0]
		item.description="Hadiah untuk warga Rowan."
		item.icon="res://housing/art/"+spec[1]+".png"
		item.category="Material"
		item.rarity="Common"
		item.limit=20
		item.vendor="Sari"
		item.buy=spec[2]
		item.sell=item.buy/2
		pack.catalog[id]=item
		chest.catalog[id]=item

static func fresh():
	return {version=1,gifts=[],dates=[],last={},confession="unset"}

static func valid(logbook) -> bool:
	if not logbook is Dictionary or logbook.get("version")!=1: return false
	if logbook.get("confession") not in ["unset","accepted","declined"]: return false
	if not logbook.get("last") is Dictionary: return false
	for key in logbook.last:
		if key not in ACTIONS or not logbook.last[key] is int or logbook.last[key]<1: return false
	if logbook.has("outing"):
		var trip=logbook.outing
		if not trip is Dictionary or trip.get("kind") not in ["date","walk"]: return false
		if not trip.get("day") is int or trip.day<1 or not trip.get("end") is int or trip.end<1 or trip.end>1320: return false
	for field in ["gifts","dates"]:
		if not logbook.get(field) is Array: return false
		var previous=0
		for row in logbook[field]:
			if not row is Dictionary or not row.get("day") is int or row.day<=previous: return false
			previous=row.day
			if field=="dates":
				if row.get("place") not in ["lake","garden"]: return false
			elif row.get("item") not in GIFTS or not row.get("points") is int or row.points<0 or row.points>6: return false
		if previous!=logbook.last.get("gift" if field=="gifts" else "date",0): return false
	return true

static func stage(record,stages) -> String:
	# Grandfather existing ranks. New advances must meet every gate.
	var rank=stages.find(record.stage)
	for i in range(rank+1,stages.size()):
		if not record.met or record.affection<MINIMUM[i] or record.trust<TRUST[i]: break
		if i>=3 and not record.events.get("helped",false): break
		if i>=4 and not record.acceptance.get("date",false): break
		if i>=5 and record.personal.social.confession!="accepted": break
		rank=i
	return stages[rank]

static func reward(record,stages,day,action,points,trust):
	var last=record.personal.social.last
	if last.get(action,0)>=day: return
	last[action]=day
	record.affection=mini(100,record.affection+points)
	record.trust=mini(100,record.trust+trust)
	record.stage=stage(record,stages)
