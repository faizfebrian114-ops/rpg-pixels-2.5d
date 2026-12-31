extends RefCounted
const PEOPLE = [
 ["farm","Rami","Gandum sisi barat sudah siap dipanen."],
 ["workshop","Danu","Bara menjual senjata di timur bengkel ini."],
 ["clinic","Mira","Masuklah ke klinik untuk merawat luka."],
 ["guild","Arno","Papan patroli ada di aula tengah."],
 ["pier","Bram","Lumut di ujung dermaga licin. Hati-hati."],
 ["stable","Giri","Kuda-kuda ini mengangkut barang dari gudang utara."],
 ["house1","Nara","Apel paling manis tumbuh di dekat kandang."],
 ["gazebo","Lila","Dari sini kau bisa melihat bunga di seberang danau."],
 ["depot","Karsa","Jalur timur membawa kita ke hutan."],
 ["post","Tegar","Ikuti papan di ujung selatan untuk mencapai jalur luar."],
 ["house2","Ayu","Roti hangat sudah diantar ke tavern."],
 ["hall","Jati","Papan di dalam balai memuat kabar desa."],
 ["market","Laras","Barang yang sama juga tersedia di toko Sari."],
 ["house3","Bayu","Dermaga ada di sebelah timur gazebo."],
 ["house4","Ratih","Sungai memisahkan kebun Selene dan padang timur."],
 ["house5","Wira","Dulu kami mengadakan pesta di dekat air mancur."]]

static func populate(town):
	for i in PEOPLE.size():
		var row = PEOPLE[i]
		var p = town.entry(row[0])+Vector2(69,48)
		if row[0]=="farm": p=town.entry("farm")+Vector2(-67,114)
		if row[0]=="pier": p+=Vector2(-105,0)
		var actor = town.interact("host",p,"Bicara · "+row[1],row[2])
		actor.name = row[1]
		actor.set_meta("site",row[0])
		actor.add_to_group("weather_resident")
		var cut := AtlasTexture.new()
		cut.atlas = preload("people.png")
		cut.region = Rect2(313*(i%4),313*(i/4),313,310)
		actor.sprite.texture = cut
		actor.sprite.scale = Vector2.ONE*0.14
		actor.sprite.offset = Vector2(0,-155)
		actor.shade.texture = cut
		actor.shade.offset = actor.sprite.offset
		actor.shade.scale *= 0.14
		if row[0]=="market":
			actor.set_meta("shop","Sari")
			actor.caption = "Berdagang · Laras"
