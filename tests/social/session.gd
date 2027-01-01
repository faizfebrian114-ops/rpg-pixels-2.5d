extends "res://social/session.gd"

func _init():
	bonds=Bonds.new()
	pack=preload("res://inventory/bag.gd").new()
	pack.grant({"bread":5,"apple":4,"gauntlets":3,"orc_material":5})
	for key in IDS:
		var record = bonds.records[key]
		# Start near the next milestone so the gate is easy to try.
		record.met=true
		record.stage="Friend"
		record.affection=42
		record.trust=16
		record.personal.social=Progress.fresh()
