extends "session.gd"
const Outing=preload("outing.gd")
var world
var minute:int
var resident
var in_event:=false

func bind(w,key):
	world=w
	bonds=w.bonds
	pack=w.pack
	actor=IDS.find(key)
	resident=w.life.people[key]
	var gathering=w.life.social.active
	in_event=gathering=="lunch" or (gathering=="drill" and actor==1)
	day=w.clock.day
	minute=w.clock.minute
	period=0 if minute<720 else 1 if minute<795 else 2 if minute<1080 else 3
	sky=WEATHER.find(w.weather.current)
	won=w.crypt_flags.has("completed")

func current_job():
	return resident.job

func greeting():
	if r.personal.social.has("outing"):
		return "Kita sudah sampai." if not resident.walking else "Ikuti aku. Kita bertemu di "+("dermaga." if r.personal.social.outing.kind=="date" else "taman.")
	if won and not r.events.has("after"): return People[id].after
	if world.hero.stats.hp*2<world.hero.stats.maximum:
		return ["Lukamu terbuka lagi. Duduklah sebentar, biar kuperiksa.","Kau terluka. Formasi terbaik pun tak ada gunanya jika kau pingsan.","Pucat sekali. Kau membawa ramuan penyembuh?"][actor]
	if actor==1 and not pack.gear.has("Off hand"): return "Tanpa perisai? Perhatikan jarakmu di luar gerbang."
	if actor==2 and "fallen_blade" in pack.gear.values(): return "Pedang raja itu masih bergetar. Kau juga mendengarnya?"
	if job[0]=="home": return ["Tehnya masih hangat. Silakan duduk.","Selamat datang. Abaikan laporan di mejaku.","Hati-hati dengan kristal di dekat ranjang."][actor]
	if sky<0: return "Kabutnya pekat. Jangan jauh-jauh dari jalan utama."
	if r.affection>=65 and r.trust>=30: return ["Aku berharap kau datang hari ini.","Kau datang. Bagus. Aku mulai khawatir.","Akhirnya, orang yang kutunggu."][actor]
	return super()

func actions():
	var list=["talk"]
	var history=r.personal.social
	if history.has("outing"):
		return ["finish","cancel"] if not resident.walking else ["talk","cancel"]
	if not gifts().is_empty(): list.append("gift")
	if job[0]=="work" and job[1]!="Berteduh" and not resident.walking and not (actor==1 and job[1]=="Patroli"): list.append("help")
	if period==1: list.append("meal")
	elif job[0] in ["garden","inn","herbs","square"] and minute<1200: list.append("walk")
	if Bonds.STAGES.find(r.stage)>=3 and minute>=720 and minute<1200: list.append("date")
	if Bonds.STAGES.find(r.stage)>=4 and job[0] in ["home","garden","inn","lunch"]: list.append("sweet")
	return list

func respond(action:String,item:="") -> String:
	if action not in actions(): return "Belum tersedia saat ini."
	if action=="cancel":
		r.personal.social.erase("outing")
		world.life.refresh()
		return "Baik, kita lanjutkan lain kali."
	if action=="finish": return Outing.finish(world,id)
	if action in ["walk","date"] and in_event: return "Sebentar, aku belum selesai berbicara dengan mereka."
	if action in ["walk","meal","date","sweet"] and resident.walking: return "Aku masih di jalan. Tunggu sampai aku tiba."
	if action in ["date","walk"] and sky==0 and job[0] not in ["work","drill","gate","clinic","square"]:
		if r.personal.social.last.get(action,0)==day: return "Besok kita lanjutkan, ya."
		if not Outing.start(world,id,action): return "Jalannya tertutup. Coba nanti, ya."
		return "Ayo, ikuti aku ke dermaga. Sapa aku lagi di sana." if action=="date" else "Mari ke taman. Sapa aku lagi di dekat gazebo."
	if action in ["date","walk"] and job[0]=="square": return "Aku sedang berpatroli. Temui aku setelah tugas selesai."
	if action=="meal" and job[0]=="lunch" and r.personal.social.last.get(action,0)!=day:
		if not world.housing.use("bread"): return "Bawa sepotong roti dari toko Sari untuk makan bersama."
	return super(action,item)
