extends SceneTree

const Layout = preload("res://Scripts/ios_layout.gd")
const Touch = preload("res://Scripts/touch.gd")

func _initialize() -> void:
	for display in [
		[Vector2i(1334,750), Rect2i(0,0,1334,750)],
		[Vector2i(2436,1125), Rect2i(132,0,2172,1062)],
		[Vector2i(2796,1290), Rect2i(177,0,2514,1227)],
		[Vector2i(2388,1668), Rect2i(0,48,2388,1580)],
	]:
		var window := Vector2(display[0])
		var safe := Rect2(display[1])
		var usable := Layout.centered_size(window,display[0],display[1])
		var ratio := minf(usable.x/1600.,usable.y/900.)
		var offset := (window - Vector2(1600,900)*ratio)*0.5
		if not (offset+Vector2(800,450)*ratio).is_equal_approx(window*0.5):
			quit(1)
			return
		for zone in Touch.BUTTONS.values() + [Rect2(Touch.STICK-Vector2.ONE*Touch.RADIUS,Vector2.ONE*2*Touch.RADIUS)]:
			var bounds := Rect2(offset+zone.position*ratio,zone.size*ratio)
			if not safe.encloses(bounds):
				push_error("Touch outside safe area on " + str(window))
				quit(1)
				return
	print("LAYOUT PASS")
	quit()
