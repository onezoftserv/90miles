extends GutTest
## el-domino with exactly 1 player, offline, through the game shell: no hosting, no port, no second peer
## (island-generation "The dominoes night"; survival-meters "A night at the dominoes table";
## weather-daynight "The night goes faster while the party sleeps"; crafting-inventory "Dealing the
## dominoes"). The run starts on the sandbar; with the dominoes' set piece pinned to stand, the lone
## player crosses to the coast cay (island 2) and finds the box 2 to 4 steps from the raft's build site,
## with the run's flag; pinned or not, the rest of the island is the same. By day the dominoes wait for
## the night, with their line; at night by a fire, alone, nobody plays. With Papo, who joins the party,
## the lone player plays the whole night at the faster pace: at dawn their Ánimo is at its ceiling, their
## energy got no night's sleep, the fish left out is gone, the sealed jaba in the bag is whole and they
## read the crabs' line. Papo straying, or frightened, ends the game; so does the fire going out. The
## sky, the rest keeper and the game are stepped by hand; the rest's rate goes to a recorder.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CICLON := preload("res://tests/unit/test_el_ciclon_solo.gd")
const S := RestKeeper.State
const N := RestKeeper.Note
const PIECE: StringName = &"dominoes_night"
const FLAG: StringName = &"set_piece:dominoes_night:laid"
const DOMINOES: StringName = &"dominoes"
const FISH: StringName = &"fish_raw"
const JABA: StringName = &"jaba_amarrada"
const COAST: StringName = &"coast_cay"
const PAPO: StringName = &"papo"
const RUN_SEED: int = 3
const LAND_S: float = 20.0
const TILE: float = 16.0
## Two in the afternoon and ten at night (DayClock: 06:00 at 0 s, 30 s an hour).
const DAY_S: float = 240.0
const TEN_PM_S: float = 480.0

var settings_path: String = UserTmp.path("test_el_domino_solo_settings.cfg")
var words: HudText = HudText.load_default()
var rest_tuning: RestTuning = RestTuning.standard()
var rates: Array[float] = []


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DAY_S)
	ChainVariants.pin(COAST, &"")
	rates.clear()


func after_each() -> void:
	Engine.time_scale = 1.0
	SetPieceSites.hold_off()
	ChainVariants.unpin_all()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell landed on the coast cay at 14:00, the dominoes pinned to stand (`pinned`) from the
# crossing on, with its creatures or not, the lone player's input and frames off, the boats held away;
# the rest keeper's and the game's frames off (the test steps them) and the rest's rate recorded. Null
# when it did not land there.
func _on_the_coast_cay(pinned: bool = true, creatures: bool = false) -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = creatures
	assert_eq(_boxes(shell), 0, "no box on the sandbar: the pin comes with the crossing")
	SetPieceSites.pin(PIECE, pinned)
	assert_eq(shell.travel.next_id(), COAST)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return _on_the_coast_now(shell), LAND_S)
	if not _on_the_coast_now(shell):
		return null
	WeatherManager.stop()
	CICLON.sky_of(shell).start_at(DAY_S)
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(3)
	body.set_physics_process(false)
	for boat: Creature in LaunchSight.boats_of(shell.session):
		boat.set_physics_process(false)
		(boat.brain as PatrolRoute).enter(PatrolRoute.State.AWAY)
	var keeper := _keeper(shell)
	if keeper != null:
		keeper.rate_sink = func(rate: float) -> void: rates.append(rate)
		keeper.set_physics_process(false)
	var game := DominoNight.of(shell.session)
	if game != null:
		game.set_physics_process(false)
	return shell


static func _on_the_coast_now(shell: GameShell) -> bool:
	return shell.travel != null and shell.travel.history.current_index() == 2 and is_instance_valid(shell.island) and shell.island.layout.chain_family == DataEnums.ChainFamily.COAST and shell.session.body(1) != null


static func _keeper(shell: GameShell) -> RestKeeper:
	return shell.session.get_node_or_null(NodePath(RestKeeper.NODE_NAME)) as RestKeeper


static func _boxes(shell: GameShell) -> int:
	var found: int = 0
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == DOMINOES and item.count > 0 and not item.is_queued_for_deletion():
			found += 1
	return found


static func _box(shell: GameShell) -> WorldItem:
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == DOMINOES and not item.is_queued_for_deletion():
			return item
	return null


static func _slot_of(body: PlayerBody, id: StringName) -> int:
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == id:
			return index
	return -1


# The lone player at the raft's build site at 22:00 with the dominoes in the bag, a lit fire a tile
# east of them. Returns the fire.
func _at_camp_at_night(shell: GameShell) -> Node2D:
	var body := shell.session.body(1)
	var site: Vector2i = shell.island.built.raft_site
	body.global_position = shell.session.to_global(IslandLayout.cell_center(site))
	body.inventory.add(DOMINOES, 1)
	var fire := Node2D.new()
	shell.session.add_child(fire)
	fire.global_position = body.global_position + Vector2(TILE, 0.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	CICLON.sky_of(shell).start_at(TEN_PM_S)
	assert_eq(shell.session.climate.phase, DataEnums.DayPhase.NIGHT, "22:00 is night")
	_keeper(shell).step(1.0)
	return fire


# Papo joins the party a tile south of the lone player and stands there, his frames off. Null when he
# did not come.
func _papo_joins(shell: GameShell) -> CompanionBody:
	var companions := CompanionKeeper.of(shell.session)
	var body := shell.session.body(1)
	companions.join_later(PAPO, body.global_position + Vector2(0.0, TILE))
	await wait_physics_frames(3)
	var papo := companions.body_of(PAPO)
	if papo == null:
		return null
	papo.set_physics_process(false)
	papo.global_position = body.global_position + Vector2(0.0, TILE)
	return papo


# The lone player deals: a use of the dominoes in the bag, through the session as the strip sends it.
func _deal(shell: GameShell) -> void:
	var body := shell.session.body(1)
	shell.session.use_item(_slot_of(body, DOMINOES), 0)


# The sky, the rest keeper and the game `seconds` on, a second at a time.
func _night(shell: GameShell, seconds: float) -> void:
	var sky: WorldSky = CICLON.sky_of(shell)
	var keeper := _keeper(shell)
	var game := DominoNight.of(shell.session)
	for i: int in roundi(seconds):
		sky.advance(1.0)
		keeper.step(1.0)
		game.step()


# Every pick-up but the box, by item and cell, the creatures by id, and the island's standing POIs.
static func _island_of(shell: GameShell) -> Dictionary:
	var found: Dictionary = {}
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id != DOMINOES:
			var key := "%s x%d @%s" % [item.item_id, item.count, SitePlacer.cell_at(item.position)]
			found[key] = int(found.get(key, 0)) + 1
	for creature: Creature in (shell.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		var key := "creature %s" % creature.data.id
		found[key] = int(found.get(key, 0)) + 1
	for id: StringName in shell.island.built.poi_cells:
		found["poi %s @%s" % [id, shell.island.built.poi_cells[id]]] = 1
	found["decor"] = shell.island.built.decor.size()
	return found


# --- the box ------------------------------------------------------------------------------------------

func test_solo_the_box_lies_at_camp_and_nothing_else_moves() -> void:
	var islands: Array[Dictionary] = []
	for pinned: bool in [false, true]:
		var shell: GameShell = await _on_the_coast_cay(pinned, true)
		assert_not_null(shell, "landed (pinned %s)" % pinned)
		if shell == null:
			return
		var flagged: bool = shell.session.run_record.has_flag(FLAG)
		assert_eq(_boxes(shell), 1 if pinned else 0, "a box only where the piece stands (pinned %s)" % pinned)
		assert_eq(flagged, pinned, "the run's flag with it")
		if pinned:
			var box := _box(shell)
			var built: IslandLayout = shell.island.built
			var cell: Vector2i = SitePlacer.cell_at(box.position) if box != null else Vector2i(-1, -1)
			var steps: int = built.walk_distances_from(built.raft_site).get(cell, -1)
			assert_true(steps >= 2 and steps <= 4, "2 to 4 walking steps from the raft's build site: %d" % steps)
			assert_true(IslandLayout.LAND.has(built.terrain.terrain_at(cell)), "on land")
		islands.append(_island_of(shell))
		shell.queue_free()
		await wait_physics_frames(2)
		SetPieceSites.hold_off()
	assert_eq(islands.size(), 2)
	if islands.size() == 2:
		assert_eq(islands[1], islands[0], "the same pick-ups, creatures and POIs")
		assert_gt(islands[0].size(), 5, "something to compare")


# --- the use ------------------------------------------------------------------------------------------

func test_solo_by_day_the_dominoes_wait_for_the_night() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	body.inventory.add(DOMINOES, 1)
	var slot: int = _slot_of(body, DOMINOES)
	assert_eq(ItemUser.check(body, slot, 0), ItemUser.Reason.CONDITION, "14:00")
	assert_eq(shell.hud.strip.refusal_line(ItemUser.Reason.CONDITION, slot, 0), "El dominó es pa' la noche, al lado de la candela.")
	_deal(shell)
	assert_eq(_keeper(shell).state_of(1), S.AWAKE, "nobody sits by day")


func test_solo_alone_by_the_fire_nobody_plays() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	_at_camp_at_night(shell)
	var keeper := _keeper(shell)
	_deal(shell)
	assert_eq(keeper.state_of(1), S.AWAKE, "on their feet")
	assert_eq(keeper.last_note, N.TABLE_NOBODY)
	assert_eq(keeper.overlay.line_shown(), "Pa' jugar dominó hace falta con quién. A solas no se juega.")
	assert_eq(shell.session.body(1).inventory.count_id(DOMINOES), 1, "the box stays in the bag")


# --- a night with Papo ----------------------------------------------------------------------------------

func test_solo_a_whole_night_with_papo() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	_at_camp_at_night(shell)
	var papo: CompanionBody = await _papo_joins(shell)
	assert_not_null(papo, "Papo joins the party")
	if papo == null:
		return
	var session := shell.session
	var body := session.body(1)
	var keeper := _keeper(shell)
	var game := DominoNight.of(session)
	body.meters.morale = 40.0
	body.meters.energy = 30.0
	var fish := session.spawn_pickup(FISH, 1, session.to_local(body.global_position) + Vector2(6.0, 0.0) * TILE)
	var sealed: Array[InventorySlot] = []
	var fish_stack := InventorySlot.new()
	fish_stack.item_id = FISH
	fish_stack.count = 1
	sealed.append(fish_stack)
	assert_true(body.inventory.add_bundle(JABA, sealed), "a sealed jaba with a fish in the bag")
	_deal(shell)
	assert_eq(keeper.state_of(1), S.DOMINO, "at the table")
	assert_eq(game.companion_id, PAPO, "with Papo")
	assert_eq(keeper.last_note, N.TABLE_SAT)
	keeper._draw_local(0.1)
	assert_eq(keeper.overlay.title_shown(), "Jugando dominó…")
	assert_eq(keeper.overlay.count_shown(), "", "a party of one: no count")
	_night(shell, 10.0)
	assert_eq(rates, [rest_tuning.table_rate] as Array[float], "the lone player at the table: the faster night")
	var left_s: float = DayClock.DAY_S - session.climate.time_of_day_s
	_night(shell, left_s + 1.0)
	assert_ne(session.climate.phase, DataEnums.DayPhase.NIGHT, "dawn")
	assert_eq(keeper.state_of(1), S.AWAKE, "the game is over")
	assert_eq(keeper.last_note, N.TABLE_PLAYED)
	assert_eq(body.meters.morale, 100.0, "Ánimo at its ceiling")
	assert_eq(body.meters.energy, 30.0, "no night's sleep for the table")
	assert_true(not is_instance_valid(fish) or fish.is_queued_for_deletion() or fish.count == 0, "the fish left out is gone")
	var jaba: int = _slot_of(body, JABA)
	assert_ne(jaba, -1, "the sealed jaba is still in the bag")
	if jaba != -1:
		assert_eq(body.inventory.slots[jaba].bundle.size(), 1, "with its fish")
	assert_true(game.said.has(DominoNight.FEAST_LINE), "the crabs' line")
	assert_string_contains(shell.hud.note_label.shown_text(), "los cangrejos se dieron banquete")
	assert_eq(rates.back(), 1.0, "the day's own pace")


func test_solo_papo_wandering_off_ends_the_game() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	_at_camp_at_night(shell)
	var papo: CompanionBody = await _papo_joins(shell)
	assert_not_null(papo)
	if papo == null:
		return
	var keeper := _keeper(shell)
	_deal(shell)
	assert_eq(keeper.state_of(1), S.DOMINO)
	_night(shell, 5.0)
	papo.global_position = shell.session.body(1).global_position + Vector2(4.5, 0.0) * TILE
	_night(shell, 1.0)
	assert_eq(keeper.state_of(1), S.DOMINO, "4.5 tiles off: still at the table")
	papo.global_position = shell.session.body(1).global_position + Vector2(6.0, 0.0) * TILE
	_night(shell, 1.0)
	assert_eq(keeper.state_of(1), S.AWAKE, "6 tiles off: the game is over")
	assert_eq(keeper.last_note, N.TABLE_BROKEN)
	keeper._draw_local(0.1)
	assert_eq(keeper.overlay.line_shown(), "Alguien se paró de la mesa. Se acabó la partida.")


func test_solo_a_frightened_papo_ends_the_game() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	_at_camp_at_night(shell)
	var papo: CompanionBody = await _papo_joins(shell)
	assert_not_null(papo)
	if papo == null:
		return
	var keeper := _keeper(shell)
	_deal(shell)
	assert_eq(keeper.state_of(1), S.DOMINO)
	var member: CompanionKeeper.Member = CompanionKeeper.of(shell.session).members[PAPO]
	member.state.afraid = true
	_night(shell, 1.0)
	assert_eq(keeper.state_of(1), S.AWAKE, "Papo got up")
	assert_eq(keeper.last_note, N.TABLE_BROKEN)
	member.state.afraid = false


func test_solo_the_fire_going_out_ends_the_game() -> void:
	var shell: GameShell = await _on_the_coast_cay()
	assert_not_null(shell)
	if shell == null:
		return
	var fire: Node2D = _at_camp_at_night(shell)
	var papo: CompanionBody = await _papo_joins(shell)
	assert_not_null(papo)
	if papo == null:
		return
	var keeper := _keeper(shell)
	_deal(shell)
	assert_eq(keeper.state_of(1), S.DOMINO)
	fire.remove_from_group(PlayerBody.FIRE_GROUP)
	_night(shell, 1.0)
	assert_eq(keeper.state_of(1), S.AWAKE)
	assert_eq(keeper.last_note, N.TABLE_DARK)
	keeper._draw_local(0.1)
	assert_eq(keeper.overlay.line_shown(), "Se apagó la candela y ya no se ven las fichas. Se acabó la partida.")
