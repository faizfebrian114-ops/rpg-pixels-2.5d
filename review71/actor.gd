extends Node2D
# Positive indices use the M7 rig. Negative indices are one-based ceremonial poses.
const Rig = preload("res://dungeon/king.gd")
const CLIPS = {
	"Sitting":[-1,-1,-1,-1,-1,-1,-1,-1,-1,-1],
	"Awakening":[-1,-1,-1,-1,-2,-2,-2,-2,-3,-3,-3,-4,-4,-4,-4],
	"Standing up":[-4,-4,-5,-5,-6,-6,-6,-7,-7,-8,-8,-9,-9,0],
	"Idle":Rig.CLIPS["Idle"],
	"Walk":Rig.CLIPS["Walk"],
	"Turn":[-9,-18,-18,-19,-20,-20,-21,-21,-20,-19,-18,-9],
	"Anticipation":Rig.CLIPS["Anticipation"],
	"Horizontal slash":Rig.CLIPS["Horizontal slash"],
	"Sweeping slash":[0,5,-10,-10,-10,-11,-12,-12,-13,-13,8,9,0],
	"Heavy slash":Rig.CLIPS["Heavy slash"],
	"Ground slam":Rig.CLIPS["Ground slam"],
	"Death wave":[0,-14,-14,-15,-15,-15,-16,-16,-16,-17,-17,23,9,0],
	"Summon":Rig.CLIPS["Summon"],
	"Hurt":Rig.CLIPS["Hurt"],
	"Phase transition":Rig.CLIPS["Phase transition"],
	"Recovery":[13,27,27,14,14,5,5,9,0,0],
	"Death":Rig.CLIPS["Death"]
}
const EYES = [[0,-65],[0,-72],[12,-63],[0,-70],[9,-68],[0,-86],[0,-90],[12,-85],[0,-85],[39,-56],[15,-69],[38,-48],[0,-84],[9,-76],[-1,-87],[13,-69],[16,-70],[10,-83],[0,0],[0,0],[0,0]]
var rig = Rig.new()
var extra = Sprite2D.new()
var shine = Sprite2D.new()
var shade
var clip := 0
var step := 0
var cursor := 0.0
var rate := 1.0
var running := true
var cycle := false
var effects := true
signal started(index)

func _ready():
	add_child(rig)
	extra.texture = preload("res://review71/art/ceremony.png")
	extra.hframes = 4
	extra.vframes = 6
	extra.offset.y = -64
	add_child(extra)
	shade = VillageArt.cast(extra)
	shine.texture = rig.glow.texture
	add_child(shine)
	select(0)

func select(n):
	clip = posmod(n,CLIPS.size())
	cursor = 0
	started.emit(clip)
	sample()

func advance(dt):
	var key = CLIPS.keys()[clip]
	if running: cursor += dt*rate*(6 if clip in [0,3] else 9 if clip==4 else 10)
	if cursor>=CLIPS[key].size():
		if cycle: select(clip+1)
		else: cursor = 0
	sample()

func sample():
	var name_key = CLIPS.keys()[clip]
	step = int(cursor)%CLIPS[name_key].size()
	var frame = CLIPS[name_key][step]
	rig.visible = frame>=0
	extra.visible = frame<0
	shade.visible = extra.visible
	shine.hide()
	if frame>=0:
		rig.effects = effects
		var old = Rig.CLIPS.keys().find(name_key)
		if old>=0:
			rig.sample(old,step)
		else:
			for k in Rig.CLIPS.size():
				var j = Rig.CLIPS.values()[k].find(frame)
				if j>=0:
					rig.sample(k,j)
					break
	else:
		var i = -frame-1
		extra.frame = i
		shade.frame = i
		shine.position = Vector2(EYES[i][0],EYES[i][1])
		shine.visible = effects and clip!=0 and EYES[i][1]!=0
		shine.modulate.a = minf(1,cursor/4) if clip==1 else 1.0
	queue_redraw()

func _draw():
	if effects and clip==11 and step>=6 and step<=10:
		for n in 3:
			var r = (cursor-5)*21+n*5
			draw_arc(Vector2(25,-35),r,-0.62,0.62,22,Color(0.3,0.95,1,(11-cursor)*0.13),2)
