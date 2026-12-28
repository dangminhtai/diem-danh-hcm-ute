extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	assert("--qa=check" in OS.get_cmdline_user_args())
	var g=load("res://Main.tscn").instantiate()
	root.add_child(g)
	await physics_frame
	while g.mode!="title":await process_frame
	await g.new_game()
	g.stage=6
	for k in g.Story.ORDER:g.tapes[k]=g.code[g.Story.ORDER.find(k)]
	var signed_run="--signed" in OS.get_cmdline_user_args()
	var memory="absent" if signed_run else "returned"
	g.stage=8
	g.answered="--called" in OS.get_cmdline_user_args()
	if g.answered:memory="called"
	g.restored=memory=="returned"
	g.player.reset_at(Vector3(-30.64,.073,129.85),PI)
	var gate=g.player.position
	g.direct_events()
	assert(g.mode=="play" and g.follow==memory and g.player.position==gate)
	assert(g.guide.story_target=="library" and g.player.camera.current)
	assert(g.profile.matches(g.profile.location))
	await physics_frame
	g.player.reset_at(Vector3(1.8,.1,-158.6),0.)
	for i in 8:await physics_frame
	print("DOOR ",g.find_target(),g.player.position)
	assert(g.find_target()=="library")
	g.interact()
	for i in 6:await physics_frame
	assert(g.library.hero==g.player and g.library.d.memory==memory)
	var room=g.library
	room.panel("pause")
	var time=room.d.time
	g.command("settings")
	assert(room.mode=="settings")
	g.change_option("brightness",1)
	g.change_option("reduced",1)
	g.change_option("sensitivity",1)
	g.change_option("guidance",1)
	await physics_frame
	assert(room.site.weather.exposure==g.settings.brightness and room.hero.sense==g.settings.sense)
	assert(room.record.gentle and room.d.time==time and not room.legacy.settings.assist)
	room.back()
	assert(room.mode=="pause" and g.profile.matches(g.profile.location))
	g.command("settings")
	for id in ["brightness","reduced","sensitivity","guidance"]:g.change_option(id,-1)
	room.back()
	g.command("resume")
	assert(room.mode=="play")
	if g.answered:
		print("CONTINUITY PASS")
		quit()
		return
	g.player.reset_at(Vector3(0,.03,.8),PI)
	while g.library!=null or g.mode!="play":await process_frame
	assert(g.world.outdoor and g.profile.checkpoint.inside_before)
	g.player.reset_at(Vector3(1.8,.1,-158.6),0.)
	await physics_frame
	g.interact()
	for i in 6:await physics_frame
	assert(g.library.d.doors.has("entry"))
	g.library.action("main")
	for i in 5:await physics_frame
	g.command("continue")
	for i in 6:await physics_frame
	assert(g.library and g.library.d.doors.has("entry"))
	var test=load("res://Season2/checks.gd").new()
	root.add_child(test)
	test.g=g.library
	g.library.sim=true
	if g.library.touch and not signed_run:g.library.mobile=true
	await test.journey("signed" if signed_run else "witness")
	if g.echo.step=="window":
		var route=load("res://Scripts/tests.gd").new()
		root.add_child(route)
		route.g=g
		g.auto_walk=true
		g.simulation_active=false
		route.look(g.WINDOW)
		assert(g.find_target()=="window")
		g.interact()
		assert(g.echo.step=="entrance")
		if not await route.approach("entrance",Vector2(-.14,22.81),true):return fail("route back to A1")
		if not await route.wait_for("play",3000):return fail("lift to A11")
		assert(g.echo.step=="tape102" and g.world.props.tape102.visible)
		for item in [["tape102",7.24,13.17],["register",-7.123,13.142],["deck",-7.04,-15.573]]:
			if not await route.approach(item[0],Vector2(item[1],item[2]),true):return fail(item[0])
		assert(g.echo.step=="silence")
		route.key(KEY_F)
		g.simulation_active=true
		for i in 90:await physics_frame
		assert(g.echo.still>1.)
		route.key(KEY_ESCAPE)
		var frozen=g.echo.still
		for i in 15:await physics_frame
		assert(g.echo.still==frozen)
		route.key(KEY_ESCAPE)
		for i in 175:await physics_frame
		assert(g.echo.step=="lift")
		if not await route.approach("lift",Vector2(0,20.34),true):return fail("exit A11")
		if not await route.wait_for("play",3000):return fail("return to guard")
		if not await route.walk(Vector2(.041,96.981),true):return fail("front steps")
		if not await route.approach("guard",Vector2(-22.311,122.101),true):return fail("guard")
		assert(g.echo.step=="watch" and g.profile.matches(g.profile.location))
		print("AFTER LIBRARY PASS")
	else:return fail("no window objective")
	if not test.failures.is_empty():
		print("CONTINUITY FAIL ",test.failures)
		quit(1)
		return
	print("CONTINUITY PASS")
	quit()


func fail(why):
	print("CONTINUITY FAIL ",why)
	quit(1)
