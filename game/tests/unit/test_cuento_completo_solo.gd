extends GutTest
## cuento-completo (npcs-dialogue "The note says what the talk told", "A quarrel told whole is left for a good while",
## "A lobster in a red tide"; crossing "No bottle before the buoy") with exactly 1 player, offline (no hosting, no
## port, no second peer): what is written, promised or told again fits what this run holds.

const RAMON: StringName = &"ramon"
const MOTOR_PEOPLE: StringName = &"los_del_motor"
const COAST: StringName = &"coast_cay"
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const LOBSTER: StringName = &"ramon_la_nasa_done"
const BY_THE_BOAT: StringName = &"met_esperanza_ii_greet"
const TILE: float = 16.0
## Seeds searched for a coast cay with Ramón's cove, and for a crossing with a bottle.
const SEEDS: int = 40
const ROLLS: int = 400

var rig: PeopleRig
var shell: GameShell
var body: PlayerBody
var keeper: NpcKeeper


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cuento_completo_solo")
	rig.before()


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	rig.after()


func _open(run_seed: int = 7) -> void:
	shell = rig.shell(run_seed)
	body = shell.session.body(1)
	keeper = NpcKeeper.of(shell.session)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	assert_true(shell.session.multiplayer.get_peers().is_empty(), "no second peer")


# --- what the libreta writes of Ramón -----------------------------------------------------------------------

func _notes(of_state: StringName) -> Array[StringName]:
	var ids: Array[StringName] = []
	for line: DialogueLineData in DeathLines.from_catalog(GameState.content, &"ramon_libreta").pool(of_state):
		ids.append(line.id)
	return ids


func test_solo_met_by_his_boat_the_libreta_writes_what_he_told_there() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, SEEDS + 1):
		if run_seed == 0 and IslandRoutes.offered_ids(IslandSource.resolve(COAST, 2, candidate)["layout"]).has(&"esperanza_ii"):
			run_seed = candidate
	assert_gt(run_seed, 0)
	_open(run_seed)
	await rig.go_to(shell, 2)
	assert_eq(PeopleRig.talk(shell, RAMON)[0], &"ramon_esperanza_ii_greet_1")
	var entries: Array[Dictionary] = LibretaKeeper.of(shell.session).book().entries
	assert_has(_notes(BY_THE_BOAT), entries[-1]["id"])
	assert_eq(entries[-1]["note"], &"npc_ramon_esperanza_ii_greet")
	assert_false(String(entries[-1]["es"]).contains("Yoandri"), "a son nobody spoke of")
	var before: int = entries.size()
	await rig.go_to(shell, 3)
	PeopleRig.talk(shell, RAMON)
	entries = LibretaKeeper.of(shell.session).book().entries
	var of_ramon := entries.filter(func(entry: Dictionary) -> bool: return String(entry.get("note", "")).begins_with("npc_ramon"))
	assert_gt(entries.size(), before)
	assert_eq(of_ramon.size(), 2, "and by his traps, the line that tells of his son")
	assert_has(_notes(NpcKeeper.LIBRETA_STATE), of_ramon[-1]["id"])
	PeopleRig.talk(shell, RAMON)
	assert_eq(LibretaKeeper.of(shell.session).book().entries.size(), entries.size(), "and no more")


func test_solo_met_by_his_traps_it_writes_what_it_wrote() -> void:
	_open(33)
	await rig.go_to(shell, 3)
	keeper.last_heard = []
	var heard := PeopleRig.talk(shell, RAMON)
	assert_false(heard.is_empty())
	var last: Dictionary = LibretaKeeper.of(shell.session).book().entries[-1]
	assert_has(_notes(NpcKeeper.LIBRETA_STATE), last["id"], "%s" % [heard])
	assert_eq(last["note"], &"npc_ramon")


# 2026-12-27, la-orilla-del-cangrejo: his traps first, and then the coast cay again, where a capture takes the party back.
func test_solo_back_at_his_boat_he_is_not_written_down_as_new() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, SEEDS + 1):
		if run_seed == 0 and IslandRoutes.offered_ids(IslandSource.resolve(COAST, 2, candidate)["layout"]).has(&"esperanza_ii"):
			run_seed = candidate
	_open(run_seed)
	await rig.go_to(shell, 2)
	var libreta := LibretaKeeper.of(shell.session)
	assert_false(libreta.note(&"npc_ramon", DeathLines.from_catalog(GameState.content, &"ramon_libreta").pool(NpcKeeper.LIBRETA_STATE)[0]).is_empty(), "met by his traps")
	keeper.talk_of(RAMON).mark_met(body.get_instance_id())
	var before: int = libreta.book().entries.size()
	assert_eq(PeopleRig.talk(shell, RAMON)[0], &"ramon_esperanza_ii_greet_b_1", "he knows them")
	assert_eq(libreta.book().entries.size(), before, "and the libreta too")


# lo-que-se-dice-y-lo-que-hay: to whoever met him in another run he told no usual story there either.
func test_solo_an_old_friend_met_by_his_boat_gets_the_page_of_the_boat() -> void:
	var run_seed: int = 0
	for candidate: int in range(1, SEEDS + 1):
		if run_seed == 0 and IslandRoutes.offered_ids(IslandSource.resolve(COAST, 2, candidate)["layout"]).has(&"esperanza_ii"):
			run_seed = candidate
	_open(run_seed)
	var libreta := LibretaKeeper.of(shell.session)
	libreta.perfil.counts[Conocidos.COUNT_KEY % RAMON] = 1
	body.known_by = {RAMON: 1}
	await rig.go_to(shell, 2)
	PeopleRig.talk(shell, RAMON)
	assert_eq(libreta.book().entries[-1]["id"], &"ramon_libreta_known_bote_1")
	await rig.go_to(shell, 3)
	PeopleRig.talk(shell, RAMON)
	assert_has(_notes(NpcKeeper.LIBRETA_KNOWN_STATE), libreta.book().entries[-1]["id"], "and by his traps, the usual one")


func test_the_note_by_the_boat_is_in_both_languages_and_fits_the_card() -> void:
	for line: DialogueLineData in DeathLines.from_catalog(GameState.content, &"ramon_libreta").pool(BY_THE_BOAT):
		assert_between(line.text_es.length(), 1, 125)
		assert_between(line.text_en.length(), 1, 125)


# --- the lobster in a red tide ------------------------------------------------------------------------------

func test_solo_in_a_red_tide_he_says_what_to_do_with_the_lobster() -> void:
	_open()
	assert_false(_done().contains("marea roja"))
	assert_string_contains(_done(), "langosta")
	shell.session.run_record.set_flag(MareaRoja.FLAG)
	assert_string_contains(_done(), "marea roja")
	assert_string_contains(_done(), "langosta", "he still says what he gives")
	body.known_by = {RAMON: 1}
	assert_string_contains(_done(), "noticiero", "to an old friend, in his own words")
	for line: String in [_done()]:
		assert_false(line.contains("otro cayo"), "the next one may be a reef of the same tide")


# What Ramón says for the wood of his trap, as his talk picks it for the lone player now.
func _done() -> String:
	var talk := NpcTalk.create(GameState.content.get_entry(&"npcs", RAMON) as NpcData, GameState.content)
	var words: PackedStringArray = []
	for id: StringName in talk.state_lines(LOBSTER, body.get_instance_id(), body):
		words.append(talk.line(id).text_es)
	return " ".join(words)


func test_the_guard_looking_on_changes_nothing_of_it() -> void:
	var red: int = 0
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"ramon_talk") as DialogueData).states:
		if not String(state.state).ends_with(String(LOBSTER)):
			continue
		var words: String = ""
		for line: DialogueLineData in state.lines:
			words += line.text_es
			assert_ne(line.text_en, "")
		if words.contains("marea roja"):
			red += 1
	# un-si-es-un-si: and quietly to an old friend.
	assert_eq(red, 4, "a stranger and an old friend, each aloud and quietly")


# --- a quarrel told whole -----------------------------------------------------------------------------------

func test_solo_with_every_round_told_they_leave_it_for_a_good_while() -> void:
	_open()
	await rig.go_to(shell, 3)
	var npc := (load("res://scenes/npc/npc.tscn") as PackedScene).instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", MOTOR_PEOPLE) as NpcData
	shell.session.add_child(npc)
	npc.global_position = body.global_position + Vector2(TILE, 0.0)
	var data := BalserosData.of(MOTOR_PEOPLE)
	assert_gte(data.argue_again_s, 4.0 * data.argue_rest_s)
	var ways := keeper.talk_of(MOTOR_PEOPLE).ways(data.argue_state)
	var whole: int = ways.size() * ways[0].lines.size()
	var camp := BalserosKeeper.Camp.new()
	var at: Array[float] = []
	var clock: float = 0.0
	while at.size() <= whole and clock < 1200.0:
		var before: int = camp.argued
		keeper.balseros._step_argument(MOTOR_PEOPLE, data, camp, npc, 0.1)
		clock += 0.1
		if camp.argued != before:
			at.append(clock)
	assert_eq(at.size(), whole + 1)
	assert_almost_eq(at[ways[0].lines.size()] - at[ways[0].lines.size() - 1], data.argue_rest_s, 0.5, "between two rounds, the short rest")
	assert_almost_eq(at[whole] - at[whole - 1], data.argue_again_s, 0.5, "before the first one again, the long one")


# --- the bottle and the buoy --------------------------------------------------------------------------------

func _launch_with_a_bottle() -> Crossing:
	var raft := GameState.content.get_entry(&"routes", &"raft") as RouteData
	var piece: int = CrossingBottle.piece(CrossingTuning.standard())
	var rng := RandomNumberGenerator.new()
	for at: int in ROLLS:
		rng.seed = at
		var plan := CrossingPlan.roll(raft, DataEnums.DistanceBand.FAR, WeatherManager.sky, rng, CrossingTuning.standard(), 1, shell.travel.ramp_stage(), shell.travel.is_final_crossing(), shell.travel.journey_index())
		if plan.find_piece(piece) >= 0:
			rng.seed = at
			return Crossing.launch(shell.session, raft, [1] as Array[int], 100.0, DataEnums.DistanceBand.FAR, rng)
	return null


func test_solo_no_bottle_floats_by_on_the_way_to_the_buoy() -> void:
	var piece: int = CrossingBottle.piece(CrossingTuning.standard())
	Journey.use((load("res://tests/unit/test_la_boya_solo.gd") as GDScript).call(&"final_journey"))
	ChainVariants.pin(CHAIN, BUOY)
	_open()
	assert_false(shell.travel.is_final_crossing(), "an island is still ahead")
	assert_false(shell.travel.sand_ahead(), "of steel")
	var crossing := _launch_with_a_bottle()
	assert_not_null(crossing)
	assert_eq(crossing.plan.find_piece(piece), -1, "nobody planted a pole on a buoy")


func test_solo_on_the_way_to_the_bar_one_may() -> void:
	var piece: int = CrossingBottle.piece(CrossingTuning.standard())
	Journey.use((load("res://tests/unit/test_la_boya_solo.gd") as GDScript).call(&"final_journey"))
	ChainVariants.pin(CHAIN, &"")
	_open()
	assert_true(shell.travel.sand_ahead())
	var crossing := _launch_with_a_bottle()
	assert_not_null(crossing)
	assert_gte(crossing.plan.find_piece(piece), 0)
