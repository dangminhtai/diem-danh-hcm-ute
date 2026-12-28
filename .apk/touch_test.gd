extends SceneTree

# Drive the real controller with synthetic touches, leaving levels and saves unloaded.
const Game := preload("res://Scripts/main.gd")
var game := Game.new()
var failures := 0

func check(condition: bool, label: String) -> void:
	if not condition:
		push_error(label)
		failures += 1

func tap(id: int, point: Vector2, pressed := true) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = game.interface.off + game.interface.ratio * point
	event.pressed = pressed
	game._input(event)

func drag(id: int, point: Vector2, delta: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = game.interface.off + game.interface.ratio * point
	event.relative = delta * game.interface.ratio
	game._input(event)

func _initialize() -> void:
	game.mode = "play"
	game.qa_mode = "touch"
	game.interface.game = game
	game.interface.off = Vector2(210, 0)
	game.interface.ratio = 0.8
	game.audio.silent = true
	game.audio.streams["click"] = AudioStreamWAV.new()
	game.player.setup()
	var controls = game.touch
	tap(1, controls.STICK)
	drag(1, controls.STICK + Vector2(0, -135), Vector2(0, -135))
	check(controls.sprint and controls.direction.is_equal_approx(Vector2.UP), "sprint")
	tap(2, Vector2(950, 400))
	drag(2, Vector2(990, 380), Vector2(40, -20))
	check(game.player.rotation.y < 0 and game.player.pitch > 0 and controls.sprint, "move + aim")
	tap(3, controls.BUTTONS.lamp.get_center())
	check(not game.player.flashlight and controls.look_id == 2, "third finger lamp")
	tap(1, controls.STICK, false)
	check(controls.direction.is_zero_approx() and controls.look_id == 2, "independent release")
	tap(1, controls.BUTTONS.low.get_center())
	check(controls.crouch, "crouch")
	tap(1, controls.BUTTONS.pause.get_center())
	check(game.mode == "pause" and controls.look_id == -1 and not controls.crouch, "pause clears touches")
	game.input_delay = 0.0
	game.interface.zone("resume", 100, 400, 400, 70)
	tap(1, Vector2(150, 430))
	check(game.mode == "play", "menu hit test")
	game.input_delay = 0.0
	game.world = Game.Level.new()
	game.world.add_child(game.world.weather)
	game.world.outdoor = true
	tap(1, controls.BUTTONS.map.get_center())
	check(game.mode == "atlas" and game.atlas_page == 0, "map shortcut")
	game.input_delay = 0.0
	game.interface.zone("atlas_page", 986, 810, 239, 53)
	tap(1, Vector2(1050, 825))
	check(game.atlas_page == 1, "second map page")
	game.interface.zone("place_19", 986, 689, 533, 55)
	tap(1, Vector2(1150, 700))
	check(game.mode == "play" and game.guide.pin == 19, "last destination")
	game.input_delay = 0.0
	tap(1, controls.BUTTONS.map.get_center())
	check(game.mode == "atlas" and game.atlas_page == 1, "reopen selected page")
	game.input_delay = 0.0
	game.interface.zone("back", 1264, 810, 266, 53)
	tap(1, Vector2(1300, 825))
	check(game.mode == "play", "close map")
	game.world.free()
	game.world = null
	game.input_delay = 0.0
	tap(1, controls.BUTTONS.book.get_center())
	check(game.mode == "journal", "journal")
	game.mode = "transition"
	game.ride.time = 1.0
	tap(1, Vector2(1100, 540))
	check(game.ride.skip, "skip ride")
	game.interface.free()
	game.player.free()
	game.audio.free()
	game.menu_eye.free()
	game.free()
	if failures == 0:
		print("TOUCH PASS")
	quit(failures)
