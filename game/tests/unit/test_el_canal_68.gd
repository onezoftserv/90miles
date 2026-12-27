extends GutTest
## el-canal-68 (crossing "The Miami fisherman on the Strait"; crafting-inventory "The VHF handset";
## island-generation "The buoy's lamp", "The radio in the village"; content-data "The distance band
## condition", "Flag lines", "A generator's words and switches", "The Strait's fisherman data"), with
## exactly 1 player, offline: the radio, the lamp and the fisherman's Strait as data; the distance band
## read from the island keeper (a stand-in keeper here; the real one in test_el_canal_68_solo.gd); the
## call far out that sets the flag and spends the handset, the static nearer in; a flag's line read once
## on the note row; the mast's lamp stood on the buoy, offered only with a jug in hand, burning till its
## fuel is gone, lighting the mast at night and setting its flag the first moment it burns in the dark;
## the Strait with him (no last cutter, his beat where the last stretch starts, 20 s shorter, the rest
## the same), his pages and the opening that names him, and only on the last crossing. Through the game
## shell: test_el_canal_68_solo.gd; host and client: test_el_canal_68_net.gd.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NOTE_SCENE: PackedScene = preload("res://scenes/ui/note_label.tscn")
const K := CrossingBeat.Kind
const BAND := DataEnums.DistanceBand
const NIGHT := DataEnums.DayPhase.NIGHT
const DAY := DataEnums.DayPhase.DAY
const RADIO: StringName = &"vhf"
const FUEL: StringName = &"bidon"
const RADIO_FLAG: StringName = &"pescador_radio"
const LAMP_FLAG: StringName = &"pescador_farol"
const CHAIN: StringName = &"final_sandbar"
const BUOY: StringName = &"boya"
const MAST: StringName = &"mastil_de_la_boya"
const LAMP_NODE: String = "Generator_mastil_de_la_boya"
const INDEX: int = 6
const BUOY_SEED: int = 1
const TILE: float = 16.0
## The village's middle house (its roof, 3x3), where the radio lies.
const MIDDLE_HOUSE: Rect2i = Rect2i(59, 30, 3, 3)

var catalog: ContentCatalog
var tuning: EstrechoTuning = EstrechoTuning.standard()
var crossing_tuning: CrossingTuning = CrossingTuning.standard()
var cutter: CutterTuning = CutterTuning.standard()
var session: CoopSession
var me: PlayerBody
var keeper: LightKeeper
var _buoy_island: GeneratedIsland = null


## A stand-in for the island keeper: what ConditionCheck and Crossing.launch ask it by method.
class StandInKeeper extends Node:
	var band: int = DataEnums.DistanceBand.COAST
	var final: bool = false

	func distance_band() -> int:
		return band

	func ramp_stage() -> int:
		return 0

	func is_final_crossing() -> bool:
		return final

	func closes_act() -> int:
		return -1


func before_all() -> void:
	catalog = GameState.content


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	ChainVariants.unpin_all()
	WeatherManager.stop()
	NetManager.leave()


# A started solo session, the lone player's input off and bag empty (the test's earlier one freed).
func _session() -> CoopSession:
	if session != null and is_instance_valid(session):
		session.free()
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false
	me.auto_advance = false
	for slot: InventorySlot in me.inventory.slots:
		slot.clear()
	return session


# The solo session with a stand-in island keeper on an island of `band`.
func _on_band(band: int, final: bool = false) -> StandInKeeper:
	_session()
	var stand_in := StandInKeeper.new()
	stand_in.name = "Travel"
	stand_in.band = band
	stand_in.final = final
	session.add_child(stand_in)
	return stand_in


func _slot_of(id: StringName) -> int:
	for index: int in me.inventory.slots.size():
		if me.inventory.slots[index].item_id == id:
			return index
	return -1


func _mast() -> PoiData:
	return catalog.get_entry(&"pois", MAST) as PoiData


# The final bar at island 6 of BUOY_SEED with the buoy pinned (kept for the file's cases).
func _buoy() -> GeneratedIsland:
	if _buoy_island == null:
		ChainVariants.pin(CHAIN, BUOY)
		_buoy_island = IslandSource.reef_island(catalog.get_entry(&"chains", CHAIN) as ChainData, INDEX, BUOY_SEED, catalog)
		ChainVariants.unpin_all()
	return _buoy_island


# The solo session with the buoy's fittings stood in it, every fitting's frames and the light keeper's
# off (the test steps them), night on the keeper, the lone player at the lamp; the lamp.
func _lamp() -> Generator:
	_session()
	keeper = LightKeeper.of(session)
	keeper.set_physics_process(false)
	keeper.phase_override = NIGHT
	var found: Generator = null
	for node: Node in PoiFittings.furnish(session, _buoy().built, catalog, [], INDEX):
		node.set_physics_process(false)
		if node is Generator:
			found = node as Generator
	if found != null:
		me.global_position = found.global_position
	return found


# A full fuel jug in the lone player's hand.
func _jug_in_hand() -> void:
	me.inventory.add(FUEL, 1)
	me.held_slot = _slot_of(FUEL)


func _fixed_spots() -> Array[LightSpot]:
	var found: Array[LightSpot] = []
	for spot: LightSpot in LightSpot.all(session):
		if spot.source == LightSpot.Source.FIXED:
			found.append(spot)
	return found


# A note row bound to the session, as the run HUD's.
func _note() -> NoteLabel:
	var note := NOTE_SCENE.instantiate() as NoteLabel
	add_child_autofree(note)
	note.bind(session)
	return note


func _rolled(length_s: float) -> CrossingPlan:
	var beats: Array[RefCounted] = []
	var at: float = 8.0
	var reef: float = length_s - crossing_tuning.reef_before_end_s
	while at < reef - crossing_tuning.min_gap_s:
		beats.append(CrossingBeat.create(at, K.FLOTSAM, 3, 1))
		at += 8.0
	beats.append(CrossingBeat.create(reef, K.ROCK, -5))
	beats.append(CrossingBeat.create(reef, K.ROCK, 5))
	return CrossingPlan.create(length_s, beats)


# The squall's and the fins' beats of `plan` before `before_s`, as [kind, time, side] in time order.
static func _squall_and_fins(plan: CrossingPlan, before_s: float) -> Array:
	var found: Array = []
	for item: RefCounted in plan.events:
		var beat := item as CrossingBeat
		if beat.time_s < before_s and (beat.kind == K.SQUALL or beat.kind == K.SQUALL_WARN or beat.kind == K.SHARK_PASS):
			found.append([beat.kind, snappedf(beat.time_s, 0.001), beat.extra])
	return found


# --- data ----------------------------------------------------------------------------------------

func test_the_radio_is_data() -> void:
	var radio := catalog.get_entry(&"items", RADIO) as ItemData
	assert_not_null(radio, "resources/items/vhf.tres")
	if radio == null:
		return
	assert_eq(radio.category, ItemData.Category.ODDITY)
	assert_almost_eq(radio.weight, 1.0, 0.0001)
	assert_eq(radio.durability, 1, "one call")
	assert_almost_eq(radio.spawn_weight, 0.0, 0.0001, "laid in the village only, never rolled")
	assert_eq(radio.name_es, "Radio VHF")
	assert_string_contains(radio.description_es, "«68»")
	assert_string_contains(radio.description_es, "contrabando")
	assert_string_contains(radio.description_es, "cerca de los Cayos")
	assert_string_contains(radio.description_en, "near the Keys")
	assert_eq(radio.uses.size(), 1)
	if radio.uses.size() != 1:
		return
	var call: ItemUseData = radio.uses[0]
	assert_eq(call.action, ItemUseData.UseAction.CALL, "Llamar")
	assert_almost_eq(call.time_s, 3.0, 0.0001)
	assert_eq(call.conditions.size(), 1)
	if call.conditions.size() == 1:
		var near: ConditionData = call.conditions[0]
		assert_eq(near.kind, ConditionData.Kind.ANY_OF)
		var bands: Array[int] = []
		for child: DataPart in near.children:
			var band := child as ConditionData
			assert_eq(band.kind, ConditionData.Kind.DISTANCE_BAND_IS)
			bands.append(int(band.band))
		assert_eq(bands, [BAND.FAR, BAND.FINAL] as Array[int], "far or final: near the Keys")
	assert_eq(call.effects.size(), 1)
	if call.effects.size() == 1:
		assert_eq(call.effects[0].kind, EffectData.Kind.SET_FLAG)
		assert_eq(call.effects[0].ref_id, RADIO_FLAG)


func test_the_lamp_is_data() -> void:
	var mast := _mast()
	assert_true(mast.stands, "the mast stands as a fitting")
	assert_string_contains(mast.description_es, "farol")
	var lamp: GeneratorData = mast.generator
	assert_not_null(lamp, "the mast names its lamp")
	if lamp == null:
		return
	assert_eq(lamp.fuel_item_id, FUEL)
	assert_almost_eq(lamp.seconds_per_use, 75.0, 0.0001)
	assert_almost_eq(lamp.run_s_for(4), 300.0, 0.0001, "a full jug burns a whole night")
	assert_almost_eq(lamp.start_hold_s, 6.0, 0.0001)
	assert_eq(lamp.light_poi_id, &"", "its light on its own cell")
	assert_eq(lamp.outage_piece_id, &"", "nothing cuts it")
	assert_eq(lamp.words, &"farol")
	assert_false(lamp.stoppable, "it burns till its fuel is gone")
	assert_true(lamp.fuel_in_hand, "a dry lamp is offered only with a jug in hand")
	assert_eq(lamp.night_flag, LAMP_FLAG)
	assert_false(lamp.exhaust, "a lamp has no exhaust")
	assert_eq(lamp.lamp_offset, Vector2(0.0, -34.0), "its flame behind the mast's glass")
	assert_not_null(lamp.light)
	if lamp.light != null:
		assert_almost_eq(lamp.light.light_radius_tiles, 4.5, 0.0001, "a carried lamp's pool")
		assert_almost_eq(lamp.light.crab_radius_tiles, 0.0, 0.0001, "nothing hunts on the buoy")
		assert_almost_eq(lamp.light.seen_tiles, 16.0, 0.0001)
		assert_almost_eq(lamp.light.fuel_unit_s, 0.0, 0.0001, "it burns the jug's fuel, none of its own")
	assert_eq(lamp.prompt_key("start"), &"start_farol")
	assert_eq(lamp.prompt_key("no_fuel"), &"farol_no_fuel")
	assert_eq(lamp.line_key("empty"), &"farol_empty")
	var resort := (catalog.get_entry(&"pois", &"planta_electrica") as PoiData).generator
	assert_eq(resort.words, &"generator", "the resort's keeps its words")
	assert_eq(resort.prompt_key("start"), &"start_generator")
	assert_true(resort.stoppable and resort.exhaust and not resort.fuel_in_hand and resort.night_flag.is_empty(), "and its switches")


func test_the_straits_fisherman_is_data() -> void:
	# 2026-12-15, change el-dron: re-pinned on purpose, a wave the drone saw is the third way.
	# 2026-12-15, change el-concurso: re-pinned on purpose, the radio contest won is the fourth.
	assert_eq(tuning.fisherman_flags, [RADIO_FLAG, LAMP_FLAG, &"pescador_dron", &"pescador_concurso"] as Array[StringName], "the radio, the lamp, the drone or the contest")
	assert_almost_eq(tuning.fisherman_tow_s, 20.0, 0.0001)
	assert_lte(tuning.fisherman_tow_s, tuning.extra_s, "no longer than the last stretch")
	assert_almost_eq(tuning.tow_s(), 20.0, 0.0001)
	assert_almost_eq(tuning.fisherman_line_s, 8.0, 0.0001)
	assert_eq(tuning.fisherman_opening.size(), 4, "two pages, es then en")
	assert_eq(tuning.fisherman_pages.size(), 4, "two pages of his")
	if tuning.fisherman_opening.size() == 4:
		assert_eq(tuning.fisherman_opening[0], tuning.opening[0], "the Strait's own first page")
		assert_string_contains(tuning.fisherman_opening[2], "pescador del 68")
		assert_false(tuning.fisherman_opening[2].contains("lancha"), "no last patrol")
	if tuning.fisherman_pages.size() == 4:
		assert_string_contains(tuning.fisherman_pages[0], "Tiren el cabo")
		assert_string_contains(tuning.fisherman_pages[2], "mi papá vino en el 94")
	for words: String in tuning.fisherman_opening + tuning.fisherman_pages:
		var rows: PackedStringArray = HudStyle.wrap(words, CrossingHud.line_width())
		assert_lte(rows.size(), CrossingHud.LINE_ROWS, "fits the line row: \"%s\"" % words)
	var longer := tuning.duplicate() as EstrechoTuning
	longer.fisherman_tow_s = 45.0
	assert_almost_eq(longer.tow_s(), tuning.extra_s, 0.0001, "a tow never longer than the last stretch")


func test_the_flag_lines_read_in_both_languages_and_every_one_has_spanish() -> void:
	var words := HudText.load_default()
	assert_string_contains(words.flag_line(RADIO_FLAG, "es"), "Aquí el 68")
	assert_string_contains(words.flag_line(RADIO_FLAG, "en"), "68 here")
	assert_string_contains(words.flag_line(LAMP_FLAG, "es"), "tres veces")
	assert_string_contains(words.flag_line(LAMP_FLAG, "en"), "three times")
	assert_eq(words.flag_line(&"caridad_lamp", "es"), "", "a flag with no line")
	assert_gte(words.flag_lines.size(), 2)
	for id: StringName in words.flag_lines:
		var pair: PackedStringArray = words.flag_lines[id]
		assert_true(pair.size() >= 1 and not pair[0].strip_edges().is_empty(), "%s has Spanish" % id)
	var verbs: Array[String] = [words.prompt_verb(&"start_farol", "es"), words.prompt_label(&"start_farol", "es"), words.prompt_verb(&"start_farol", "en"), words.prompt_label(&"start_farol", "en")]
	assert_eq(verbs, ["Prender", "el farol", "Light", "the lamp"] as Array[String])
	assert_eq(words.refusal(&"no_signal", "es"), "Pura estática. Desde aquí no se oye a nadie.")


func test_the_content_check_reads_a_generators_words() -> void:
	assert_eq(ContentValidator._check_generator(catalog, "pois/%s" % MAST, _mast()), PackedStringArray(), "the lamp's words are all there")
	var poi := PoiData.new()
	poi.id = &"farol_mudo"
	var mute := GeneratorData.new()
	mute.light = _mast().generator.light
	mute.words = &"nada"
	poi.generator = mute
	var problems: PackedStringArray = ContentValidator._check_generator(catalog, "pois/farol_mudo", poi)
	assert_eq(problems.size(), 5, "start, empty, stop, fuel left and no fuel: %s" % [problems])
	assert_string_contains(problems[0] if not problems.is_empty() else "", "start_nada")
	mute.stoppable = false
	mute.fuel_in_hand = true
	problems = ContentValidator._check_generator(catalog, "pois/farol_mudo", poi)
	assert_eq(problems.size(), 2, "a lamp's: start and empty: %s" % [problems])
	mute.outage_piece_id = &"el_apagon"
	problems = ContentValidator._check_generator(catalog, "pois/farol_mudo", poi)
	assert_eq(problems.size(), 5, "and the fix, the cut and the fixed lines when an apagón can cut it: %s" % [problems])


# --- the distance band ---------------------------------------------------------------------------

func test_the_band_condition_reads_the_island_keeper() -> void:
	_session()
	var far := ConditionData.new()
	far.kind = ConditionData.Kind.DISTANCE_BAND_IS
	far.band = BAND.FAR
	assert_eq(ConditionCheck.distance_band_of(me), -1, "no keeper: no island known")
	assert_false(ConditionCheck.holds(far, me), "so no band holds")
	far.negate = true
	assert_true(ConditionCheck.holds(far, me), "negate inverts it")
	far.negate = false
	var stand_in := StandInKeeper.new()
	stand_in.band = BAND.FAR
	session.add_child(stand_in)
	assert_eq(ConditionCheck.distance_band_of(me), BAND.FAR)
	assert_true(ConditionCheck.holds(far, me), "the storm key is far")
	var final := far.duplicate() as ConditionData
	final.band = BAND.FINAL
	assert_false(ConditionCheck.holds(final, me), "and not final")
	var call: ItemUseData = (catalog.get_entry(&"items", RADIO) as ItemData).uses[0]
	assert_true(ConditionCheck.all_hold(call.conditions, me), "the radio reaches from a far island")
	stand_in.band = BAND.FINAL
	assert_true(ConditionCheck.all_hold(call.conditions, me), "and from a final one")
	for nearer: int in [BAND.COAST, BAND.MID]:
		stand_in.band = nearer
		assert_false(ConditionCheck.all_hold(call.conditions, me), "not from band %d" % nearer)
	var coast := far.duplicate() as ConditionData
	coast.band = BAND.COAST
	stand_in.band = BAND.COAST
	assert_true(ConditionCheck.holds(coast, me), "the coast cay is near")


func test_a_refusal_reads_the_band_alone_or_among_children() -> void:
	assert_false(InventoryStrip.reads_band(null))
	var band := ConditionData.new()
	band.kind = ConditionData.Kind.DISTANCE_BAND_IS
	assert_true(InventoryStrip.reads_band(band), "alone")
	var fire := ConditionData.new()
	fire.kind = ConditionData.Kind.LIT_FIRE_NEARBY
	assert_false(InventoryStrip.reads_band(fire))
	var any := ConditionData.new()
	any.kind = ConditionData.Kind.ANY_OF
	any.children = [fire, band] as Array[DataPart]
	assert_true(InventoryStrip.reads_band(any), "inside an ANY_OF")
	var all := ConditionData.new()
	all.kind = ConditionData.Kind.ALL_OF
	all.children = [fire] as Array[DataPart]
	assert_false(InventoryStrip.reads_band(all), "an ALL_OF of a fire alone")
	all.children = [fire, any] as Array[DataPart]
	assert_true(InventoryStrip.reads_band(all), "nested")


# --- the radio -----------------------------------------------------------------------------------

func test_solo_the_call_far_out_sets_the_flag_and_spends_the_handset() -> void:
	_on_band(BAND.FAR)
	watch_signals(session)
	me.inventory.add(RADIO, 1)
	var slot: int = _slot_of(RADIO)
	assert_eq(ItemUser.check(me, slot, 0), ItemUser.Reason.OK, "near the Keys")
	assert_true(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "the call")
	assert_true(session.run_record.has_flag(RADIO_FLAG), "he answered")
	assert_eq(me.inventory.count_id(RADIO), 0, "its one charge spent: gone")
	assert_signal_emit_count(session, "run_flag_set_live", 1)
	# A second handset, called after him, spends itself and changes nothing more.
	me.inventory.add(RADIO, 1)
	assert_true(session.use_for(CoopSession.HOST_ID, _slot_of(RADIO), 0, 0))
	assert_eq(me.inventory.count_id(RADIO), 0)
	assert_signal_emit_count(session, "run_flag_set_live", 1, "no second answer")


func test_solo_too_close_the_radio_hears_static_and_is_kept() -> void:
	_on_band(BAND.COAST)
	me.inventory.add(RADIO, 1)
	var slot: int = _slot_of(RADIO)
	assert_eq(ItemUser.check(me, slot, 0), ItemUser.Reason.CONDITION, "too close to Cuba")
	assert_true(InventoryStrip.reads_band(ItemUser.failed_condition(me, slot, 0)), "the refusal is about the band: static")
	assert_false(session.use_for(CoopSession.HOST_ID, slot, 0, 0), "refused")
	assert_false(session.run_record.has_flag(RADIO_FLAG), "nobody heard")
	assert_eq(me.inventory.count_id(RADIO), 1, "the handset kept")


func test_the_village_lays_the_radio_in_the_middle_house() -> void:
	var coast := catalog.get_entry(&"islands", &"coast_cay") as IslandLayoutData
	var built := IslandLayout.build(ChainVariants.layout_as(coast, coast.variant(&"caserio")))
	var cells: Array[Vector2i] = []
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == RADIO:
			assert_eq(pickup["count"], 1)
			cells.append(pickup["cell"])
	assert_eq(cells.size(), 1, "one handset")
	if cells.size() == 1:
		assert_true(MIDDLE_HOUSE.has_point(cells[0]), "in the middle house: %s" % cells[0])
		assert_true(built.terrain.is_shaded(cells[0]), "under its roof")
	var standard := IslandLayout.build(coast)
	for pickup: Dictionary in standard.pickups:
		assert_ne(pickup["item_id"], RADIO, "the standard coast cay holds none")


# --- a flag's line -------------------------------------------------------------------------------

func test_solo_a_flags_line_is_read_once_on_the_note_row() -> void:
	_session()
	var note := _note()
	watch_signals(note)
	session.run_record.set_flag(&"caridad_lamp")
	assert_signal_emit_count(note, "shown", 0, "a flag with no line shows nothing")
	session.run_record.set_flag(RADIO_FLAG)
	assert_signal_emit_count(note, "shown", 1)
	assert_eq(note.shown_text(), HudText.load_default().flag_line(RADIO_FLAG, "es"), "his answer, in Spanish")
	session.run_record.set_flag(RADIO_FLAG)
	assert_signal_emit_count(note, "shown", 1, "once")
	note.bind(session)
	session.run_record.set_flag(LAMP_FLAG)
	assert_signal_emit_count(note, "shown", 2, "bound twice, still one line a flag")


# --- the buoy's lamp -----------------------------------------------------------------------------

func test_the_mast_stands_its_lamp_and_offers_it_only_with_a_jug_in_hand() -> void:
	var lamp: Generator = _lamp()
	assert_not_null(lamp, "the buoy stands the mast's lamp")
	if lamp == null:
		return
	assert_eq(lamp.name, StringName(LAMP_NODE), "the same name on every peer")
	assert_eq(lamp.position, IslandLayout.cell_center(_buoy().built.poi_cells[MAST]), "on the mast's cell")
	assert_eq(lamp.priority, 1, "it outranks the mast's sign when it is offered")
	assert_eq(lamp.state, Generator.State.OFF, "found dark")
	assert_null(lamp.outage, "nothing cuts it")
	var sign_stand_in := Interactable.new()
	sign_stand_in.position = lamp.position
	session.add_child(sign_stand_in)
	var candidates: Array[Interactable] = [sign_stand_in, lamp]
	assert_false(lamp.usable_by(me), "nothing in hand: not offered")
	assert_same(InteractionPicker.pick(me.global_position, candidates, me), sign_stand_in, "the sign takes the button")
	me.inventory.add(FUEL, 1)
	assert_false(lamp.usable_by(me), "a jug in the bag is not a jug in hand")
	lamp.use(me)
	assert_eq(lamp.state, Generator.State.OFF, "a press with the jug in the bag lights nothing")
	assert_eq(me.inventory.count_id(FUEL), 1)
	me.held_slot = _slot_of(FUEL)
	assert_true(lamp.usable_by(me), "the jug in hand")
	assert_same(InteractionPicker.pick(me.global_position, candidates, me), lamp, "the lamp takes the button")
	assert_eq(lamp.prompt_id_for(me), &"start_farol")
	assert_almost_eq(lamp.hold_time_for(me), 6.0, 0.0001)
	assert_eq(InteractPrompt.head_text(lamp, me, "E", HudText.load_default(), "es"), "[E] Prender el farol")
	assert_eq(InteractPrompt.head_text(lamp, me, "E", HudText.load_default(), "en"), "[E] Light the lamp")


func test_solo_lit_at_night_it_lights_the_mast_and_sets_the_flag() -> void:
	var lamp: Generator = _lamp()
	assert_not_null(lamp)
	if lamp == null:
		return
	var note := _note()
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "dark: no light")
	_jug_in_hand()
	lamp.use(me)
	assert_eq(lamp.state, Generator.State.RUNNING, "lit")
	assert_almost_eq(lamp.fuel_s, 300.0, 0.0001, "the whole jug: 4 uses of 75 s")
	assert_eq(me.inventory.count_id(FUEL), 0, "the jug went in whole")
	assert_eq(lamp.line_for(Generator.News.STARTED), ["Prendió el farol. Allá arriba en el mástil se ve de lejos.", "The lamp's lit. Up on the mast it shows from far off."] as Array[String])
	assert_false(session.run_record.has_flag(LAMP_FLAG), "not before it has burnt a step")
	lamp.advance(0.1)
	assert_true(session.run_record.has_flag(LAMP_FLAG), "burning at night: the fisherman saw it")
	assert_true(lamp.night_flag_set)
	assert_eq(note.shown_text(), HudText.load_default().flag_line(LAMP_FLAG, "es"), "the lone player reads the boat's line")
	keeper.refresh()
	var spots: Array[LightSpot] = _fixed_spots()
	assert_eq(spots.size(), 1, "one light")
	if spots.size() == 1:
		assert_eq(spots[0].global_position, lamp.global_position, "on the mast")
		assert_almost_eq(spots[0].light_radius_tiles, 4.5, 0.0001)


func test_lit_by_day_the_flag_waits_for_the_night() -> void:
	var lamp: Generator = _lamp()
	assert_not_null(lamp)
	if lamp == null:
		return
	keeper.phase_override = DAY
	_jug_in_hand()
	lamp.use(me)
	lamp.advance(60.0)
	assert_almost_eq(lamp.fuel_s, 240.0, 0.0001, "it burns by day too")
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "no light by day")
	assert_false(session.run_record.has_flag(LAMP_FLAG), "nobody sees a lamp by day")
	keeper.phase_override = NIGHT
	lamp.advance(0.1)
	assert_true(session.run_record.has_flag(LAMP_FLAG), "the first step it burns in the dark")
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 1)


func test_lit_it_cannot_be_put_out_and_burns_out() -> void:
	var lamp: Generator = _lamp()
	assert_not_null(lamp)
	if lamp == null:
		return
	_jug_in_hand()
	lamp.use(me)
	me.inventory.add(FUEL, 1)
	me.held_slot = _slot_of(FUEL)
	assert_false(lamp.usable_by(me), "burning, it is offered to nobody, jug or none")
	assert_eq(lamp.prompt_target(me, "es"), "el farol (combustible pa' 10 h)", "a prompt that still names it as it lights names its fuel")
	assert_almost_eq(lamp.hold_time_for(me), 0.0, 0.0001)
	lamp.use(me)
	assert_eq(lamp.state, Generator.State.RUNNING, "a press does not put it out")
	assert_almost_eq(lamp.fuel_s, 300.0, 0.0001, "nor tops it up")
	assert_eq(me.inventory.count_id(FUEL), 1, "the second jug kept")
	lamp.advance(290.0)
	assert_almost_eq(lamp.fuel_s, 10.0, 0.0001)
	lamp.advance(11.0)
	assert_eq(lamp.state, Generator.State.OFF, "burnt out")
	assert_almost_eq(lamp.fuel_s, 0.0, 0.0001)
	assert_eq(lamp.line_for(Generator.News.EMPTY), ["Se acabó el combustible y el farol se apagó.", "The fuel ran out and the lamp went dark."] as Array[String])
	keeper.refresh()
	assert_eq(_fixed_spots().size(), 0, "its light gone")
	assert_true(lamp.usable_by(me), "dry again: the jug in hand lights it again")
	assert_eq(lamp.prompt_id_for(me), &"start_farol")


func test_the_resorts_generator_keeps_its_ways() -> void:
	_session()
	var shed := catalog.get_entry(&"pois", &"planta_electrica") as PoiData
	var generator := Generator.new()
	session.add_child(generator)
	generator.setup(session, shed)
	assert_eq(generator.priority, 0, "a generator outranks nothing")
	assert_true(generator.usable_by(me), "offered with no jug: it says it needs fuel")
	assert_eq(generator.prompt_id_for(me), &"generator_no_fuel")
	me.inventory.add(FUEL, 1)
	generator.dark_override = 1
	generator.use(me)
	assert_true(generator.usable_by(me), "running, it can be stopped")
	assert_eq(generator.prompt_id_for(me), &"stop_generator")
	generator.advance(0.1)
	assert_true(session.run_record.flags.is_empty(), "it sets no flag")


# --- the Strait ----------------------------------------------------------------------------------

func test_solo_the_fisherman_takes_the_last_patrols_place() -> void:
	var plan := _rolled(120.0)
	var rolled_reef: float = 120.0 - crossing_tuning.reef_before_end_s
	var with_him := EstrechoPass.applied(plan, true, crossing_tuning, null, null, true)
	assert_almost_eq(with_him.length_s, 130.0, 0.001, "120 + 30 - 20: his tow")
	assert_null(CutterPass.beat_of(with_him), "no last cutter")
	assert_eq(EstrechoPass.count_of(with_him, K.CUTTER), 0)
	assert_eq(EstrechoPass.count_of(with_him, K.FISHERMAN), 1)
	var his := EstrechoPass.fisherman_of(with_him)
	assert_not_null(his, "his beat")
	if his != null:
		assert_almost_eq(his.time_s, rolled_reef, 0.001, "where the last stretch starts")
		assert_eq(his.lane, 0)
		assert_eq(his.extra, 0)
	var last: float = 0.0
	var reef: int = 0
	for item: RefCounted in with_him.events:
		var beat := item as CrossingBeat
		last = maxf(last, beat.time_s)
		if beat.kind == K.ROCK and beat.time_s > rolled_reef:
			reef += 1
			assert_almost_eq(beat.time_s, rolled_reef + 10.0, 0.001, "the reef line 10 s after him")
	assert_eq(reef, 2)
	assert_almost_eq(last, rolled_reef + 10.0, 0.001, "and it comes last")
	assert_eq(CrossingPlan.from_array(with_him.to_array()).to_array(), with_him.to_array(), "it travels with his beat")
	assert_eq(EstrechoPass.applied(plan, true, crossing_tuning, null, null, true).to_array(), with_him.to_array(), "the same roll, the same Strait")


func test_without_him_the_strait_as_before() -> void:
	var plan := _rolled(120.0)
	var without := EstrechoPass.applied(plan, true, crossing_tuning)
	assert_almost_eq(without.length_s, 150.0, 0.001)
	assert_not_null(CutterPass.beat_of(without), "the last cutter")
	assert_null(EstrechoPass.fisherman_of(without), "no fisherman")
	assert_eq(EstrechoPass.applied(plan, true, crossing_tuning, null, null, false).to_array(), without.to_array(), "met false is the Strait it was")


func test_the_rest_of_the_strait_is_the_same() -> void:
	for length_s: float in [90.0, 120.0, 150.0]:
		var plan := _rolled(length_s)
		var rolled_reef: float = length_s - crossing_tuning.reef_before_end_s
		var with_him := EstrechoPass.applied(plan, true, crossing_tuning, null, null, true)
		var without := EstrechoPass.applied(plan, true, crossing_tuning)
		var his: Array = _squall_and_fins(with_him, rolled_reef)
		assert_eq(his, _squall_and_fins(without, rolled_reef), "%d s: the same squall and fins at the same times" % length_s)
		assert_gte(EstrechoPass.count_of(with_him, K.SHARK_PASS), tuning.min_shark_passes, "two fins at least")
		assert_eq(EstrechoPass.count_of(with_him, K.SQUALL), 1, "the squall")


func test_his_pages_from_his_beat() -> void:
	assert_eq(tuning.fisherman_line(-0.1, "es"), "", "not before his beat")
	assert_eq(tuning.fisherman_line(1.0, "es"), tuning.fisherman_pages[0])
	assert_eq(tuning.fisherman_line(5.0, "es"), tuning.fisherman_pages[2])
	assert_eq(tuning.fisherman_line(5.0, "en"), tuning.fisherman_pages[3])
	assert_eq(tuning.fisherman_line(8.0, "es"), "", "8 s in all")
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 140.0, [CrossingRig.beat(100.0, K.FISHERMAN)])
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = 1
	CrossingRig.run(crossing, 101.0)
	assert_eq(hud.current_line("es"), tuning.fisherman_pages[0], "his boat alongside at 101 s")
	assert_eq(hud.current_line("en"), tuning.fisherman_pages[1])
	CrossingRig.run(crossing, 4.0)
	assert_eq(hud.current_line("es"), tuning.fisherman_pages[2], "he lets go at 105 s")
	CrossingRig.run(crossing, 4.0)
	assert_ne(hud.current_line("es"), tuning.fisherman_pages[2], "and then he is gone")
	assert_false(crossing.finished, "his beat changes nothing else")


func test_the_opening_names_him() -> void:
	assert_eq(tuning.opening_pages(false, true), 2)
	assert_eq(tuning.opening_pages(true, true), 3, "with Caridad's beam after his")
	var page_s: float = tuning.line_s / 2.0
	assert_eq(tuning.opening_line(page_s * 1.5, "es", false, true), tuning.fisherman_opening[2])
	assert_eq(tuning.opening_line(page_s * 2.5, "es", true, true), tuning.beam_opening[0], "her page follows his")
	assert_eq(tuning.opening_line(page_s * 1.5, "es", false, false), tuning.opening[2], "without him, the last patrol")
	var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 60.0, [CrossingRig.beat(40.0, K.FISHERMAN)])
	crossing.fe.set_final(true)
	crossing.enter_strait()
	var hud := crossing.get_node(^"Hud") as CrossingHud
	hud.local_peer = 1
	assert_eq(hud.current_line("es"), tuning.calm_opening[0], "the Strait's first page: no squall in this plan")
	CrossingRig.run(crossing, page_s * 1.5)
	assert_eq(hud.current_line("es"), tuning.fisherman_opening[2], "the last page names him")
	assert_eq(hud.current_line("en"), tuning.fisherman_opening[3])


func test_met_reads_either_flag() -> void:
	var record := RunRecord.new()
	assert_false(tuning.met_by(record))
	assert_false(tuning.met_by(null))
	record.set_flag(LAMP_FLAG)
	assert_true(tuning.met_by(record), "the lamp")
	var called := RunRecord.new()
	called.set_flag(RADIO_FLAG)
	assert_true(tuning.met_by(called), "the radio")


func test_solo_only_the_last_crossing_meets_him() -> void:
	var plan := _rolled(120.0)
	assert_same(EstrechoPass.applied(plan, false, crossing_tuning, null, null, true), plan, "any other crossing is left alone")
	var raft := catalog.get_entry(&"routes", &"raft") as RouteData
	var rng := RandomNumberGenerator.new()
	# Each launch in a session of its own: a crossing leaving an island, met or not.
	_on_band(BAND.MID)
	session.run_record.set_flag(RADIO_FLAG)
	rng.seed = 5
	var crossing := Crossing.launch(session, raft, [1] as Array[int], float(raft.vessel_integrity), BAND.MID, rng)
	assert_not_null(crossing.plan)
	assert_null(EstrechoPass.fisherman_of(crossing.plan), "a crossing that is not the run's last holds no fisherman")
	_on_band(BAND.FINAL, true)
	session.run_record.set_flag(RADIO_FLAG)
	rng.seed = 5
	var last := Crossing.launch(session, raft, [1] as Array[int], float(raft.vessel_integrity), BAND.FINAL, rng)
	assert_not_null(EstrechoPass.fisherman_of(last.plan), "the last one does")
	assert_null(CutterPass.beat_of(last.plan), "with no last cutter")
	var met_s: float = last.plan.length_s
	_on_band(BAND.FINAL, true)
	rng.seed = 5
	var unmet := Crossing.launch(session, raft, [1] as Array[int], float(raft.vessel_integrity), BAND.FINAL, rng)
	assert_null(EstrechoPass.fisherman_of(unmet.plan), "a run that never met him")
	assert_not_null(CutterPass.beat_of(unmet.plan), "meets the last cutter")
	assert_almost_eq(met_s, unmet.plan.length_s - tuning.tow_s(), 0.001, "his tow: the same roll 20 s shorter")
