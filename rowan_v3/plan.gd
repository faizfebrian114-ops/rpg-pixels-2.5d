extends RefCounted
# Stable key, public name, south threshold x/y, width, depth, access street y, use.
const SITES = [
 ["church","Gereja Rowan",78,65,14,21,73,"Ibadah dan pelayanan Elysia"],
 ["elysia","Rumah Elysia",106,66,8,7,73,"Tempat tinggal Elysia"],
 ["watch","Markas penjaga",179,64,16,11,73,"Patroli Scarlett dan latihan"],
 ["scarlett","Rumah Scarlett",213,68,8,7,73,"Tempat tinggal Scarlett"],
 ["lab","Toko alkemis",194,107,12,9,115,"Ramuan Selene dan riset"],
 ["selene","Rumah Selene",219,108,8,7,115,"Tempat tinggal Selene"],
 ["forge","Pandai besi",68,143,12,9,151,"Peralatan dan perdagangan"],
 ["store","Toko umum",185,144,12,9,151,"Persediaan ekspedisi"],
 ["inn","Tavern",214,144,14,10,151,"Penginapan dan makan"],
 ["market","Pasar",161,146,12,7,151,"Kios pedagang"],
 ["player","Rumah pemain",96,186,11,9,193,"Hunian dan halaman pribadi"],
 ["hall","Balai desa",114,146,10,7,151,"Papan informasi dan acara"],
 ["depot","Gudang",153,91,10,8,98,"Distribusi barang"],
 ["clinic","Klinik",141,146,9,7,151,"Pemulihan warga"],
 ["stable","Kandang",53,181,12,8,193,"Perawatan hewan"],
 ["pier","Dermaga",224,169,9,4,169,"Titik temu tepi danau"],
 ["farm","Ladang",25,179,10,7,193,"Hasil pertanian"],
 ["guild","Guild Raid",98,93,18,11,98,"Penerimaan dan papan guild"],
 ["gazebo","Gazebo",181,185,8,7,193,"Pertemuan di taman"],
 ["post","Pos gerbang",117,199,6,6,205,"Penjagaan akses selatan"],
 ["workshop","Bengkel",43,144,10,8,151,"Produksi pengrajin"],
 ["house1","Hunian 1",35,90,8,7,98,"Warga"],
 ["house2","Hunian 2",54,90,8,7,98,"Warga"],
 ["house3","Hunian 3",74,91,8,7,98,"Warga"],
 ["house4","Hunian 4",38,109,8,7,115,"Warga"],
 ["house5","Hunian 5",60,109,8,7,115,"Warga"],
 ["house6","Hunian 6",80,108,8,7,115,"Warga"]]
const TITLES = ["Compact Medieval Village","Organic Fantasy Village","Regional Trading Village"]
const DISTRICTS = [
 ["A","Alun-alun",128,105,103,96,51,38],["B","Perdagangan",185,126,149,120,82,38],
 ["C","Gereja",81,26,47,29,73,49],["D","Penjaga",180,26,139,29,90,49],
 ["E","Permukiman",55,79,21,76,68,44],["F","Pengrajin",53,125,23,120,62,37],
 ["G","Alkimia",200,84,169,78,62,41],["H","Rumah pemain",97,166,75,158,42,39],
 ["I","Taman & danau",181,166,154,158,87,43],["J","Gerbang",143,206,110,187,40,26]]
# Road centrelines, projected in each alternative before rasterisation.
const MAIN = [
 [[128,0],[128,98],[108,98],[108,132],[148,132],[148,98],[128,98]],
 [[128,132],[128,223]],[[21,115],[108,115]],[[148,115],[231,115]],
 [[83,151],[227,151]],[[78,73],[179,73]]]
const LOCAL = [
 [[28,73],[231,73],[255,73]],[[28,73],[28,115],[28,151],[83,151]],
 [[28,98],[108,98]],[[148,98],[172,98],[172,115]],
 [[86,73],[86,115],[89,151],[89,158],[72,158],[72,193]],
 [[162,73],[162,115]],[[228,73],[228,151],[228,161],[171,161],[171,193]],
 [[21,193],[199,193],[199,202],[234,202],[234,214]],
 [[34,151],[34,193]],[[128,205],[117,205]],[[199,151],[199,161]],
 [[54,73],[54,34],[128,34],[201,34],[201,73]],[[128,172],[155,172],[155,151]],
 [[228,151],[255,151]],[[216,161],[216,169],[224,169]]]
const ROUTES = [["watch","post"],["elysia","church","clinic"],["scarlett","watch","forge"],["selene","lab","gazebo"]]
const COLORS = ["56e1ff","ff9bd1","ff9564","c7acff"]
const EXPANSION = [[16,32,27,28],[138,177,18,12],[78,171,9,15]]
var variant:int
func _init(index:int):
	variant = index

func at(x:int,y:int) -> Vector2i:
	if variant==0:
		return Vector2i(128+roundi((x-128)*0.80),115+roundi((y-115)*0.82))
	if variant==2:
		return Vector2i(x+clampi(roundi((x-150)*0.12),0,8),y+clampi(roundi((y-131)*0.32),0,8))
	return Vector2i(x,y)

func lots() -> Dictionary:
	var result := {}
	for data in SITES:
		var door := at(data[2],data[3])
		var size := Vector2i(data[4],data[5])
		if variant==2 and data[0] in ["market","store","inn","depot"]:
			size += Vector2i(4,2)
		var box := Rect2i(door-Vector2i(size.x/2,size.y),size)
		result[data[0]] = {title=data[1],entry=door,box=box,street=at(data[2],data[6]),use=data[7]}
	return result
