extends GutTest
## las-botellas with exactly 1 player, offline (no hosting, no port, no second peer), through the real
## shell (npcs-dialogue "Found texts", "The bottle of notes"). The lone player lands on a reef key as
## island 3 and finds the bottle of notes beside its flotsam line; read from the inventory it opens its
## first paper (ninety miles) on the sign-note card with +10 Ánimo and stays in the bag; read again, the
## second paper (the cousin carried to Carolina) and no more Ánimo. The next reef key, island 4, holds
## no second bottle.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const REEF: StringName = &"reef_traps"
const FLOTSAM: StringName = &"flotsam_line"
const BOTTLE: StringName = &"bottle_note"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## How far (Chebyshev, in cells) from its point's anchor a page may lie: the nearest free dry cell.
const NEAR_CELLS: int = 4
const MORALE_START: float = 40.0

var settings_path: String = UserTmp.path("test_las_botellas_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(REEF, &"")


func after_each() -> void:
	for action: StringName in [&"interact", &"pause"]:
		Input.action_release(action)
	shell = null
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell for `run_seed`, still on the sandbar, the island's creatures off.
func _shell(run_seed: int) -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	var body := shell.session.body(1)
	body.player_input.enabled = false
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = run_seed
	return body


# Lands the party on `chain_id` as island number `index` (by its dressed island's hash).
func _land(chain_id: StringName, index: int) -> void:
	var chain := GameState.content.get_entry(&"chains", chain_id) as ChainData
	var island_hash: String = IslandSource.reef_island(chain, index, shell.travel.run_seed(), GameState.content).island_hash
	shell.session.travel_to(String(chain_id), index, island_hash, {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)


func _lectura() -> Lectura:
	return Lectura.of(shell.session)


# The pick-ups of `item_id` lying on the island now.
func _lying(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var pickup := node as WorldItem
		if pickup != null and pickup.item_id == item_id and not pickup.is_queued_for_deletion():
			found.append(pickup)
	return found


func _anchor(chain_id: StringName, index: int, poi_id: StringName) -> Vector2i:
	return NpcPlacement.anchor_of(FoundPages.of(shell.session)._pois(chain_id, index), poi_id)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


# One press and let go of `action`, through the engine's input like a key.
func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		event.strength = 1.0 if pressed else 0.0
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await wait_process_frames(1)


func _page(index: int) -> String:
	var text := GameState.content.get_entry(&"items", BOTTLE) as TextData
	return Lectura.page_text(text.entries[index], CoopSession.locale_of(shell.session))


func test_solo_finds_the_bottle_by_the_flotsam_line_and_reads_a_paper_at_a_time() -> void:
	var body := _shell(1)
	await _land(REEF, 3)
	assert_eq(shell.travel.history.current_id(), REEF, "on the reef key")
	var anchor: Vector2i = _anchor(REEF, 3, FLOTSAM)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the flotsam line lies on the key")
	var lying: Array[WorldItem] = _lying(BOTTLE)
	assert_eq(lying.size(), 1, "one bottle lies on the key")
	if lying.size() != 1 or anchor == NpcPlacement.NO_CELL:
		return
	assert_lte(_chebyshev(CreatureNav.cell_of(lying[0].global_position), anchor), NEAR_CELLS, "beside the flotsam line")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.global_position = lying[0].global_position
	lying[0].interactable.use(body)
	var slot_index: int = _slot_of(body, BOTTLE)
	assert_gte(slot_index, 0, "in the bag")
	if slot_index < 0:
		return
	var note := shell.hud.sign_note
	body.meters.morale = MORALE_START
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read from the inventory")
	assert_true(note.is_open(), "the sign-note card opens")
	assert_eq(note.text_shown(), _page(0), "the first paper: ninety miles")
	assert_eq(_lectura().waiting(), 0, "one paper a read")
	assert_almost_eq(body.meters.morale, MORALE_START + 10.0, 0.05, "+10 Ánimo the first time")
	assert_eq(body.inventory.count_id(BOTTLE), 1, "reading spends nothing")
	await _press(&"interact")
	assert_false(note.is_open(), "interact puts it away")
	var after_first: float = body.meters.morale
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read again")
	assert_true(note.is_open())
	assert_eq(note.text_shown(), _page(1), "the next paper: the cousin carried to Carolina")
	assert_almost_eq(body.meters.morale, after_first, 0.05, "no more Ánimo")
	await _press(&"interact")
	assert_false(note.is_open())


func test_solo_one_bottle_a_run() -> void:
	_shell(1)
	await _land(REEF, 3)
	assert_eq(_lying(BOTTLE).size(), 1, "the bottle lies on the first reef key")
	await _land(REEF, 4)
	assert_eq(shell.travel.history.current_index(), 4, "on island 4")
	assert_ne(_anchor(REEF, 4, FLOTSAM), NpcPlacement.NO_CELL, "with its own flotsam line")
	assert_eq(_lying(BOTTLE).size(), 0, "and no second bottle")
