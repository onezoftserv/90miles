extends GutTest
## equipment with exactly 1 player, offline, through the game shell (crafting-inventory "Gear works
## while worn" and "A squall takes a worn hat"): a solo player puts the yarey hat on with its own
## use, the strip marks it and the sun's heat on them drops; a warned squall makes them say so; the
## squall takes the worn hat out to sea and they say that too, while a hat in the bag stays; one
## taken off in time is kept. Fins slow the walk only once they are on.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const HAT: StringName = &"straw_hat"
const FINS: StringName = &"fins"
const SQUALL: StringName = &"squall"

var settings_path: String = UserTmp.path("test_equipment_solo_settings.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.stop()
	session = shell.session
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.set_physics_process(false)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.changed.emit()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


func _slot_of(id: StringName, worn: bool = false) -> int:
	for i: int in body.inventory.slots.size():
		var slot := body.inventory.slots[i]
		if slot.item_id == id and slot.worn == worn:
			return i
	return -1


func _put_on(id: StringName) -> int:
	var slot: int = _slot_of(id)
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "%s goes on by its use" % id)
	return slot


func _watch() -> WornWatch:
	return shell.hud.worn_watch


func test_one_offline_player_and_no_one_else() -> void:
	assert_eq(session.peer_ids().size(), 1)
	assert_not_null(body)
	assert_not_null(shell.hud, "the run HUD is up")
	assert_not_null(_watch(), "with its worn-gear watch")


func test_the_hat_goes_on_by_its_use_and_the_strip_marks_it() -> void:
	body.inventory.add(HAT, 1)
	var bare: float = body._meter_context().heat_factor
	var slot: int = _put_on(HAT)
	assert_true(body.inventory.slots[slot].worn)
	assert_eq(body.inventory.count_id(HAT), 1, "putting it on spends nothing")
	assert_almost_eq(body._meter_context().heat_factor, bare * 0.7, 0.0001, "the sun's heat drops by 30%")
	await wait_process_frames(2)
	var view: StripSlot = shell.hud.strip.slot_view(slot)
	assert_not_null(view)
	if view != null:
		assert_true(view.worn, "the strip marks the worn hat")
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "the same use takes it off")
	assert_false(body.inventory.slots[slot].worn)
	assert_almost_eq(body._meter_context().heat_factor, bare, 0.0001)
	await wait_process_frames(2)
	if view != null:
		assert_false(view.worn)


func test_a_squall_warned_then_falling_takes_the_worn_hat_and_leaves_the_one_in_the_bag() -> void:
	body.inventory.add(HAT, 2)
	_put_on(HAT)
	_watch().step()
	WeatherManager.sky.weather.warn_weather(SQUALL)
	_watch().step()
	assert_string_contains(_watch().last_line, "sombrero de yarey")
	assert_string_contains(_watch().last_line, "Viene la turbonada")
	var warned: String = _watch().last_line
	_watch().step()
	assert_eq(_watch().last_line, warned, "said once")
	WeatherManager.sky.weather.start_weather(SQUALL)
	body._tick_meters(0.1)
	assert_eq(body.inventory.count_id(HAT), 1, "the squall took the worn one")
	assert_eq(_slot_of(HAT, true), -1, "nothing worn is left")
	assert_gt(_slot_of(HAT), -1, "the one in the bag stays")
	_watch().step()
	assert_string_contains(_watch().last_line, "Se lo llevó la turbonada")
	assert_string_contains(_watch().last_line, "sombrero de yarey")


func test_a_hat_taken_off_in_time_is_kept() -> void:
	body.inventory.add(HAT, 1)
	var slot: int = _put_on(HAT)
	_watch().step()
	WeatherManager.sky.weather.warn_weather(SQUALL)
	_watch().step()
	var warned: String = _watch().last_line
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "off it comes")
	_watch().step()
	WeatherManager.sky.weather.start_weather(SQUALL)
	body._tick_meters(0.1)
	_watch().step()
	assert_eq(body.inventory.count_id(HAT), 1, "kept")
	assert_eq(_watch().last_line, warned, "and nothing said about losing it")


func test_the_fins_slow_the_walk_only_once_they_are_on() -> void:
	body.inventory.add(FINS, 1)
	var cell: Vector2i = body.cell()
	assert_false(TerrainQuery.is_water(body.terrain.terrain_at(cell)), "the player starts on land")
	assert_almost_eq(body._worn_speed_factor(cell), 1.0, 0.0001, "in the bag they do nothing")
	_put_on(FINS)
	assert_almost_eq(body._worn_speed_factor(cell), 0.7, 0.0001, "on land they slow the walk")
