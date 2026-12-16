extends GutTest
## el-diario-y-el-sobre with exactly 1 player, offline (no hosting, no port, no second peer), through
## the real shell, the mangrove key and the lighthouse key in their standard looks (npcs-dialogue
## "Found texts", "The Special Period diary", "The envelope of three generations"; crafting-inventory
## "A found page's chance"). The lone player lands on the mangrove key as island 3 and finds the diary
## beside the old camp on the hardwood hammock; read from the inventory it opens its first page on
## the sign-note card with +10 Ánimo and stays in the bag; read again, the next page and no more
## Ánimo. On a run whose roll lays the envelope beside the old camp, its five pages open one after
## another as interact puts each away; a reread is ended by pause, and by a screen. On a run whose
## roll fails there the envelope waits for the keeper's house of the lighthouse key at island 4; on a
## run whose rolls come up at both, it lies only beside the old camp.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MANGROVE: StringName = &"mangrove_maze"
const LIGHTHOUSE: StringName = &"lighthouse_caridad"
const CAMP: StringName = &"hamaca_dura"
const KEEPERS_HOUSE: StringName = &"keepers_house"
const DIARY: StringName = &"diario_periodo_especial"
const ENVELOPE: StringName = &"sobre_tres_generaciones"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
## How far (Chebyshev, in cells) from its point's anchor a page may lie: the nearest free dry cell.
const NEAR_CELLS: int = 4
const MORALE_START: float = 40.0

var settings_path: String = UserTmp.path("test_el_diario_y_el_sobre_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(DayClock.DAY_START_S + 30.0)
	ChainVariants.pin(MANGROVE, &"")
	ChainVariants.pin(LIGHTHOUSE, &"")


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


# The envelope's row beside `poi_id`.
static func _row(poi_id: StringName) -> FoundPage:
	for page: FoundPage in FoundPageTable.standard().pages:
		if page != null and page.item_id == ENVELOPE and page.poi_id == poi_id:
			return page
	return null


# The first run seed whose envelope roll comes up as `at_camp` beside the old camp on island 3 and as
# `at_house` beside the keeper's house on island 4.
static func _seed(at_camp: bool, at_house: bool) -> int:
	for run_seed: int in range(1, 400):
		if FoundPages.comes_up(_row(CAMP), run_seed, 3) == at_camp and FoundPages.comes_up(_row(KEEPERS_HOUSE), run_seed, 4) == at_house:
			return run_seed
	return 0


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


func _note() -> SignNote:
	return shell.hud.sign_note


# The pick-ups of `item_id` lying on the island now.
func _lying(item_id: StringName) -> Array[WorldItem]:
	var found: Array[WorldItem] = []
	for node: Node in shell.session.pickups.get_children():
		var pickup := node as WorldItem
		if pickup != null and pickup.item_id == item_id and not pickup.is_queued_for_deletion():
			found.append(pickup)
	return found


# The anchor of `poi_id` on island `index` of `chain_id` this run, as the page layer reads it.
func _anchor(chain_id: StringName, index: int, poi_id: StringName) -> Vector2i:
	return NpcPlacement.anchor_of(FoundPages.of(shell.session)._pois(chain_id, index), poi_id)


static func _cell_of(node: Node2D) -> Vector2i:
	return CreatureNav.cell_of(node.global_position)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			return i
	return -1


# The lone player walks to the one `item_id` lying on the island and picks it up; returns its slot.
func _pick_up(body: PlayerBody, item_id: StringName) -> int:
	var lying: Array[WorldItem] = _lying(item_id)
	if lying.size() != 1:
		return -1
	body.global_position = lying[0].global_position
	lying[0].interactable.use(body)
	return _slot_of(body, item_id)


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


func _page(item_id: StringName, index: int) -> String:
	var text := GameState.content.get_entry(&"items", item_id) as TextData
	return Lectura.page_text(text.entries[index], CoopSession.locale_of(shell.session))


func test_solo_reads_the_diary_by_the_old_camp_a_day_at_a_time() -> void:
	var body := _shell(1)
	await _land(MANGROVE, 3)
	assert_eq(shell.travel.history.current_id(), MANGROVE, "on the mangrove key")
	var anchor: Vector2i = _anchor(MANGROVE, 3, CAMP)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the hardwood hammock stands")
	var lying: Array[WorldItem] = _lying(DIARY)
	assert_eq(lying.size(), 1, "one diary lies on the key")
	if lying.size() != 1 or anchor == NpcPlacement.NO_CELL:
		return
	assert_lte(_chebyshev(_cell_of(lying[0]), anchor), NEAR_CELLS, "beside the old camp")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var slot_index: int = _pick_up(body, DIARY)
	assert_gte(slot_index, 0, "in the bag")
	if slot_index < 0:
		return
	var note := _note()
	body.meters.morale = MORALE_START
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read from the inventory")
	assert_true(note.is_open(), "the sign-note card opens")
	assert_eq(note.text_shown(), _page(DIARY, 0), "its first day")
	assert_eq(_lectura().waiting(), 0, "one page a read")
	assert_almost_eq(body.meters.morale, MORALE_START + 10.0, 0.05, "+10 Ánimo the first time")
	assert_eq(body.inventory.count_id(DIARY), 1, "reading spends nothing")
	assert_true(_lectura().has_read(1, DIARY))
	await wait_process_frames(2)
	assert_true(note.is_open(), "it stays open while the reader stands still")
	await _press(&"interact")
	assert_false(note.is_open(), "interact puts it away")
	assert_false(_lectura().is_reading(), "the reading is over")
	var after_first: float = body.meters.morale
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read again")
	assert_true(note.is_open())
	assert_eq(note.text_shown(), _page(DIARY, 1), "the next day")
	assert_almost_eq(body.meters.morale, after_first, 0.05, "no more Ánimo")
	assert_eq(body.inventory.count_id(DIARY), 1, "still in the bag")


func test_solo_reads_the_envelope_through_in_order_and_pause_ends_a_reread() -> void:
	var run_seed: int = _seed(true, false)
	assert_gt(run_seed, 0, "a run seed whose roll lays the envelope beside the old camp")
	var body := _shell(run_seed)
	await _land(MANGROVE, 3)
	var anchor: Vector2i = _anchor(MANGROVE, 3, CAMP)
	var lying: Array[WorldItem] = _lying(ENVELOPE)
	assert_eq(lying.size(), 1, "the envelope lies on the key")
	assert_eq(_lying(DIARY).size(), 1, "beside the diary")
	if lying.size() != 1 or anchor == NpcPlacement.NO_CELL:
		return
	assert_lte(_chebyshev(_cell_of(lying[0]), anchor), NEAR_CELLS, "beside the old camp")
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	var slot_index: int = _pick_up(body, ENVELOPE)
	assert_gte(slot_index, 0, "in the bag")
	if slot_index < 0:
		return
	var note := _note()
	body.meters.morale = MORALE_START
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read from the inventory")
	assert_almost_eq(body.meters.morale, MORALE_START + 10.0, 0.05, "+10 Ánimo the first time")
	for page: int in 5:
		assert_true(note.is_open(), "page %d open" % (page + 1))
		assert_eq(note.text_shown(), _page(ENVELOPE, page), "page %d in its place" % (page + 1))
		assert_eq(_lectura().waiting(), 4 - page)
		await _press(&"interact")
	assert_false(note.is_open(), "the last page put away closes the envelope")
	assert_false(_lectura().is_reading())
	var after_first: float = body.meters.morale
	# A reread, ended by pause on its first page.
	assert_true(shell.session.use_for(1, slot_index, 0, 0), "read again")
	assert_eq(note.text_shown(), _page(ENVELOPE, 0), "from the first letter again")
	assert_eq(_lectura().waiting(), 4)
	await _press(&"pause")
	assert_false(note.is_open(), "pause puts the page away")
	assert_false(_lectura().is_reading(), "and ends the reading")
	assert_eq(_lectura().waiting(), 0, "the other pages are dropped")
	assert_false(shell.get_tree().paused, "the page took the pause press, not the pause menu")
	# Another, ended by a screen.
	assert_true(shell.session.use_for(1, slot_index, 0, 0))
	assert_true(note.is_open())
	note.set_screen_shown(true)
	assert_false(note.is_open(), "a screen puts the page away")
	assert_false(_lectura().is_reading())
	assert_eq(_lectura().waiting(), 0)
	note.set_screen_shown(false)
	assert_almost_eq(body.meters.morale, after_first, 0.05, "no more Ánimo")
	assert_eq(body.inventory.count_id(ENVELOPE), 1, "reading spends nothing")


func test_solo_a_failed_roll_by_the_camp_leaves_the_envelope_for_the_keepers_house() -> void:
	var run_seed: int = _seed(false, true)
	assert_gt(run_seed, 0, "a run seed whose roll fails by the old camp and comes up at the house")
	_shell(run_seed)
	await _land(MANGROVE, 3)
	assert_eq(_lying(DIARY).size(), 1, "the diary lies by the old camp")
	assert_eq(_lying(ENVELOPE).size(), 0, "no envelope on the mangrove key")
	await _land(LIGHTHOUSE, 4)
	assert_eq(shell.travel.history.current_id(), LIGHTHOUSE, "on the lighthouse key")
	var anchor: Vector2i = _anchor(LIGHTHOUSE, 4, KEEPERS_HOUSE)
	assert_ne(anchor, NpcPlacement.NO_CELL, "the keeper's house stands")
	var lying: Array[WorldItem] = _lying(ENVELOPE)
	assert_eq(lying.size(), 1, "the envelope lies on the lighthouse key")
	if lying.size() == 1 and anchor != NpcPlacement.NO_CELL:
		assert_lte(_chebyshev(_cell_of(lying[0]), anchor), NEAR_CELLS, "beside the keeper's house")


func test_solo_the_envelope_lies_once_a_run() -> void:
	var run_seed: int = _seed(true, true)
	assert_gt(run_seed, 0, "a run seed whose rolls come up at both places")
	_shell(run_seed)
	await _land(MANGROVE, 3)
	assert_eq(_lying(ENVELOPE).size(), 1, "the envelope lies by the old camp")
	await _land(LIGHTHOUSE, 4)
	assert_eq(shell.travel.history.current_id(), LIGHTHOUSE)
	assert_eq(_lying(ENVELOPE).size(), 0, "and not again at the keeper's house")
