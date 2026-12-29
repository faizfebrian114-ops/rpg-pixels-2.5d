extends Node2D

var freeze := 0.0
var shake := 0.0
var shaking := true
var camera: Camera2D

func _physics_process(dt):
	freeze = maxf(0,freeze-dt)
	shake = maxf(0,shake-32*dt)
	camera.offset = Vector2(randf_range(-shake,shake),randf_range(-shake,shake)).round() if shaking else Vector2.ZERO

func sound(key: String):
	var voice := AudioStreamPlayer.new()
	voice.stream = load("res://combat/audio/"+key+".wav")
	voice.volume_db = -9
	voice.pitch_scale = randf_range(0.92,1.06)
	add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()

func impact(foot: Vector2, amount: int, player := false):
	freeze = 0.047
	shake = 2.6 if player else 1.6
	sound("hit" if amount else "guard")
	var spark := Sprite2D.new()
	spark.texture = preload("res://combat/art/hit.png")
	spark.position = foot-Vector2(0,20)
	add_child(spark)
	var tween := spark.create_tween()
	tween.tween_property(spark,"scale",Vector2.ONE*1.42,0.12)
	tween.parallel().tween_property(spark,"modulate:a",0.0,0.16)
	tween.tween_callback(spark.queue_free)
	for i in 6:
		var chip := Sprite2D.new()
		chip.texture = spark.texture
		chip.position = spark.position
		chip.scale = Vector2.ONE*0.18
		add_child(chip)
		var f := chip.create_tween()
		f.tween_property(chip,"position",chip.position+Vector2.RIGHT.rotated(i*1.05)*randf_range(14,30),0.21)
		f.parallel().tween_property(chip,"modulate:a",0.0,0.22)
		f.tween_callback(chip.queue_free)
	var number := Label.new()
	number.text = str(amount) if amount else "BLOK"
	number.position = foot-Vector2(9,57)
	number.add_theme_font_size_override("font_size",13)
	number.add_theme_constant_override("outline_size",4)
	number.modulate = Color("ff8670") if player else Color("ffe7ac")
	add_child(number)
	var rise := number.create_tween()
	rise.tween_property(number,"position:y",number.position.y-23,0.56)
	rise.parallel().tween_property(number,"modulate:a",0.0,0.32).set_delay(0.25)
	rise.tween_callback(number.queue_free)
