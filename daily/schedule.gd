extends RefCounted
const PEOPLE=preload("roster.json")
const ROUTINES=preload("routines.json")
const HOURS={"church":[7,20],"forge":[8,18],"store":[8,19],"market":[8,19],"lab":[9,21],"inn":[10,24],"watch":[0,24]}
const OUTDOOR=["square","lunch","garden","drill","market","gate","herbs","cafe"]
const STATUS={"church":"Pelayanan gereja","forge":"Pandai besi","store":"Toko umum","market":"Pasar","lab":"Toko alkemis","inn":"Tavern","watch":"Markas"}

static func notice(site:String,minute:int,weather:String)->String:
	if not HOURS.has(site): return ""
	if site=="market" and weather=="storm": return "Kios tutup selama badai. Sari ada di toko umum."
	var hours=HOURS[site]
	if minute>=hours[0]*60 and minute<hours[1]*60: return ""
	return "%s tutup · %02d.00–%02d.00"%[STATUS[site],hours[0],hours[1]]

static func resolve(id:String,day:int,minute:int,weather:String,cleared:bool)->Array:
	var info=PEOPLE.data[id]
	var rows=ROUTINES.data[info[4]]
	var row=rows[0]
	for slot in rows:
		if slot[0]>minute: break
		row=slot
	var site:String=row[1]
	var label:String=row[2]
	var gesture=int(row[3]) if row.size()>3 else -1
	if site=="work" and id.begins_with("heroine_"):
		var poses=preload("heroines/moments.gd")
		if label==poses.ROWS[id][0]:
			var theme=preload("heroines/stories.gd").theme(day,weather,cleared)
			var variant=["wet","bread","king"].find(theme)
			if variant>=0: label=poses.VARIANTS[id][variant]
	if day%7==0 and minute>=840 and minute<930 and info[4] in ["aid","craft","field"]:
		site="garden"
		label="Piknik hari Minggu"
	# Short visits use existing destinations and never displace the noon meeting.
	if day%7==2 and id=="heroine_scarlett" and minute>=840 and minute<885:
		site="drill"
		label="Memimpin pemanasan"
		gesture=7
	if id=="heroine_selene" and site=="herbs" and weather=="fog" and not cleared:
		site="work"
		label="Meneliti relik"
		gesture=6
	if day%7 in [3,6] and minute>=960 and minute<1020 and id=="heroine_elysia":
		site="clinic"
		label="Mengunjungi pasien"
	if cleared and id=="heroine_selene" and site=="herbs":
		site="work"
		label="Meneliti relik raja"
		gesture=6
	if weather in ["rain","storm"] and site in OUTDOOR:
		site="work" if id.begins_with("heroine_") else "home"
		label="Berteduh"
		gesture=0
	if weather=="storm" and site=="work" and info[4]=="field":
		site="home"
		label="Berteduh"
	if weather=="fog" and site=="gate":
		site="drill"
		label="Patroli pendek"
	return [site,label,gesture]
