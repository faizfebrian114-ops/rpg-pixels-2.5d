extends Node2D

# Frames are indexed within a row. Durations are in seconds.
const TASKS={
	"bara":[0,"Menempa",[[0,.36],[1,.16],[2,.28],[3,.075],[4,.12],[3,.1],[1,.12],[5,.26]]],
	"rami":[1,"Bekerja",[[0,.36],[1,.25],[2,.2],[3,.48],[4,.29],[5,.78],[4,.21],[3,.18],[2,.16],[1,.18]]],
	"laras":[2,"Berdagang",[[0,.48],[1,.35],[2,.32],[3,.38],[4,.87],[3,.23],[2,.24],[1,.19],[0,.25],[5,.65]]]
}
var resident
var body=Sprite2D.new()
var shadow
var anvil
var sequence:Array
var index:=0
var remaining:=0.0
var seen:={}
var cycles:=0
var running:=false
var old_prop:=false

func setup(r):
	resident=r
	r.actor.add_child(self)
	var config=TASKS[r.id]
	sequence=config[2]
	body.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	body.texture=preload("jobs.png")
	body.hframes=6
	body.vframes=3
	body.offset=Vector2(-2,-25)
	add_child(body)
	shadow=VillageArt.cast(body)
	if r.id=="bara":
		anvil=VillageArt.draw_at(self,"anvil",Vector2(19,18))
		move_child(anvil,0)
		body.draw.connect(sparks)
	hide()

func stop():
	if not running: return
	running=false
	hide()
	if not resident.walking:
		resident.actor.sprite.show()
		resident.actor.shade.show()
		resident.prop.visible=old_prop

func _process(dt):
	var r=resident
	if r.walking or r.tier!=0 or r.job[0]!="work" or r.job[1]!=TASKS[r.id][1] or r.actor.get_meta("talk_until",0)>Time.get_ticks_msec():
		stop()
		return
	if not running:
		index=0
		remaining=sequence[0][1]
		running=true
		r.actor.sprite.hide()
		r.actor.shade.hide()
		old_prop=r.prop.visible
		r.prop.hide()
		show()
	remaining-=dt
	while remaining<=0:
		index=(index+1)%sequence.size()
		if index==0: cycles+=1
		remaining+=sequence[index][1]
	var pose=sequence[index][0]
	body.frame=TASKS[r.id][0]*6+pose
	shadow.frame=body.frame
	if anvil: body.queue_redraw()
	seen[pose]=true

func sparks():
	if index not in [4,5]: return
	var t=0.12-remaining if index==4 else 0.22-remaining
	for velocity in [Vector2(46,-53),Vector2(63,-28),Vector2(-21,-51),Vector2(23,-74)]:
		var p=Vector2(12,-6)+velocity*t+Vector2(0,169*t*t)
		body.draw_rect(Rect2(p.round(),Vector2.ONE),Color("ffe899") if t<.09 else Color("fd8435"))
