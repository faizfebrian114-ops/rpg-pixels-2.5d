extends RefCounted
# Numeric speaker slots in SCENES follow this order, independent of dictionary ordering.
const ORDER=["heroine_scarlett","heroine_selene","heroine_elysia"]
const VOICES={
	"heroine_scarlett":["Kapten penjaga","ff9c79"],
	"heroine_selene":["Alkemis","ddb1ff"],
	"heroine_elysia":["Pendeta","ffda89"]
}
const SCENES={
	"ink":[
		["Patroli timur terlambat lagi. Mana catatan rutenya?","Tinta di bagian jembatan ini luntur…"],
		["Kapten minta tinta tahan hujan. Dua tetes saja.","Tiga tetes… kalau dia suka peta yang bersinar."],
		["Ada catatan kecil di sela buku doaku.","“Kami sudah pulang.” Syukurlah… lengkap semua."],
		[[0,"Selene, petaku menyala di dalam tas.",5],[1,"Ah. Rupanya dua tetes sudah cukup.",2],[2,"Jadi… semua penjaga sudah kembali?",0],[0,"Semua. Bahkan dari jauh mereka bisa melihatku.",2]]
	],
	"bread":[
		["Enam penjaga. Lima bungkus bekal.","Baiklah. Bagianku bisa dibagi dua."],
		["Setetes mint untuk teh sehabis patroli.","Mudah-mudahan kali ini tak ada yang bersin."],
		["Resep roti Ayu terselip di sini.","Besok kubuat satu lagi untuk kapten."],
		[[2,"Scarlett, bekalmu masih utuh?",0],[0,"Aku sudah makan. Setengah roti.",5],[1,"Setengah? Itu ukuran sampel, Kapten.",2],[2,"Ini, ambil separuh punyaku.",1]]
	],
	"fog":[
		["Dalam kabut, sungai pun tak kelihatan.","Pasang lonceng di kedua ujung jembatan."],
		["Embun pagi membuat larutan ini keruh.","Aneh. Begitu kuhangatkan, warnanya kembali."],
		["Lonceng kecil itu terdengar sampai ke sini.","Semoga mereka bisa menemukan jalan pulang."],
		[[0,"Lonceng di jembatan itu membantu.",1],[2,"Aku mendengarnya waktu berdoa.",0],[1,"Aku juga. Tepat saat aku hampir tertidur.",3]]
	],
	"wet":[
		["Air naik sampai ke batu penanda.","Tutup jalan di bantaran. Ambil jalur bukit."],
		["Air hujan untuk satu botol kecil saja.","Nah, endapannya mulai terpisah."],
		["Bangku dekat jendela basah lagi.","Akan kusisihkan selimut kering untuk tamu."]
	],
	"king":[
		["Segel kerajaan di peta ini sudah patah.","Besok kita periksa lagi pintu makam."],
		["Serbuk dari makam berubah biru saat kena cahaya.","Catat dulu. Kali ini aku tak mau menebak."],
		["Akhirnya aku bisa membaca nama di batu itu.","Malam ini akan kusebut namanya dalam doa."],
		[[1,"Tulisan di makam itu ternyata sebuah nama.",0],[0,"Nama raja?",5],[1,"Nama pemahatnya.",2],[2,"Kalau begitu, dia pun patut kita ingat.",1]]
	]
}

static func theme(day:int,weather:String,cleared:bool)->String:
	if weather in ["rain","storm"]: return "wet"
	if weather=="fog": return "fog"
	if cleared: return "king"
	return "bread" if day%2==0 else "ink"

static func lunch(key:String)->Array:
	var result=[]
	if key=="wet": return result
	for part in SCENES[key][3]:
		var id=ORDER[part[0]]
		result.append([id,part[1],part[2],VOICES[id][1]])
	return result
