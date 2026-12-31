extends VillageInteractive
const Schedule=preload("schedule.gd")
var site:String
const LABELS={"lab":"Beli ramuan","inn":"Pesan hidangan","church":"Minta perawatan","watch":"Laporan penjaga","store":"Belanja bekal","forge":"Pesan peralatan"}

func install(key):
	site=key
	setup("board",LABELS[key],"",Vector2(22,10))
	sprite.scale*=0.74
	shade.scale*=0.74

func closed()->String:
	var w=get_tree().current_scene
	return Schedule.notice(site,w.clock.minute,w.weather.current)

func prompt()->String:
	var status=closed()
	return status if status else caption

func use(player:Node2D)->String:
	var status=closed()
	if status: return status
	var w=get_tree().current_scene
	match site:
		"lab": w.menu.open("Sari",["health_potion","small_health_potion"])
		"inn": w.menu.open("Sari",["apple","bread","soup","steak","tea"])
		"store": w.menu.open("Sari")
		"forge": w.menu.open("Bara")
		"church":
			player.stats.adjust(20)
			return "Perawatan gereja memulihkan hingga 20 HP."
		"watch":
			return "Markas · 24 jam. "+("Regu siang bertugas." if w.clock.minute>=330 and w.clock.minute<1140 else "Regu malam bertugas.")
	return ""
