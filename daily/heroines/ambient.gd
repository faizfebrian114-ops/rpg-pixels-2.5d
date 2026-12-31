extends Panel
const Stories=preload("stories.gd")
var who=Label.new()
var words=Label.new()
var place=Label.new()
var seen={}
var speaking_id=""
var elapsed:=0.
var topic=""

func _ready():
	hide()
	position=Vector2(34,244)
	size=Vector2(572,60)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	var border=StyleBoxFlat.new()
	border.bg_color=Color("16161ff5")
	border.border_color=Color("87694b")
	border.set_border_width_all(1)
	border.set_corner_radius_all(5)
	add_theme_stylebox_override("panel",border)
	for label in [who,place,words]:
		add_child(label)
		label.add_theme_font_size_override("font_size",16 if label==words else 14)
		label.position=Vector2(18,6)
	place.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	place.size.x=536
	place.modulate=Color("d0c5b4")
	words.position.y=29
	words.modulate=Color("fff3db")

func clear():
	hide()
	speaking_id=""
	elapsed=0.

func say(r,text):
	who.text=r.title
	who.modulate=Color(Stories.VOICES[r.id][1])
	place.text=Stories.VOICES[r.id][0]+"   ·   "+r.job[1]
	words.text=text
	show()

func update(sim,dt):
	var w=sim.world
	if w.interior or w.chart.visible or w.dialogue.active:
		clear()
		return
	if sim.social.active=="lunch":
		speaking_id=""
		elapsed=0.
		var entry=sim.social.lines[sim.social.index-1]
		say(sim.people[entry[0]],entry[1])
		return
	# A weather or world change can replace a task mid-sentence.
	if speaking_id!="" and topic!=Stories.theme(w.clock.day,w.weather.current,w.crypt_flags.has("completed")):
		clear()
	if speaking_id=="":
		hide()
		if sim.social.active!="": return
		for id in Stories.VOICES:
			var r=sim.people[id]
			if not r.moment.active or seen.get(id,0)==w.clock.day: continue
			if not sim.town.buildings[r.site].inside: continue
			if r.actor.global_position.distance_to(w.hero.global_position)>116: continue
			speaking_id=id
			topic=Stories.theme(w.clock.day,w.weather.current,w.crypt_flags.has("completed"))
			break
		# A weather or world change can replace a task mid-sentence.
	if speaking_id!="" and topic!=Stories.theme(w.clock.day,w.weather.current,w.crypt_flags.has("completed")):
		clear()
	if speaking_id=="": return
	var speaker=sim.people[speaking_id]
	if not speaker.moment.active or not sim.town.buildings[speaker.site].inside or speaker.actor.global_position.distance_to(w.hero.global_position)>130:
		clear()
		return
	elapsed+=dt
	var pair=Stories.SCENES[topic][Stories.ORDER.find(speaking_id)]
	if topic=="ink" and speaking_id=="heroine_scarlett" and w.clock.minute>=795:
		pair=["Jalur timur aman. Semua sudah kembali.","Besok kubawa peta ini dalam kotak tertutup."]
	if elapsed>=6.4:
		seen[speaking_id]=w.clock.day
		clear()
		return
	say(speaker,pair[int(elapsed>=3.2)])
