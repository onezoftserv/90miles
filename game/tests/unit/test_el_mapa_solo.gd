extends GutTest
## el-mapa with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell on the real sandbar (ui-shell "The map page", "The map page reads and changes nothing", "The
## map key", "What the map remembers"): the run HUD keeps the map from the landing; M opens the run
## menu straight on the map with the run frozen, the page names the island and marks the player; Esc
## goes back to the menu with "Mapa" focused; M closes it all and the run goes on; M opens the map
## from another view of the menu too. The map crosses with the party and starts the coast cay blank;
## with the charts the page says so; nothing of the run changes.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const VIEW: Rect2 = Rect2(0.0, 0.0, 640.0, 360.0)
const COAST: StringName = &"coast_cay"
const CHARTS: StringName = &"charts"
## The most cells one look can see: a disk of the day's 10 tiles.
const LOOK_MOST: int = 21 * 21
const K := MapKeeper.Known

var settings_path: String = UserTmp.path("test_el_mapa_solo_settings.cfg")
var now_s: float = 0.0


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
	shell.clock = func() -> float: return now_s
	shell.seed_source = func() -> int: return 3
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _press(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	get_viewport().push_input(event)


func _keeper(shell: GameShell) -> MapKeeper:
	return shell.session.get_node_or_null(NodePath(MapKeeper.NODE_NAME)) as MapKeeper


func _name(shell: GameShell) -> String:
	return (shell.travel.island.layout as IslandLayoutData).get_display_name("es")


func _bag(body: PlayerBody) -> Array:
	var held: Array = []
	for slot: InventorySlot in body.inventory.slots:
		held.append([slot.item_id, slot.count])
	return held


func test_solo_m_opens_the_map_with_the_run_frozen_and_closes_it() -> void:
	var shell := _shell()
	await wait_process_frames(3)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.multiplayer.multiplayer_peer is OfflineMultiplayerPeer, "offline, no port")
	var keeper := _keeper(shell)
	assert_not_null(keeper, "the run HUD keeps the map from the landing")
	if keeper == null:
		return
	var body := shell.session.body(1)
	assert_eq(keeper.layout, shell.travel.island.built, "of the island the player stands on")
	assert_eq(keeper.known_at(body.cell()), K.SEEN, "the landing is seen")
	assert_between(keeper.count_known(), 2, LOOK_MOST, "and only the cells round it")
	var menu: PauseMenu = shell.hud.pause_menu
	assert_false(menu.visible)
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(2)
	assert_true(menu.visible, "M opens the run menu")
	var page := menu.view as MapPage
	assert_not_null(page, "straight on the map")
	if page == null:
		return
	assert_false(menu.frame.visible, "the buttons give way to it")
	assert_true(get_tree().paused, "the solo run is frozen under it")
	assert_true(page.can_process(), "the page runs while the run is paused")
	assert_eq(page.keeper, keeper, "the session's map")
	assert_eq(page.title_label.text, "Mapa")
	assert_eq(page.where_label.text, "%s · Lo que has visto" % _name(shell))
	var marks: Array = page.party_marks()
	assert_eq(marks.size(), 1, "one mark")
	assert_eq(marks[0][0], &"you", "the player's, in red")
	var paper: Rect2 = page.page.get_global_rect()
	assert_true(VIEW.encloses(paper), "the paper inside 640x360: %s" % paper)
	assert_true(VIEW.encloses(page.back_button.get_global_rect()))
	assert_false(paper.intersects(page.back_button.get_global_rect()), "Volver under the paper")
	assert_eq(page.page.theme_type_variation, &"PaperOver", "the sheet is the picture behind it")
	var chart := page.get_node(^"%Chart") as Control
	assert_true(paper.encloses(chart.get_global_rect()), "the chart on the paper")
	assert_true(chart.get_global_rect().has_point(chart.global_position + Vector2(marks[0][1] as Vector2i)), "the mark on the chart")
	assert_eq(get_viewport().gui_get_focus_owner(), page.back_button, "Volver focused")
	# suelta-al-caer: opened straight from play, Esc or Volver goes straight back to play.
	_press(&"ui_cancel")
	await wait_process_frames(1)
	assert_null(menu.view, "Esc closes the page")
	assert_false(menu.visible, "and the menu nobody asked for")
	assert_false(get_tree().paused, "the run goes on")
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(2)
	(menu.view as MapPage).back_button.pressed.emit()
	await wait_process_frames(1)
	assert_false(menu.visible, "Volver too")
	# The menu's Mapa opens it: Esc, back to the menu, with Mapa focused.
	assert_true(menu.open())
	menu.map_button.pressed.emit()
	await wait_process_frames(1)
	_press(&"ui_cancel")
	await wait_process_frames(1)
	assert_null(menu.view, "Esc closes the page")
	assert_true(menu.visible, "back on the menu")
	assert_eq(get_viewport().gui_get_focus_owner(), menu.map_button, "Mapa focused again")
	assert_true(get_tree().paused, "still frozen")
	# M closes it all and the run goes on.
	menu.map_button.pressed.emit()
	await wait_process_frames(1)
	assert_true(menu.view is MapPage, "Mapa opens it from the menu")
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(1)
	assert_false(menu.visible, "M closes the menu")
	assert_null(menu.view)
	assert_false(get_tree().paused, "and the run goes on")
	# From another view of the menu, M opens the map.
	assert_true(menu.open())
	menu.controls_button.pressed.emit()
	await wait_process_frames(1)
	assert_true(menu.view is ControlsCard)
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(1)
	assert_true(menu.view is MapPage, "M from the Controles card opens the map")
	_press(&"ui_cancel")
	await wait_process_frames(1)
	assert_eq(get_viewport().gui_get_focus_owner(), menu.map_button, "back on the menu with Mapa focused")
	menu.resume()
	assert_false(get_tree().paused)


func test_solo_the_map_crosses_with_the_party_and_starts_the_coast_blank() -> void:
	var shell := _shell()
	await wait_process_frames(3)
	var keeper := _keeper(shell)
	assert_not_null(keeper)
	if keeper == null:
		return
	var sandbar: IslandLayout = shell.travel.island.built
	# All the sandbar seen, as after a long stay.
	keeper.see(sandbar.size / 2, float(maxi(sandbar.size.x, sandbar.size.y)))
	assert_eq(keeper.count_known(), sandbar.size.x * sandbar.size.y, "the whole sandbar is seen")
	shell.travel.travel(COAST)
	await wait_process_frames(3)
	assert_eq(shell.travel.island.layout.id, COAST, "the party crossed to the coast cay")
	assert_eq(_keeper(shell), keeper, "the same map crosses with the party")
	keeper.step()
	assert_eq(keeper.layout, shell.travel.island.built, "a map of the coast cay")
	assert_ne(keeper.layout, sandbar)
	var body := shell.session.body(1)
	assert_eq(keeper.known_at(body.cell()), K.SEEN, "the landing is seen")
	assert_between(keeper.count_known(K.CHARTED), 2, LOOK_MOST, "and nothing but the cells round it")
	assert_false(keeper.charted)
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(2)
	var menu: PauseMenu = shell.hud.pause_menu
	var page := menu.view as MapPage
	assert_not_null(page)
	if page == null:
		return
	assert_eq(page.where_label.text, "%s · Lo que has visto" % _name(shell), "the page names the coast cay")
	menu.resume()


func test_solo_the_charts_draw_the_whole_island_and_the_map_changes_nothing() -> void:
	var shell := _shell()
	await wait_process_frames(3)
	var body := shell.session.body(1)
	body.inventory.add(CHARTS, 1)
	var keeper := _keeper(shell)
	assert_not_null(keeper)
	if keeper == null:
		return
	keeper.step()
	var built: IslandLayout = shell.travel.island.built
	assert_true(keeper.charted)
	assert_eq(keeper.count_known(K.CHARTED), built.size.x * built.size.y, "the whole sandbar is known")
	var state_before: Dictionary = shell.session.world_state.duplicate(true)
	var bag_before: Array = _bag(body)
	var menu: PauseMenu = shell.hud.pause_menu
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(2)
	var page := menu.view as MapPage
	assert_not_null(page)
	if page == null:
		return
	assert_eq(page.where_label.text, "%s · Con las cartas: la isla entera" % _name(shell))
	_press(PauseMenu.MAP_ACTION)
	await wait_process_frames(1)
	assert_false(menu.visible)
	assert_eq(shell.session.world_state, state_before, "nothing of the run changes")
	assert_eq(_bag(body), bag_before, "the charts stay in the bag")
	assert_false(FileAccess.file_exists(Perfil.path_beside(settings_path)), "the profile is not touched")
