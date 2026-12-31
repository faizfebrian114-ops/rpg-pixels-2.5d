extends RefCounted

# Independent walk layer keeps the work/interaction sprite and its shadow intact.
const ORDER=["rami","danu","mira","arno","bram","giri","nara","lila","karsa","tegar","ayu","jati","laras","bayu","ratih","wira","bara","sari","ina","jaga"]
var sprite=Sprite2D.new()
var shadow:Sprite2D
var material=ShaderMaterial.new()
var row:int
var heading:=-1
var cycle:=0.0

func setup(actor,id):
	row=ORDER.find(id)
	assert(row>=0)
	sprite.texture=preload("facing.png")
	sprite.hframes=3
	sprite.vframes=20
	sprite.offset.y=-24
	actor.add_child(sprite)
	shadow=VillageArt.cast(sprite)
	material.shader=preload("stride.gdshader")
	sprite.material=material
	idle(actor)

func idle(actor):
	sprite.hide()
	shadow.hide()
	actor.sprite.show()
	actor.shade.show()
	heading=-1
	cycle=0

func advance(actor,delta:Vector2):
	if delta.is_zero_approx():
		material.set_shader_parameter("beat",0.)
		sprite.position.y=0
		return
	var dir=posmod(roundi(atan2(delta.x,delta.y)*4/PI),8)
	if dir!=heading:
		heading=dir
		actor.sprite.hide()
		actor.shade.hide()
		sprite.show()
		shadow.show()
		var angle=mini(dir,8-dir)
		var view=1 if angle==2 else (2 if angle>2 else 0)
		sprite.frame=row*3+view
		sprite.flip_h=dir>4
		shadow.frame=sprite.frame
		shadow.flip_h=sprite.flip_h
		material.set_shader_parameter("profile",view==1)
		material.set_shader_parameter("turn",2. if angle in [1,3] else 0.)
	cycle=fmod(cycle+delta.length()*TAU/32.,TAU)
	var beat=snappedf(sin(cycle),0.25)
	material.set_shader_parameter("beat",beat)
	sprite.position.y=-round(absf(beat)*1.4)
