extends Node2D

# Screen-space particles beneath the interface. No per-drop nodes.
const SIZE := Vector2(640,384)
const BUDGET := [0,86,220]
const LIGHT := [Color.WHITE,Color("acbfd6"),Color("c1d0ce"),Color("8295b3")]
var quality := 2
var seconds := 0.0
var drops := 0
var wet := 0.0
var gust := 0.0
var mist := 0.0
var dark := 0.0
var cloud:Texture2D
var seeds := PackedVector3Array()

func _ready():
	var rng := RandomNumberGenerator.new()
	rng.seed=93
	for i in BUDGET.max():
		seeds.append(Vector3(rng.randf()*640,rng.randf()*384,rng.randf_range(0.55,1.0)))
	var noise := FastNoiseLite.new()
	noise.frequency=0.017
	noise.fractal_octaves=4
	var img := noise.get_seamless_image(320,192)
	img.convert(Image.FORMAT_RGBA8)
	for y in 192:
		for x in 320:
			var edge := smoothstep(0.12,1.0,Vector2(x/160.0-1,y/96.0-1).length())
			var density := img.get_pixel(x,y).r
			img.set_pixel(x,y,Color(1,1,1,(0.14+0.52*edge)*density))
	cloud=ImageTexture.create_from_image(img)
	texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR

func update_view(mix_weights:Vector4,exposure:float,night:float,dt:float) -> Color:
	seconds+=dt
	dark=night
	gust=mix_weights.w*exposure
	wet=mix_weights.y*exposure+gust
	mist=mix_weights.z*exposure
	drops=roundi(BUDGET[quality]*(wet*0.64+gust*0.36))
	visible=exposure>0 and mix_weights.x<1.0
	if visible: queue_redraw()
	var tint:Color=LIGHT[0]*mix_weights.x+LIGHT[1]*mix_weights.y+LIGHT[2]*mix_weights.z+LIGHT[3]*mix_weights.w
	return Color.WHITE.lerp(tint,exposure*(1.0-0.48*night))

func _draw():
	if mist+wet>0:
		var haze := Color("d9ece6").lerp(Color("8294b2"),dark)
		haze.a=0.10*mist+0.045*wet
		draw_rect(Rect2(Vector2.ZERO,SIZE),haze)
		if quality>0:
			haze.a=mist+wet*0.23
			draw_texture_rect_region(cloud,Rect2(Vector2.ZERO,SIZE),Rect2(Vector2(fmod(seconds*5,320),0),SIZE/2),haze,false,false)
	for i in drops:
		var s := seeds[i]
		var fall := s.y+seconds*(354+gust*123)*s.z
		var wind := 0.18+gust*0.41
		var p := Vector2(fposmod(s.x-wind*fall,640),fmod(fall,384)).floor()
		var ink := Color(0.8,0.9,1,0.32*s.z*wet)
		draw_line(p,p+Vector2(-wind,1)*(6+gust*5)*s.z,ink)
		if i%6==0:
			var r := fmod(seconds*4+s.z*10,1)
			var base := Vector2(s.x,s.y).round()
			ink.a*=1.0-r
			draw_line(base-Vector2(2*r,r),base+Vector2(2*r,r),ink)
			draw_line(base+Vector2(2*r,-r),base,ink)
