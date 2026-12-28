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
	g.conclude("returned")
	g.command("follow")
	while g.mode!="play":await process_frame
	await physics_frame
	assert(g.guide.pin==4)
	g.player.reset_at(Vector3(1.8,.1,-158.6),0.)
	for i in 8:await physics_frame
	print("DOOR ",g.find_target(),g.player.position)
	assert(g.find_target()=="library")
	g.interact()
	for i in 6:await physics_frame
	assert(g.library.hero==g.player and g.library.d.memory=="returned")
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
	g.library.d.returned=true
	g.player.reset_at(Vector3(0,.03,.8),PI)
	var cues=g.library.qlog
	while g.library or g.mode!="play":await process_frame
	assert(g.library==null and g.world.outdoor and g.profile.checkpoint.key_back)
	assert(cues[-3][0]=="radio" and cues[-2][0]=="chair" and cues[-1][0]=="window")
	print("CONTINUITY PASS")
	quit()
