extends RefCounted

const Progress=preload("progress.gd")
const Bonds = preload("res://dialogue/bonds.gd")
const People = preload("res://dialogue/catalog.gd").PEOPLE
const Schedule = preload("res://daily/schedule.gd")
const IDS = ["heroine_elysia","heroine_scarlett","heroine_selene"]
const HOURS = [555,750,990,1155]
const WEATHER = ["clear","rain","storm"]
const GIFTS = Progress.GIFTS
const FAVORITE = ["bread","gauntlets","orc_material"]
const HELP = ["Lipat perban","Periksa perlengkapan","Pilah mineral"]
const REPLIES = {
	"gift":["Roti hangat… Boleh kusisihkan separuh untuk anak-anak di kapel?",
		"Ukurannya pas. Besok kita uji saat latihan. Jangan terlambat.",
		"Ah, besi orc! Kau ingat bahan yang kucari. Haruskah aku mulai curiga?"],
	"help":["Ujungnya dilipat ke dalam, begini… Aduh, punyaku malah terlepas. Boleh bantu sekali lagi?",
		"Kau menemukan tali yang retak itu? Bagus. Seorang penjaga bisa terluka kalau tadi kita lewatkan.",
		"Kau pisahkan serpihan birunya? Mata yang tajam. Mungkin aku perlu meminjamnya lagi."],
	"meal":["Duduklah di sini. Aku sengaja menyisakan tempat di dekat jendela.",
		"Aku sudah pesan dua porsi. Jangan salah paham, kau harus makan sebelum latihan.",
		"Supnya aman. Aku hanya bereksperimen di laboratorium… biasanya."],
	"walk":["Mari lewat kebun. Ada bunga kecil yang baru mekar pagi tadi.",
		"Kita ambil jalan panjang. Sekali ini, kita tak perlu berlomba.",
		"Kalau kau bisa menebak nama tiga tanaman di jalan, tehnya kutraktir."],
	"date":["Aku mau. Kita bisa duduk di gazebo sampai lentera menyala.",
		"Baiklah. Di dermaga, ya? Malam ini aku ingin melepas seragam patroli.",
		"Kalau ini kencan, jawabanku ya. Bawa ceritamu tentang bintang di atas danau."]
}
var bonds
var pack
var actor := 0
var day := 1
var period := 0
var sky := 0
var won := false
var id:String:
	get: return IDS[actor]
var r:Dictionary:
	get: return bonds.records[id]
var job:Array:
	get: return current_job()

func current_job():
	return Schedule.resolve(id,day,HOURS[period],WEATHER[sky],won)

static func stage(record:Dictionary) -> String:
	return Progress.stage(record,Bonds.STAGES)

func gifts():
	return GIFTS.filter(func(key): return pack.count(key)>0)

func greeting():
	if won and not r.events.has("after"): return People[id].after
	if sky==2: return ["Kau basah kuyup! Tunggu di sini sampai badai reda.","Gerbang timur kututup sampai petir berhenti. Tetap di dalam.","Guntur membuat ramuanku berpendar. Ingin lihat?"][actor]
	if period==1: return ["Sudah makan? Rotinya masih hangat.","Istirahat sebentar. Kita makan sebelum patroli berikutnya.","Kau mencium aroma kayu manis itu juga?"][actor]
	if r.trust>=18: return People[id].warm
	return People[id].repeat

func actions():
	var list=["talk","gift"]
	if job[0]=="work" and job[1]!="Berteduh": list.append("help")
	if period==1: list.append("meal")
	elif period>=2: list.append("walk")
	if Bonds.STAGES.find(r.stage)>=3 and period>=1: list.append("date")
	return list

func respond(action:String,item:="") -> String:
	if action not in actions(): return "Belum tersedia saat ini."
	var logbook=r.personal.social
	if logbook.last.get(action,0)==day:
		return "Untuk hari ini cukup dulu, ya. Besok kita lanjutkan."
	var reply=""
	var points=2
	var trust=1
	match action:
		"talk":
			reply=greeting()
			if won: r.events.after=true
		"gift":
			if item not in GIFTS or pack.find(item)<0: return "Barang ini sudah habis."
			var repeats=0
			for entry in logbook.gifts:
				if entry.item==item and day-entry.day<7: repeats+=1
			if not pack.take(pack.find(item),item): return "Barang tidak tersedia."
			points=maxi(0,(6 if item in Progress.FAVORITES[actor] else 2)>>repeats)
			trust=0
			logbook.gifts.append({item=item,day=day,points=points})
			reply=REPLIES.gift[actor] if item==FAVORITE[actor] else "Terima kasih. Aku akan menyimpannya."
			if item in Progress.GOODS and item in Progress.FAVORITES[actor]:
				reply=["Kau memilihnya untukku? Akan kusimpan di dekat meja doa.","Kau ingat hari pengangkatanku? Terima kasih. Jangan bilang reguku aku tersenyum.","Untuk penelitianku? Rupanya kau tahu cara mencuri perhatianku."][actor]
			if repeats: reply="Kau membawakan ini lagi? Yang kemarin masih kusimpan."
		"help":
			r.events.helped=true
			points=3
			trust=3
			reply=REPLIES.help[actor]
		"meal":
			if job[0]!="lunch": return "Aku belum bisa meninggalkan tugas. Kita makan lain kali."
			reply=REPLIES.meal[actor]
		"sweet":
			reply=["Aku juga menantikan hari-hari saat kau datang.","Jangan tertawa. Aku juga rindu ketika kau pergi.","Kalau kau terus tersenyum begitu, aku bisa lupa hitunganku."][actor]
		"walk","date":
			if sky<0: return "Kabutnya terlalu tebal. Kita tunggu sampai cerah."
			if sky!=0: return ["Jalan ke danau licin. Boleh kita pergi saat cerah?","Cuaca buruk. Aku tak mau kau terluka di jalan.","Aku suka hujan, tapi catatan ini tidak. Lain kali saja."][actor]
			if job[0] in ["work","drill","gate","clinic"]: return ["Masih ada yang perlu kurawat. Tunggu sampai aku selesai, ya?","Reguku masih berlatih. Temui aku setelah tugas selesai.","Kalau kutinggal sekarang, ramuan ini akan mendidih."][actor]
			if action=="date":
				r.acceptance.date=true
				logbook.dates.append({day=day,place="lake"})
			reply=REPLIES[action][actor]
	Progress.reward(r,Bonds.STAGES,day,action,points,trust)
	return reply
