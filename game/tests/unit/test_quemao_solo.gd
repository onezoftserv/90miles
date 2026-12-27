extends GutTest
## quemao with exactly 1 player, offline (no hosting, no port, no second peer), through the real shell
## on the real sandbar: a noon on open sand brings sunstroke and burns the player; the HUD shows the
## "Quemao" row with a full bar and the player says one line about it; out of the sun the bar empties;
## the next noon's sunstroke comes sooner; sábila ends the burn.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SUNBURN := DataEnums.Status.SUNBURN
const DAY := DataEnums.DayPhase.DAY

var settings_path: String = UserTmp.path("test_quemao_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A dry cell of open sand (no shade, no water) on the island the body stands on.
func _open_sand(body: PlayerBody) -> Vector2i:
	for cell: Vector2i in body.terrain.cells:
		if TerrainQuery.is_water(body.terrain.cells[cell]) or body.terrain.is_shaded(cell):
			continue
		if body.terrain.cells[cell] == DataEnums.Terrain.BEACH:
			return cell
	return Vector2i(-1, -1)


# A shaded dry cell on the island.
func _shade(body: PlayerBody) -> Vector2i:
	for cell: Vector2i in body.terrain.cells:
		if body.terrain.is_shaded(cell) and not TerrainQuery.is_water(body.terrain.cells[cell]):
			return cell
	return Vector2i(-1, -1)


func _tick(body: PlayerBody, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0001:
		var step: float = minf(left, 0.5)
		body.meters.tick(step, body._meter_context())
		left -= step


func test_solo_a_noon_burns_the_bar_empties_and_sabila_cures() -> void:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	var session: CoopSession = shell.session
	assert_eq(session.peer_ids().size(), 1, "exactly one player")
	var body := session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	WeatherManager.stop()
	var voices := shell.hud.meter_voices
	assert_not_null(voices)
	voices.tick(voices.tuning.settle_s + 0.1)
	watch_signals(voices)
	var sand: Vector2i = _open_sand(body)
	var shade: Vector2i = _shade(body)
	assert_ne(sand, Vector2i(-1, -1), "the sandbar has open sand")
	assert_ne(shade, Vector2i(-1, -1), "and shade")
	# Noon on open sand: sunstroke after 134 s, and the burn with it.
	body.position = IslandLayout.cell_center(sand)
	body.climate.phase = DAY
	body.climate.midday = true
	body.climate.heat_factor = 1.0
	body.meters.heat = 0.0
	_tick(body, 130.0)
	assert_false(body.meters.has_status(SUNBURN), "not before the mark")
	_tick(body, 5.0)
	assert_true(body.meters.sunstroke, "sunstroke")
	assert_true(body.meters.has_status(SUNBURN), "burnt by the sun")
	shell.hud.meters.step(0.1)
	var row := shell.hud.meters.status_row(&"burnt")
	assert_true(row.visible, "the HUD says Quemao")
	assert_almost_eq(row.fill_ratio(), 1.0, 0.01, "with a whole day on its bar")
	await wait_process_frames(3)
	assert_signal_emit_count(voices, "line_spoken", 1, "one line")
	if get_signal_emit_count(voices, "line_spoken") > 0:
		assert_eq(get_signal_parameters(voices, "line_spoken")[1], MeterVoices.SUNSTROKE_KEY, "about the stroke, which is the worse of the two")
	_hush(body)
	# Out of the sun: the stroke passes and then the burn that came with it is told (la-ultima-lectura).
	body.position = IslandLayout.cell_center(shade)
	_tick(body, 100.0)
	assert_false(body.meters.sunstroke, "the stroke has passed")
	await wait_process_frames(3)
	assert_eq(_burnt_lines(voices), 1, "and now the burn")
	_hush(body)
	# The bar empties with the day; no second line for the same burn.
	_tick(body, 260.0)
	shell.hud.meters.step(0.1)
	assert_almost_eq(row.fill_ratio(), 0.5, 0.01, "half a day later, half a bar")
	await wait_process_frames(3)
	assert_eq(_burnt_lines(voices), 1, "the same burn says nothing more")
	# The next noon's sunstroke comes a third sooner.
	body.position = IslandLayout.cell_center(sand)
	body.meters.heat = 0.0
	_tick(body, 90.0)
	assert_true(body.meters.sunstroke, "burnt, sunstroke by 90 s")
	# Sábila ends it.
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(&"aloe", 1)
	var aloe_slot: int = -1
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"aloe":
			aloe_slot = index
	assert_true(ItemUser.use(body, aloe_slot, 0), "sábila is used")
	assert_false(body.meters.has_status(SUNBURN), "and the burn is gone")
	shell.hud.meters.step(0.1)
	assert_false(row.visible, "and so is the row")


func _hush(body: PlayerBody) -> void:
	var bubble := body.get_node_or_null(^"SpeechBubble")
	if bubble != null:
		bubble.free()


func _burnt_lines(voices: MeterVoices) -> int:
	var count: int = 0
	for call: int in get_signal_emit_count(voices, "line_spoken"):
		var params: Array = get_signal_parameters(voices, "line_spoken", call)
		if params.size() > 1 and params[1] == MeterVoices.BURNT_KEY:
			count += 1
	return count
