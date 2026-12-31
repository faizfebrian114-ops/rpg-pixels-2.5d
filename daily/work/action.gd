extends Node2D

# Frames are indexed within a row. Durations are in seconds.
const TASKS={
	"bara":[0,"Menempa",[[0,.36],[1,.16],[2,.28],[3,.075],[4,.12],[3,.1],[1,.12],[5,.26]]],
	"rami":[1,"Bekerja",[[0,.36],[1,.25],[2,.2],[3,.48],[4,.29],[5,.78],[4,.21],[3,.18],[2,.16],[1,.18]]],
	"laras":[2,"Berdagang",[[0,.48],[1,.35],[2,.32],[3,.38],[4,.87],[3,.23],[2,.24],[1,.19],[0,.25],[5,.65]]]
}
# Four-pose rows share a gesture, with an individual hold time at the apex.
const CRAFTS={
	"danu":[0,"Bekerja",.72], "mira":[1,"Bekerja",.64], "arno":[2,"Bekerja",1.1],
	"bram":[3,"Bekerja",.46], "giri":[4,"Bekerja",.32], "nara":[5,"Bekerja",.74],
	"lila":[6,"Bekerja",.85], "karsa":[7,"Bekerja",.53], "tegar":[8,"Berjaga",1.3],
	"ayu":[9,"Bekerja",.24], "jati":[10,"Bekerja",1.2], "bayu":[11,"Bekerja",.5],
	"ratih":[12,"Bekerja",.27], "wira":[13,"Berjaga",1.5], "sari":[14,"Berdagang",.68],
	"ina":[15,"Melayani tamu",.58], "jaga":[16,"Berjaga",1.05]
}
var config:Array
var resident
var body=Sprite2D.new()
var shadow
var sequence:Array
var index:=0
var remaining:=0.0
var running:=false

func setup(r):
	resident=r
	r.actor.add_child(self)
	var detailed=TASKS.has(r.id)
	config=TASKS[r.id] if detailed else CRAFTS[r.id]
	sequence=config[2] if detailed else [[0,.65],[1,.38],[2,.21],[3,config[2]],[2,.24]]
	body.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	body.texture=preload("jobs.png") if detailed else preload("crafts.png")
	body.hframes=6 if detailed else 4
	body.vframes=3 if detailed else 17
	body.offset=Vector2(-2,-25)
	add_child(body)
	shadow=VillageArt.cast(body)
	if r.id=="bara":
		body.draw.connect(sparks)
	hide()

func stop():
	if not running: return
	running=false
	hide()
	if not resident.walking:
		resident.actor.sprite.show()
		resident.actor.shade.show()

func tick(dt):
	var r=resident
	var closed=r.job[1]=="Berdagang" and r.actor.get_meta("service_hours","")!=""
	var busy=r.actor.get_meta("talk_until",0)>Time.get_ticks_msec()
	var at_post=r.tier==0 and r.actor.global_position.distance_to(r.post)<1.1
	if closed or busy or not at_post or r.walking or r.job[0]!="work" or r.job[1]!=config[1]:
		stop()
		return
	if not running:
		index=0
		remaining=sequence[0][1]
		running=true
		r.actor.sprite.hide()
		r.actor.shade.hide()
		r.prop.hide()
		show()
	remaining-=dt
	while remaining<=0:
		index=(index+1)%sequence.size()
		remaining+=sequence[index][1]
	var pose=sequence[index][0]
	body.frame=config[0]*body.hframes+pose
	shadow.frame=body.frame
	if r.id=="bara": body.queue_redraw()

func sparks():
	if index not in [4,5]: return
	var t=0.12-remaining if index==4 else 0.22-remaining
	for velocity in [Vector2(46,-53),Vector2(63,-28),Vector2(-21,-51),Vector2(23,-74)]:
		var p=Vector2(12,-6)+velocity*t+Vector2(0,169*t*t)
		body.draw_rect(Rect2(p.round(),Vector2.ONE),Color("ffe899") if t<.09 else Color("fd8435"))
