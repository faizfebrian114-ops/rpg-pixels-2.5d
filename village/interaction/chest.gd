extends VillageInteractive

var opened := false

func _ready():
	setup("legacy/props/chest","Buka peti","Kamu menemukan lambang rusa tua.",Vector2(36,15))

func use(_player: Node2D) -> String:
	if opened:
		return "Peti sudah diperiksa."
	if _player.get("pack") and not _player.pack.grant({"lambang_rusa":1}): return "Tas penuh. Peti tetap tertutup."
	reveal()
	return message

func reveal():
	opened = true
	sprite.texture = VillageArt.texture("opened")
	sprite.offset.y = -19
	shade.texture = sprite.texture
	shade.offset = sprite.offset
	caption = "Periksa peti"
