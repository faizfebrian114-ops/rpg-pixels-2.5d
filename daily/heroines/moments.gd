extends Node2D

# Alternative assignments reuse a compatible set of hand poses.
const VARIANTS={
	"heroine_scarlett":["Menandai jalur bukit","Menyusun rute latihan","Memetakan makam"],
	"heroine_selene":["Menyaring air hujan","Menyuling mint","Menguji serbuk makam"],
	"heroine_elysia":["Menyiapkan doa bagi musafir","Membaca catatan paroki","Mencatat nama dari makam"]
}
const ROWS={
	"heroine_elysia":["Membaca",0,[[0,.55],[1,.28],[2,.42],[3,.92],[4,.35],[3,.65],[2,.3],[1,.2],[5,1.1],[0,.38]]],
	"heroine_scarlett":["Memeriksa laporan",1,[[0,.46],[1,.38],[2,.65],[3,.82],[2,.38],[4,.45],[1,.22],[0,.2],[5,.94],[0,.32]]],
	"heroine_selene":["Meracik ramuan",2,[[0,.45],[1,.47],[2,.6],[3,.46],[2,.24],[3,.51],[4,.42],[5,.86],[4,.33],[0,.47]]]
}
var sprite=Sprite2D.new()
var shadow
var resident
var sequence
var step:=0
var left:=0.0
var active:=false

func bind(r):
	resident=r
	sequence=ROWS[r.id][2]
	r.actor.add_child(self)
	if r.id=="heroine_selene": sprite.modulate=Color(1.16,1.12,1.18)
	sprite.texture=preload("tasks.png")
	sprite.hframes=6
	sprite.vframes=3
	sprite.offset=Vector2(2,-23)
	add_child(sprite)
	shadow=VillageArt.cast(sprite)
	shadow.modulate=r.actor.shade.modulate
	hide()

func stop():
	if not active: return
	active=false
	hide()
	resident.actor.body.show()
	resident.actor.shade.show()

func advance(dt,interrupted):
	var r=resident
	var row=ROWS[r.id]
	var fits=r.job[1]==row[0] or r.job[1] in VARIANTS[r.id]
	if interrupted or r.walking or r.tier!=0 or not fits or r.actor.action!=r.job[2] or r.job[0]!="work":
		stop()
		return
	if not active:
		active=true
		step=0
		left=sequence[step][1]
		r.actor.body.hide()
		r.actor.shade.hide()
		show()
	left-=dt
	while left<=0:
		step=(step+1)%sequence.size()
		left+=sequence[step][1]
	sprite.frame=row[1]*6+sequence[step][0]
	shadow.frame=sprite.frame
