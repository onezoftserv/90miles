extends GutTest
## la-libreta-contesta with exactly 1 player, offline: the libreta opens with what the raft still
## takes, over the whole build and counting what is in the bag; the hint of a way off that was found
## stays there after the notice has gone; while another waits to be found it says so; at sea there is
## nothing to say; and the kinds never met are one line of the album.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")

var settings_path: String = UserTmp.path("test_la_libreta_contesta_settings.cfg")


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func test_solo_the_libreta_counts_what_the_raft_still_takes() -> void:
	var shell := _shell()
	var body := shell.session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var site := shell.session.get_node(Objective.RAFT_SITE_NAME) as BuildSite
	body.inventory.add(&"driftwood", 2)
	site.deposited[&"inner_tube"] = 2
	var line: String = shell.hud.way_out_lines()[0]
	assert_eq(line, "La balsa: 2/6 Madera de la costa, 2/2 Cámara, 0/3 Soga.")
	body.inventory.add(&"driftwood", 4)
	body.inventory.add(&"rope", 3)
	assert_eq(shell.hud.way_out_lines()[0], "Lleva to' pa' la balsa", "nothing missing: what to do with it")


func test_solo_a_way_off_that_was_found_stays_written() -> void:
	var shell := _shell()
	var routes := shell.session.get_node(WayOut.ROUTES_PATH) as IslandRoutes
	var more: String = HudText.load_default().line(&"way_out_more", "es")
	assert_true(routes.has_untold(), "the sandbar has another way off")
	assert_true(shell.hud.way_out_lines().has(more), "and the libreta says to look for it")
	for route: RouteData in routes.offered:
		var hint: String = routes.hint_of(route.id, "es")
		if route.starts_discovered or hint.is_empty():
			continue
		routes._tell_found(route.id)
		assert_true(shell.hud.way_out_lines().has(hint), "%s" % route.id)
	assert_false(routes.has_untold())
	assert_false(shell.hud.way_out_lines().has(more), "all found: nothing left to look for")


func test_solo_the_page_opens_with_it() -> void:
	var shell := _shell()
	var page := (load("res://scenes/shell/libreta_page.tscn") as PackedScene).instantiate() as LibretaPage
	add_child_autofree(page)
	page.bind(shell.session, shell.hud)
	var written := PackedStringArray()
	for label: Label in page.scroll.find_children("*", "Label", true, false):
		written.append(label.text)
	assert_eq(written[0], "Pa' salir de aquí")
	assert_true(written[1].begins_with("La balsa: "), written[1])
	assert_eq(page.album_texts(), PackedStringArray(["· Te faltan %d por ver." % AlbumKeeper.total_kinds()]))


func test_a_stranger_cannot_write_in_it() -> void:
	var shell := _shell()
	var routes := shell.session.get_node(WayOut.ROUTES_PATH) as IslandRoutes
	routes.receive_told([&"gulf_stream", 4, "no_such_route"])
	assert_true(routes.told.is_empty(), "only the host's word counts")
