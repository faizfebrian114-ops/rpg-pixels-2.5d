extends Node2D

const DOOR = preload("res://village/interaction/Door.tscn")
var roof: Sprite2D
var shadow: Sprite2D
var door
var inside := false
@onready var player = get_tree().get_first_node_in_group("player")

func furniture(key: String, x: int, y: int, w: int, h: int):
	VillageArt.draw_at(self,key,Vector2(x,y))
	VillageArt.block(self,Vector2(x,y-h/2.0),Vector2(w,h))

const SMITH_POST=Vector2(-64,-64)

var custom_room:=false
var active_forge:=false

func build(kind: String, title: String):
	y_sort_enabled = true
	var material_key := "stone" if kind in ["inn","smith"] else "timber"
	var base := "buildings/"+material_key+"_"
	if kind=="inn" or (kind=="home" and not custom_room):
		VillageArt.draw_at(self,base+"inside",Vector2(0,-25),-2)
	else:
		VillageArt.draw_at(self,"planks",Vector2(0,-25),-2)
	VillageArt.draw_at(self,base+"walls",Vector2(0,-25),-2)
	VillageArt.draw_at(self,base+"front",Vector2.ZERO)
	VillageArt.block(self,Vector2(0,-135),Vector2(224,50))
	for side in [-1,1]:
		VillageArt.block(self,Vector2(side*104,-80),Vector2(16,160))
		VillageArt.block(self,Vector2(side*64,-12),Vector2(96,24))
	match kind:
		"guild":
			furniture("council",-29,-60,66,36)
			furniture("weapons",65,-90,49,13)
			furniture("legacy/props/crate",76,-30,28,21)
		"shop":
			furniture("bar",40,-78,65,22)
			furniture("legacy/props/crate",-77,-75,28,25)
			furniture("legacy/props/barrel",-51,-77,20,17)
			furniture("legacy/props/crate",77,-33,28,22)
		"smith":
			furniture("weapons",61,-86,51,12)
			if active_forge:
				var kiln=VillageArt.draw_at(self,"kiln",Vector2(-54,-94))
				kiln.scale=Vector2.ONE*0.68
				VillageArt.block(self,Vector2(-54,-102),Vector2(48,16))
				VillageArt.light(self,Vector2(-54,-106),0.68)
				var foot=SMITH_POST+Vector2(19,18)
				# Sort the work surface behind the hammer while keeping its foot collider.
				var anvil=VillageArt.draw_at(self,"anvil",foot-Vector2(0,19))
				anvil.offset.y+=19
				VillageArt.block(self,foot+Vector2(2,-7),Vector2(24,14))
				furniture("legacy/props/barrel",75,-35,21,16)
			else:
				furniture("anvil",-50,-61,28,18)
				furniture("legacy/props/barrel",-78,-91,21,16)
		"home" when not custom_room:
			VillageArt.block(self,Vector2(-77,-88),Vector2(40,51))
			VillageArt.block(self,Vector2(-68,-36),Vector2(51,22))
			VillageArt.block(self,Vector2(76,-105),Vector2(40,24))
		"inn":
			VillageArt.block(self,Vector2(71,-73),Vector2(47,68))
			VillageArt.block(self,Vector2(0,-102),Vector2(58,20))
			VillageArt.block(self,Vector2(-79,-45),Vector2(34,40))
			VillageArt.block(self,Vector2(-78,-99),Vector2(36,30))
			VillageArt.light(self,Vector2(0,-102))
	roof = VillageArt.draw_at(self,base+"roof",Vector2(0,1))
	roof.offset.y -= 25
	shadow = VillageArt.cast(roof)
	door = DOOR.instantiate()
	add_child(door)
	door.install(title)
	if kind == "guild":
		for x in [-75,75]:
			VillageArt.draw_at(self,"banner",Vector2(x,2))

func _process(delta):
	var foot := to_local(player.global_position)
	inside = Rect2(-97,-130,194,132).has_point(foot)
	var enters: bool = door.opened and abs(foot.x)<24 and foot.y>=0 and foot.y<18
	roof.modulate.a = move_toward(roof.modulate.a,0.0 if inside or enters else 1.0,delta*7)
	shadow.modulate.a = roof.modulate.a*0.4
