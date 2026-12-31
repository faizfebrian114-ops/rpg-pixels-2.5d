extends RefCounted

const ROOMS={
	"player":[["pine",-66,-63,33,42],["table",48,-68,50,30],["chest",-65,-32,25,15],["calendar",-10,-108,0,0],["lilies",78,-30,20,12]],
	"elysia":[["ivory",-66,-63,33,42],["prayer",48,-68,50,30],["lilies",-65,-32,25,15],["bench",47,-29,42,14],["lilies",-10,-96,20,12]],
	"scarlett":[["medals",30,-123,0,0],["scarlet",-66,-63,33,42],["command",48,-68,50,30],["armor",-32,-29,24,14],["banner",-10,-88,16,8],["chest",67,-32,26,14]],
	"selene":[["violet",-70,-63,33,42],["research",52,-68,50,30],["crystal",-32,-29,24,14],["potions",-5,-84,38,16],["tea",72,-32,20,10]]
}

static func install(town,house,id):
	for prop in ROOMS[id]:
		var sprite=Sprite2D.new()
		sprite.texture=load("res://housing/art/"+prop[0]+".png")
		sprite.position=Vector2(prop[1],prop[2])
		sprite.offset.y=-sprite.texture.get_height()*0.5
		if id=="selene": sprite.modulate=Color("cebaf9")
		house.add_child(sprite)
		VillageArt.cast(sprite)
		if prop[3]: VillageArt.block(house,sprite.position-Vector2(0,prop[4]/2.0),Vector2(prop[3],prop[4]))
	if id!="player": return
	var ledger=town.service(house.position+Vector2(46,-34),"Catat perjalanan","ledger","")
	ledger.sprite.scale=Vector2.ONE*0.62
	ledger.shade.scale*=0.62
	for row in [["sleep","Tidur sampai pagi",-45,-65],["Peti","Peti penyimpanan",-48,-35],["Meja","Pilih hidangan",18,-71],["Kalender","Kalender",-10,-104]]:
		var station=town.service(house.position+Vector2(row[2],row[3]),row[1],row[0],"")
		station.sprite.hide()
		station.shade.hide()
		station.blocker.collision_layer=0
