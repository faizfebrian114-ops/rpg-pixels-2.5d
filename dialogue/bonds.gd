extends RefCounted

const Progress=preload("res://social/progress.gd")
const Catalog = preload("res://dialogue/catalog.gd")
const STAGES = ["Stranger","Acquaintance","Friend","Close Friend","Love Interest","Lover"]
var records := {}

func _init():
	restore({})

func restore(saved:Dictionary):
	records = saved.duplicate(true)
	for id in Catalog.PEOPLE:
		if not records.has(id):
			records[id] = {met=false, affection=0, trust=0, jealousy=0, stage=STAGES[0],
				read={}, events={}, personal={}, romance={}, acceptance={}, outfits={"default":true}}

		var p=records[id].personal
		if not p.has("social"):
			p.social=Progress.fresh()
			if p.get("talk_day",0)>0: p.social.last.talk=p.talk_day

static func valid(data) -> bool:
	if not data is Dictionary: return false
	for id in data:
		var r = data[id]
		if not id is String or not r is Dictionary or not r.get("met") is bool: return false
		if r.get("stage") not in STAGES: return false
		for key in ["affection","trust","jealousy"]:
			if not r.get(key) is int or r[key]<0 or r[key]>100: return false
		for key in ["read","events","personal","romance","acceptance","outfits"]:
			if not r.get(key) is Dictionary: return false
		if r.personal.has("social") and not Progress.valid(r.personal.social): return false
		if not r.events.get("helped",false) is bool or not r.acceptance.get("date",false) is bool: return false
		for key in ["talk_day","talk_count","invitation"]:
			var n=r.personal.get(key,0)
			if not n is int or n<0 or (key=="talk_count" and n>3): return false
	return true

func meet(id:String, choice:int, use_thresholds:=false) -> int:
	var r = records[id]
	if r.met: return 0
	var old:int = r.affection
	r.met = true
	if not use_thresholds: r.stage = STAGES[1]
	r.events.first_choice = choice
	r.affection = clampi(old+Catalog.PEOPLE[id].options[choice][1],0,100)
	r.trust = mini(r.trust+1,100)
	return r.affection-old
