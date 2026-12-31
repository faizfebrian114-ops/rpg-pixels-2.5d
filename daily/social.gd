extends RefCounted
const Remark=preload("remark.gd")
const Stories=preload("heroines/stories.gd")
const LUNCH=preload("lunch.json")
const MEETINGS=[
	["lunch",["heroine_elysia","heroine_scarlett","heroine_selene"],720,795],
	["drill",["heroine_scarlett","tegar"],885,1050],
	["market",["ayu","laras"],660,720],
	["care",["mira","bayu"],630,720]]
const LINES={
	"drill":[["heroine_scarlett","Jaga jarak. Angkat pedangmu!",7,"ffa08a"],["tegar","Siap, Kapten.",-1,"ffd78b"]],
	"market":[["ayu","Ada madu untuk roti besok?",-1,"ffd78b"],["laras","Baru datang dari kebun barat.",-1,"ffa08a"]],
	"care":[["mira","Bantu bawa perban ini, ya.",-1,"9fffd0"],["bayu","Biar kubawa ke ruang perawatan.",-1,"ffd78b"]]}
var lines=[]
var index:=0
var left:=0.0
var bubble
var active:=""
var cooldown={}
var rng=RandomNumberGenerator.new()

func _init():
	rng.randomize()
var last_check:=-1
var observed:=0

func stop():
	if is_instance_valid(bubble): bubble.queue_free()
	active=""
	lines=[]
	left=0

func update(sim,dt):
	var w=sim.world
	var now=floori(w.clock.elapsed_minutes)
	if w.interior or w.chart.visible or w.weather.current in ["rain","storm"]:
		stop()
		return
	if active=="lunch":
		for id in Stories.VOICES:
			var person=sim.people[id]
			if person.walking or person.job[0]!="lunch" or person.actor.global_position.distance_to(w.hero.position)>260:
				stop()
				return
	if lines.is_empty():
		if now==last_check: return
		last_check=now
		for e in MEETINGS:
			if w.clock.minute<e[2] or w.clock.minute>=e[3] or now<cooldown.get(e[0],0): continue
			var anchor=sim.people[e[1][0]]
			if anchor.actor.global_position.distance_to(w.hero.position)>215: continue
			var together=true
			for id in e[1]:
				var r=sim.people[id]
				if r.walking or r.actor.global_position.distance_to(anchor.actor.global_position)>132: together=false
			if not together: continue
			if e[0]=="lunch" and anchor.job[0]!="lunch": continue
			if e[0]!="lunch" and rng.randf()>0.33: continue
			active=e[0]
			if active=="lunch":
				var key=Stories.theme(w.clock.day,w.weather.current,w.crypt_flags.has("completed"))
				lines=LUNCH.data if key=="ink" and w.clock.day%3==0 else Stories.lunch(key)
			else: lines=LINES[active]
			cooldown[active]=now+180
			index=0
			observed+=1
			break
	if lines.is_empty(): return
	left-=dt
	if left>0: return
	if index>=lines.size():
		stop()
		return
	if is_instance_valid(bubble): bubble.queue_free()
	var row=lines[index]
	var r=sim.people[row[0]]
	if r.walking or r.actor.global_position.distance_to(w.hero.position)>260:
		stop()
		return
	if active!="lunch":
		bubble=Remark.new()
		r.actor.add_child(bubble)
		bubble.say(r.title,row[1],Color(row[3]))
	if r.featured: r.actor.gesture(int(row[2]))
	index+=1
	left=3.1 if active=="lunch" else 2.45
