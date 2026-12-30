extends RefCounted
# Stable keys are used by saves. Art indices belong to the approved portrait and sprite sets.
const PEOPLE = {
	"heroine_elysia":{
		name="Elysia", age=22, race="Manusia", role="Pendeta", personality="Pemalu dan peduli",
		bio="Merawat pelintas yang terluka di jalan barat.", lot=4, place="Gereja Rowan", art=0,
		concern=6, station=Vector2(0,-413), work=[4,5,6], stops=[Vector2(0,-439),Vector2(-38,-414),Vector2(48,-414)], heal=20,
		first="Aku Elysia. Letakkan tasmu dulu. Boleh kulihat tanganmu?",
		before="Banyak yang pulang dari hutan dengan luka kecil yang mereka abaikan.",
		after="Kau pulang dari makam Sang Raja… Tanganmu masih gemetar. Sejak kapan?",
		repeat="Aku baru mengganti air di baskom. Bagaimana keadaanmu hari ini?",
		warm="Kusisihkan bangku dekat jendela untukmu. Di sini lebih hangat.",
		options=[
			["Boleh. Ajari aku membalutnya sendiri.",2,2,"Pegang ujung kainnya. Nah, simpulnya di samping, supaya tak menekan luka."],
			["Kau sendiri sudah istirahat?",3,1,"Aku? Ah… tehnya sudah dingin lagi. Mungkin aku juga perlu duduk sebentar."],
			["Aku hanya ingin berdoa.",1,0,"Silakan. Aku akan menjaga lilinnya tetap menyala."]]},
	"heroine_scarlett":{
		name="Scarlett", age=25, race="Manusia", role="Kapten penjaga", personality="Disiplin dan kompetitif",
		bio="Memimpin patroli jalur timur.", lot=5, place="Markas Penjaga", art=1,
		concern=5, station=Vector2(0,-104), work=[4,5,6,7], stops=[Vector2(-21,-105),Vector2(-48,-79),Vector2(51,-108),Vector2(83,-75)],
		first="Scarlett, kapten penjaga. Kau berjalan sendirian? Kalau begitu, dengarkan baik-baik.",
		before="Serigala mengintai di tepi hutan. Mereka merunduk sebelum menerkam.",
		after="Kau mengalahkan The Fallen King seorang diri. Aku meragukanmu waktu itu. Penilaianku keliru.",
		repeat="Patroli baru kembali. Ada jejak serigala di jalur timur.",
		warm="Aku ingin pendapatmu sebelum mengirim patroli berikutnya. Kau tahu medan itu.",
		options=[
			["Akan kutandai jejak yang kutemukan.",3,7,"Bagus. Tandai juga arah anginnya. Itu bisa menyelamatkan anak buahku."],
			["Aku bisa menjaga diriku sendiri.",1,6,"Aku tahu. Tapi orang berikutnya yang lewat mungkin tak seberuntung dirimu."],
			["Ada saran menghadapi kerangka?",2,5,"Perhatikan bahunya. Saat pedangnya terangkat, bersiaplah mengelak ke samping."]]},
	"heroine_selene":{
		name="Selene", age=27, race="Manusia", role="Alkemis", personality="Penasaran dan suka menggoda",
		bio="Meneliti prasasti kerajaan dan reaksi mineral.", lot=6, place="Toko Alkemis", art=2,
		station=Vector2(0,-104), work=[4,5,6], stops=[Vector2(48,-91),Vector2(-52,-72),Vector2(83,-65)],
		first="Selene. Kalau mencari obat batuk, rak kedua. Kalau mencari jawaban, duduklah.",
		before="Ada tinta yang hanya terlihat di bawah cahaya bulan. Kau pernah menjumpainya?",
		after="Sejak Sang Raja tumbang, tulisan di buku ini mulai berubah. Apa yang kau lihat di makam?",
		relic="Itu Undead King's Heart! Ukirannya sama dengan segel di bukuku. Boleh kulihat dari dekat?",
		repeat="Ada halaman yang kubiarkan kosong untuk catatan perjalananmu.",
		warm="Ah, rekan penelitiku datang. Aku punya satu teka-teki lagi untukmu.",
		options=[
			["Mari kita bandingkan catatan.",3,2,"Kau membawa catatan? Akhirnya ada orang yang tak mengandalkan ingatan saja."],
			["Berapa harga sebuah jawaban?",2,6,"Satu pertanyaan yang lebih menarik. Aku cukup murah hati, kan?"],
			["Ada yang perlu kuwaspadai?",1,3,"Jangan bersihkan ukiran tua dengan air. Bekas pigmennya bisa hilang selamanya."]]}
}
const CATEGORIES = ["default","casual","dating","summer","night","festival","special"]

static func outfit(id:String) -> Dictionary:
	var art = PEOPLE[id].name.to_lower()
	return {id="default", character=id, world="res://heroines/art/"+art+".png",
		portrait="res://portraits/art/"+art+".png", expressions=[art+"_faces",art+"_extra"], requires=[]}
