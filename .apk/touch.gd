extends RefCounted
# Coordinates match interface.gd's 1600 x 900 canvas, including its offset on wide phones.
const STICK := Vector2(222, 659)
const RADIUS := 117.0
const BUTTONS := {
	"pause": Rect2(1400, 101, 140, 92),
	"map": Rect2(1088, 101, 138, 92),
	"book": Rect2(1244, 101, 138, 92),
	"lamp": Rect2(1390, 439, 148, 106),
	"flash": Rect2(1220, 564, 148, 116),
	"use": Rect2(1387, 567, 157, 141),
	"low": Rect2(1320, 733, 160, 106),
}
const LABELS := {"pause":"Dừng", "book":"Sổ tay", "map":"Bản đồ", "lamp":"Đèn", "flash":"Chớp", "use":"Dùng", "low":"Cúi"}
var stick_id := -1
var look_id := -1
var direction := Vector2.ZERO
var sprint := false
var crouch := false

func reset() -> void:
	stick_id = -1
	look_id = -1
	direction = Vector2.ZERO
	sprint = false
	crouch = false

func move_stick(p: Vector2) -> void:
	var delta := (p - STICK) / RADIUS
	var length := delta.length()
	direction = delta.normalized() * clampf((length - 0.12) / 0.67, 0.0, 1.0)
	sprint = length >= 1.02 and not crouch

func handle(game, event: InputEvent) -> void:
	var ui = game.interface
	var p: Vector2 = (event.position - ui.off) / ui.ratio
	if event is InputEventScreenDrag:
		if game.mode == "play":
			if event.index == stick_id:
				move_stick(p)
			elif event.index == look_id:
				game.player.aim(event.relative * 1.65 / ui.ratio)
		return
	if not event.pressed or event.canceled:
		if event.index == stick_id:
			stick_id = -1
			direction = Vector2.ZERO
			sprint = false
		if event.index == look_id:
			look_id = -1
		return
	if game.mode == "transition":
		if game.ride.time > 0.7:
			game.ride.skip = true
		return
	if game.mode != "play":
		# Reuse menu hit testing, including +/- settings, keypad and breaker switches.
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = event.position
		game._input(click)
		return
	for action in BUTTONS:
		if action == "map" and not ui.game.library and (not game.world or not game.world.outdoor or game.player.hidden):
			continue
		if BUTTONS[action].has_point(p):
			if game.input_delay > 0.0:
				return
			match action:
				"pause": game.back_out()
				"map": game.command("campus")
				"book": game.command("journal")
				"use": game.interact()
				"flash": game.flash()
				"lamp":
					var toggle := InputEventKey.new()
					toggle.keycode = KEY_F
					toggle.pressed = true
					game._input(toggle)
				"low":
					crouch = not crouch
					if crouch:
						sprint = false
			return
	if stick_id == -1 and p.distance_to(STICK) < RADIUS * 1.55:
		stick_id = event.index
		move_stick(p)
	elif look_id == -1 and p.x >= 600.0:
		look_id = event.index

func draw(ui) -> void:
	var player = ui.game.player
	var ink := Color(0.02, 0.06, 0.06, 0.55)
	var edge := Color(0.88, 0.95, 0.91, 0.57)
	if not player.hidden:
		ui.draw_circle(STICK, RADIUS, ink)
		ui.draw_arc(STICK, RADIUS, 0, TAU, 64, ui.GOLD if sprint else edge, 3.0, true)
		ui.draw_circle(STICK + direction * 78.0, 43.0, Color(0.87, 0.92, 0.88, 0.55))
		ui.center("CHẠY" if sprint else "Kéo xa để chạy", STICK.x, 507, 22, ui.GOLD if sprint else ui.WHITE, ui.BOLD)
		ui.rect(115, 813, 214, 6, ink)
		ui.rect(115, 813, 214 * player.energy, 6, ui.WHITE if player.energy > 0.3 else ui.RED)
	for action in BUTTONS:
		if action == "map" and not ui.game.library and (not ui.game.world or not ui.game.world.outdoor):
			continue
		if player.hidden and action not in ["pause", "book", "use"]:
			continue
		var box: Rect2 = BUTTONS[action]
		var label: String = LABELS[action]
		var active: bool = (action == "low" and crouch) or (action == "lamp" and player.flashlight)
		if action == "use":
			active = ui.game.library.focus_id!="" if ui.game.library else player.hidden or ui.game.nearest != ""
			if player.hidden:
				label = "Ra tủ"
		if action == "flash" and player.charge < 1.0:
			label = "%d s" % ceili((1.0 - player.charge) * 15.0)
		var color: Color = ui.GOLD if active else ui.WHITE
		ui.draw_rect(box, ink)
		ui.draw_rect(box, ui.GOLD if active else edge, false, 2.5)
		ui.center(label, box.get_center().x, box.get_center().y + 9, 26, color, ui.BOLD)
