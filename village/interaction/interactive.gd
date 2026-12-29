class_name VillageInteractive
extends Node2D

var caption := ""
var message := ""
var sprite: Sprite2D
var blocker: StaticBody2D
var shade: Sprite2D

func setup(asset: String, title: String, response: String, size: Vector2):
	add_to_group("usable")
	caption = title
	message = response
	sprite = VillageArt.draw_at(self,asset,Vector2.ZERO)
	shade = VillageArt.cast(sprite)
	blocker = VillageArt.block(self,Vector2(0,-size.y/2),size)

func prompt() -> String:
	return caption

func use(_player: Node2D) -> String:
	return message
