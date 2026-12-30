extends Node

const CUES = {
	"open": [preload("audio/open.wav"), -19],
	"advance": [preload("audio/advance.wav"), -25],
	"hover": [preload("audio/hover.wav"), -29],
	"choose": [preload("audio/choose.wav"), -20],
	"bond": [preload("audio/bond.wav"), -18],
}
const ROOMS = {
	"heroine_elysia": preload("audio/chapel.wav"),
	"heroine_scarlett": preload("audio/watch.wav"),
	"heroine_selene": preload("audio/lab.wav"),
}
var cues := {}
var beds := {}
var cooldown := 0.0

func _ready():
	for key in CUES:
		var player = AudioStreamPlayer.new()
		player.stream = CUES[key][0]
		player.volume_db = CUES[key][1]
		add_child(player)
		cues[key] = player
	for id in ROOMS:
		var player = AudioStreamPlayer.new()
		var sample:AudioStreamWAV = ROOMS[id].duplicate()
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = sample.get_length() * sample.mix_rate
		player.stream = sample
		player.volume_linear = 0
		add_child(player)
		beds[id] = player

func cue(key:String):
	if key=="hover":
		if cooldown>0: return
		cooldown = 0.09
	cues[key].play()

func _process(delta):
	cooldown = maxf(0,cooldown-delta)
	var session = get_parent()
	for id in beds:
		var player:AudioStreamPlayer = beds[id]
		var inside:bool = session.places[id].home.inside and not session.world.interior
		var target := (0.063 if session.active else 0.11) if inside else 0.0
		if inside and not player.playing: player.play()
		if player.playing:
			var level := move_toward(player.volume_linear,target,delta*0.26)
			player.volume_linear = level
			if level==0: player.stop()
