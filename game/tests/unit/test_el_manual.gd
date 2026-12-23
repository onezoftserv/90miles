extends GutTest
## el-manual, with exactly 1 player, offline: on one island of the run the pages of a soaked manual
## lie in a few places and its covers on a stand; one player finds every page, puts it together
## and learns a recipe no background knows, through the taught-recipe path; and a recipe can be
## lent for a few makes ("te tiro un cabo"), each make spending one.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const SECRET_CAY: IslandLayoutData = preload("res://resources/islands/cayo_sin_norte.tres")
const FRAME_S: float = 1.0 / 60.0
const RECIPE: StringName = &"raft_amarre"
const SPOT_SEED: int = 99

var session: CoopSession
var me: PlayerBody
var tuning: ManualTuning
var words: HudText


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	tuning = ManualTuning.standard()
	words = HudText.load_default()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _keeper() -> ManualPuzzle:
	var built := IslandLayout.build(COAST_CAY)
	session.terrain = built.terrain
	me.terrain = built.terrain
	var keeper := ManualPuzzle.new()
	keeper.name = ManualPuzzle.NAME
	session.add_child(keeper)
	keeper.setup(session, built, SPOT_SEED)
	return keeper


func _hold_at(at: Vector2, seconds: float) -> void:
	me.position = at + Vector2(-5.0, 0.0)
	for i: int in roundi(seconds / FRAME_S):
		me.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
		me.advance(FRAME_S)
	me.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	me.advance(FRAME_S)


func _recipe() -> RecipeData:
	return GameState.content.get_entry(&"recipes", RECIPE) as RecipeData


func _lend_effect(uses: int) -> EffectData:
	var effect := EffectData.new()
	effect.kind = EffectData.Kind.TEACH_RECIPE
	effect.ref_id = RECIPE
	effect.param = Oficio.LEND_PARAM
	effect.count = uses
	return effect


# --- the data -----------------------------------------------------------------------------------

func test_the_manual_teaches_a_recipe_nobody_starts_with() -> void:
	assert_eq(tuning.reward.size(), 1)
	var reward: EffectData = tuning.reward[0]
	assert_eq(reward.kind, EffectData.Kind.TEACH_RECIPE)
	assert_eq(reward.target, EffectData.Target.PARTY, "the solver's party")
	var recipe := GameState.content.get_entry(&"recipes", reward.ref_id) as RecipeData
	assert_not_null(recipe)
	assert_true(recipe.taught_only)
	assert_true(Raft.is_job_recipe(recipe), "worked at the raft, so it can be used on a reef with no bench")
	assert_eq(recipe.station, RecipeData.Station.NONE)
	var mend := GameState.content.get_entry(&"recipes", &"raft_mend") as RecipeData
	assert_gt(recipe.integrity_delta, mend.integrity_delta, "worth finding")
	for id: StringName in recipe.inputs:
		assert_true(GameState.content.has_entry(&"items", id), String(id))
	assert_false(recipe.open_to(&""))
	for background: StringName in GameState.content.list_ids(&"backgrounds"):
		assert_false(recipe.open_to(background), "%s does not start with it" % background)
	assert_false(me.crafter.knows(recipe))
	assert_null(me.crafter.recipe_for(RECIPE), "the host starts no craft of it")
	var listed: bool = false
	for known: RecipeData in me.crafter.known_recipes():
		listed = listed or known.id == RECIPE
	assert_false(listed, "and the bench does not list it")


func test_one_island_of_the_run_holds_it() -> void:
	var seen: Dictionary[int, bool] = {}
	for run_seed: int in range(1, 41):
		var index: int = ManualPuzzle.island_for(tuning, run_seed)
		assert_between(index, tuning.island_min, tuning.island_max)
		assert_eq(ManualPuzzle.island_for(tuning, run_seed), index, "the same on every peer")
		seen[index] = true
	assert_gt(seen.size(), 1, "not always the same island")
	var built := IslandLayout.build(COAST_CAY)
	session.world_state["run_seed"] = 7
	var holds: int = 0
	for index: int in range(1, 7):
		var keeper := ManualPuzzle.furnish(session, built, COAST_CAY, index)
		if keeper == null:
			continue
		holds += 1
		assert_eq(index, ManualPuzzle.island_for(tuning, 7))
		session.remove_child(keeper)
		keeper.free()
	assert_eq(holds, 1)
	assert_null(ManualPuzzle.furnish(session, IslandLayout.build(SECRET_CAY), SECRET_CAY, ManualPuzzle.island_for(tuning, 7)), "never on the secret cay")


func test_the_pages_lie_apart_on_dry_land() -> void:
	var built := IslandLayout.build(COAST_CAY)
	var cells: Array[Vector2i] = ManualPuzzle.spots(built, tuning, SPOT_SEED)
	assert_eq(cells.size(), tuning.pages + 1, "the stand and every page")
	assert_eq(ManualPuzzle.spots(IslandLayout.build(COAST_CAY), tuning, SPOT_SEED), cells, "the same wherever it is worked out")
	var walk: Dictionary[Vector2i, int] = built.walk_distances_from(built.landing_cells()[0])
	assert_between(walk[cells[0]], tuning.stand_min_walk, tuning.stand_max_walk, "the stand is near the landing")
	for index: int in cells.size():
		assert_true(IslandLayout.LAND.has(built.terrain.cells[cells[index]]), "dry land")
		if index > 0:
			assert_gte(walk[cells[index]], tuning.page_min_walk, "a page is a walk away")
		for other: int in range(index + 1, cells.size()):
			assert_ne(cells[index], cells[other])
	for index: int in range(2, cells.size()):
		assert_gte(ManualPuzzle._apart(cells[index], cells[index - 1]), tuning.page_apart_tiles)
	for entry: Dictionary in built.pickups:
		assert_false(cells.has(entry["cell"]), "never on a pick-up")
	# An island with no room for it holds no manual.
	var cramped := tuning.duplicate() as ManualTuning
	cramped.page_min_walk = 100000
	assert_eq(ManualPuzzle.spots(built, cramped, SPOT_SEED).size(), 0)


# --- the puzzle ---------------------------------------------------------------------------------

func test_one_player_finds_every_page_and_learns_the_recipe() -> void:
	var keeper := _keeper()
	assert_eq(keeper.pages.size(), tuning.pages)
	watch_signals(keeper)
	watch_signals(me.crafter.oficio)
	# The stand only counts while pages are missing.
	assert_eq(keeper.stand.prompt_id_for(me), ManualStand.PROMPT_SHORT_ID)
	assert_eq(keeper.stand.prompt_target(me, "es"), "el manual (0/%d)" % tuning.pages)
	assert_eq(words.prompt_verb(ManualStand.PROMPT_SHORT_ID, "es"), "Mirar")
	_hold_at(keeper.stand.position, tuning.stand_hold_s + 0.5)
	assert_false(keeper.done)
	assert_false(me.crafter.knows(_recipe()))
	# A page takes its hold.
	_hold_at(keeper.pages[0].position, tuning.page_hold_s - 0.3)
	assert_false(keeper.pages[0].found)
	for index: int in keeper.pages.size():
		_hold_at(keeper.pages[index].position, tuning.page_hold_s + 0.3)
		assert_true(keeper.pages[index].found, "page %d" % index)
		assert_false(keeper.pages[index].enabled)
		assert_eq(keeper.found_count(), index + 1)
	assert_signal_emit_count(keeper, "progressed", tuning.pages)
	assert_eq(keeper.stand.prompt_id_for(me), ManualStand.PROMPT_ID)
	assert_eq(keeper.stand.prompt_target(me, "en"), "the manual (%d/%d)" % [tuning.pages, tuning.pages])
	assert_eq(words.prompt_verb(ManualStand.PROMPT_ID, "es"), "Armar")
	_hold_at(keeper.stand.position, tuning.stand_hold_s - 0.5)
	assert_false(keeper.done, "putting it together is a hold")
	_hold_at(keeper.stand.position, tuning.stand_hold_s + 0.5)
	assert_true(keeper.done)
	assert_signal_emit_count(keeper, "completed", 1)
	assert_true(me.crafter.knows(_recipe()), "the solver knows the recipe for the run")
	assert_true(me.crafter.oficio.has_learned(RECIPE))
	assert_signal_emitted_with_parameters(me.crafter.oficio, "learned", [RECIPE])
	assert_eq(me.crafter.oficio.uses_left(RECIPE), 0, "for good: no count")
	assert_false(keeper.stand.enabled, "once")
	assert_eq(keeper.sent_count, 0, "solo sends nothing")


# --- te tiro un cabo ----------------------------------------------------------------------------

func test_a_lent_recipe_lasts_its_makes() -> void:
	var oficio: Oficio = me.crafter.oficio
	var recipe := _recipe()
	var favour := ItemUseData.new()
	favour.effects = [_lend_effect(2)]
	assert_eq(EffectLine.text(favour, me, null, words, "es"), "Presta: Amarre marinero (2 usos)")
	assert_eq(EffectLine.text(favour, me, null, words, "en"), "Lends: Sailor's lashing (2 uses)")
	EffectApplier.apply(_lend_effect(2), me, me)
	assert_true(me.crafter.knows(recipe))
	assert_false(oficio.has_learned(RECIPE), "lent, not learned")
	assert_eq(oficio.uses_left(RECIPE), 2)
	assert_eq(Oficio.uses_mark(oficio, RECIPE), " (2)")
	assert_eq(oficio.state_list(), PackedStringArray(["raft_amarre:2"]))
	# Each mend opened on the raft is one make.
	var raft := (load("res://scenes/structures/raft.tscn") as PackedScene).instantiate() as Raft
	raft.position = Vector2(200.0, 200.0)
	session.add_child(raft)
	raft.on_built(GameState.content.get_entry(&"recipes", &"raft") as RecipeData)
	me.global_position = raft.work_point.global_position
	for made: int in 2:
		raft.integrity = 10.0
		# primero-el-remiendo: a raft too loose to sail takes any job but the plain mend with its materials only.
		assert_false(raft.open_job_for(me, me.crafter.recipe_for(RECIPE)), "no rope, and no make of the loan spent")
		me.inventory.add(&"rope", 1)
		assert_true(raft.open_job_for(me, me.crafter.recipe_for(RECIPE)), "mend %d opens" % (made + 1))
		assert_eq(oficio.uses_left(RECIPE), 1 - made)
		raft.finish_job(recipe)
		assert_almost_eq(raft.integrity, 10.0 + recipe.integrity_delta, 0.01)
	assert_false(me.crafter.knows(recipe), "the loan is over")
	assert_null(me.crafter.recipe_for(RECIPE))
	raft.integrity = 10.0
	assert_false(raft.open_job_for(me, me.crafter.recipe_for(RECIPE)), "no third mend")
	assert_eq(Oficio.uses_mark(oficio, RECIPE), "")
	assert_eq(Oficio.uses_mark(null, RECIPE), "")


func test_a_bench_craft_spends_a_loan_too() -> void:
	var oficio: Oficio = me.crafter.oficio
	var recipe := _recipe()
	assert_true(oficio.lend(RECIPE, 1))
	for id: StringName in recipe.inputs:
		me.inventory.add(id, recipe.inputs[id])
	assert_true(me.crafter._finish(recipe))
	assert_eq(oficio.uses_left(RECIPE), 0)
	assert_false(me.crafter.knows(recipe))


func test_loans_add_up_and_learning_ends_them() -> void:
	var oficio: Oficio = me.crafter.oficio
	assert_false(oficio.lend(RECIPE, 0), "no uses, no loan")
	assert_false(oficio.lend(&"no_such_recipe", 2))
	assert_false(oficio.lend(&"fire", 2), "a recipe everyone knows is not lent")
	assert_true(oficio.lend(RECIPE, 1))
	assert_true(oficio.lend(RECIPE, 2))
	assert_eq(oficio.uses_left(RECIPE), 3)
	assert_true(oficio.lend(RECIPE, 100))
	assert_eq(oficio.uses_left(RECIPE), Oficio.MAX_USES, "bounded")
	assert_true(oficio.learn(RECIPE), "a loan does not stop the run teaching it for good")
	assert_eq(oficio.uses_left(RECIPE), 0)
	assert_false(oficio.lend(RECIPE, 2), "known for good: nothing to lend")
	assert_false(oficio.spend(RECIPE))
	assert_true(me.crafter.knows(_recipe()))


func test_the_owners_copy_reads_loans_and_drops_nonsense() -> void:
	var oficio: Oficio = me.crafter.oficio
	oficio.take_state("", PackedStringArray(["raft_amarre:2", "pescado_salao", "nope:3", "raft_amarre:x", "raft_calafateo:0", "fire:2:2"]))
	assert_eq(oficio.uses_left(RECIPE), 2)
	assert_true(oficio.has_learned(&"pescado_salao"))
	assert_false(oficio.has_learned(RECIPE))
	assert_eq(oficio.uses_left(&"raft_calafateo"), 0)
	assert_eq(oficio.uses_left(&"fire"), 0)
	oficio.take_state("", PackedStringArray(["pescado_salao"]))
	assert_eq(oficio.uses_left(RECIPE), 0, "the host's word replaces the copy")


func test_tito_throws_a_line() -> void:
	var tito := TraderData.of(&"tito")
	var cabo: TradeOfferData = null
	for offer: TradeOfferData in tito.offers:
		if offer.id == &"cabo":
			cabo = offer
	assert_not_null(cabo)
	if cabo == null:
		return
	assert_true(cabo.is_favour())
	assert_eq(cabo.stock, 1)
	assert_eq(cabo.effects.size(), 1)
	var effect: EffectData = cabo.effects[0]
	assert_eq(effect.kind, EffectData.Kind.TEACH_RECIPE)
	assert_eq(effect.param, Oficio.LEND_PARAM)
	assert_between(effect.count, 1, 2, "one or two uses")
	var recipe := GameState.content.get_entry(&"recipes", effect.ref_id) as RecipeData
	assert_not_null(recipe)
	assert_true(recipe.taught_only, "something the buyer cannot make yet")
	# Applied to the buyer alone, as the trade does.
	EffectApplier.apply(effect, me, me)
	assert_eq(me.crafter.oficio.uses_left(effect.ref_id), effect.count)
