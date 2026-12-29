class_name VillageArt
extends RefCounted

const WIND = preload("res://village/environment/wind.tres")

static func texture(key: String) -> Texture2D:
	var folder := "res://village/art/"
	if key.begins_with("flora/") or key.begins_with("buildings/") or key.begins_with("ground/"):
		folder = "res://v2/"
	elif key.begins_with("legacy/"):
		folder = "res://assets/environment/"
		key = key.trim_prefix("legacy/")
	return load(folder + key + ".png")

static func draw_at(root: Node, key: String, foot: Vector2, layer := 0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture(key)
	s.position = foot
	s.offset.y = -s.texture.get_height()/2.0
	s.z_index = layer
	root.add_child(s)
	return s

static func cast(s: Sprite2D) -> Sprite2D:
	var shadow := Sprite2D.new()
	shadow.texture = s.texture
	shadow.hframes = s.hframes
	shadow.vframes = s.vframes
	shadow.offset = s.offset
	shadow.modulate = Color(0.05,0.08,0.13,0.43)
	shadow.z_index = -1
	shadow.transform = Transform2D(Vector2(0.91,0),Vector2(-0.36,0.36),s.position+Vector2(3,3))
	s.add_sibling(shadow)
	return shadow

static func block(root: Node, pos: Vector2, size: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = size
	body.position = pos
	body.add_child(shape)
	root.add_child(body)
	return body

static func light(root: Node, pos: Vector2, strength := 0.6):
	var lamp := PointLight2D.new()
	var ramp := GradientTexture2D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.colors = PackedColorArray([Color.WHITE,Color.TRANSPARENT])
	ramp.fill = GradientTexture2D.FILL_RADIAL
	ramp.fill_from = Vector2(0.5,0.5)
	ramp.fill_to = Vector2(0.5,1)
	lamp.texture = ramp
	lamp.texture_scale = 2.1
	lamp.energy = strength
	lamp.color = Color("ffa356")
	lamp.position = pos
	root.add_child(lamp)
