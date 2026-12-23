extends "res://tests/manual/phone_tour.gd"
## toca-la-fila: every window of a run as the phone's version shows it, one after another, each with a picture
## and a tap on its second choice, and then the raft at sea:
##   xvfb-run -a -s "-screen 0 2400x1080x24" godot --path game --rendering-driver opengl3 \
##     --resolution 2400x1080 res://tests/manual/phone_windows.tscn -- --out=<folder> [--lang=en]


func tour() -> void:
	var shell: GameShell = frame.shell
	(shell.screen as TitleScreen).name_prompt.skip()
	(shell.screen as TitleScreen).solo_requested.emit()
	await FingerChecks.loaded(frame)
	WeatherManager.sky.start_at(210.0)
	await wait(1.0)
	var windows := RunWindows.new(shell)
	for which: String in RunWindows.ALL:
		var window: Control = windows.open(which)
		check(window != null, "%s opens" % which)
		if window == null:
			continue
		if which == "said":
			await wait(4.0)
		await wait(0.6)
		await shot(which)
		if window is HudHoldPanel and (window as HudHoldPanel).choice_count() > 1:
			var second: Rect2 = (window as HudHoldPanel).choice_rect(1)
			await tap(on_picture(second.get_center()))
			check(int(window.get(&"highlighted")) == 1, "%s: a tap lights the second" % which)
			check(second.size.y >= 17.0, "%s: a choice is %.0f high" % [which, second.size.y])
			await shot(which + "_second")
		windows.shut(window)
		await wait(0.2)
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	routes.departure_fittings[&"raft"] = [] as Array[StringName]
	routes.call(&"_depart", &"raft", shell.session.peer_ids())
	check(not shell.crossings.is_empty(), "the raft puts to sea")
	await wait(4.0)
	await shot("sea")
