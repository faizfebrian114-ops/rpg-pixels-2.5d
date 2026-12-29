extends VillageInteractive

var opened := false

func _ready():
	setup("legacy/props/chest","Buka peti","Kamu menemukan lambang rusa tua.",Vector2(36,15))

func use(_player: Node2D) -> String:
	if opened:
		return "Peti sudah diperiksa."
	opened = true
	sprite.texture = VillageArt.texture("opened")
	sprite.offset.y = -19
	shade.texture = sprite.texture
	shade.offset = sprite.offset
	caption = "Periksa peti"
	return message
