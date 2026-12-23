extends GutTest
## los-recuerdos-hablan: the feather, the knot and the piece of map say so the first time in a run they do
## their work, which nothing else on the screen shows. Everything here is exactly one player, offline, but for
## the raft with two; the client's side is in test_la_herencia_net.gd.

const FEATHER: StringName = &"pluma_galleguito"
const KNOT: StringName = &"nudo_pescador"
const MAP: StringName = &"pedazo_mapa"
const TALKERS: Array[StringName] = [KNOT, MAP, FEATHER]

var _heard: Array[StringName] = []


func before_each() -> void:
	_heard = []
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	Habla.set_locale("es")
	NetManager.leave()


func _listen(body: PlayerBody) -> PlayerBody:
	body.keepsake_acted.connect(func(id: StringName) -> void: _heard.append(id))
	return body


func test_only_the_keepsakes_that_work_unseen_have_a_line_and_it_fits() -> void:
	var talkers: Array[StringName] = []
	for keepsake: KeepsakeData in Recuerdos.all():
		assert_eq(keepsake.acted_es.is_empty(), keepsake.acted_en.is_empty(), "%s: both languages or none" % keepsake.id)
		if keepsake.acted_es.is_empty():
			continue
		talkers.append(keepsake.id)
		for line: String in [keepsake.acted_es, keepsake.acted_en]:
			assert_lte(Letra.wrap(line, HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, line)
	for id: StringName in TALKERS:
		assert_has(talkers, id)
	assert_eq(talkers.size(), TALKERS.size())


# --- the feather -------------------------------------------------------------------------------------

func test_solo_the_feather_says_which_gull_it_kept_off() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var body := _listen(rig.player(Vector2i(4, 9)))
	body.inventory.add(FEATHER, 1)
	rig.creature(&"seagull", Vector2i(4, 5))
	rig.run(5.0)
	assert_eq(_heard, [] as Array[StringName], "there was nothing to steal")
	body.inventory.add(&"coco", 2)
	rig.run(25.0)
	assert_eq(_heard, [FEATHER] as Array[StringName], "once")
	assert_eq(body.inventory.count_id(&"coco"), 2)


func test_solo_a_gull_with_something_nearer_was_not_kept_off() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var body := _listen(rig.player(Vector2i(4, 10)))
	body.inventory.add(FEATHER, 1)
	body.inventory.add(&"coco", 1)
	rig.pickup(&"coco", 9, Vector2i(4, 6))
	rig.creature(&"seagull", Vector2i(4, 5))
	rig.run(4.0)
	assert_eq(_heard, [] as Array[StringName])


func test_solo_a_gull_far_away_was_not_kept_off() -> void:
	var rig := CreatureRig.make(self)
	rig.world.phase = DataEnums.DayPhase.DAY
	var body := _listen(rig.player(Vector2i(4, 15)))
	body.inventory.add(FEATHER, 1)
	body.inventory.add(&"coco", 1)
	rig.creature(&"seagull", Vector2i(4, 5))
	rig.run(10.0)
	assert_eq(_heard, [] as Array[StringName])


# --- the knot ----------------------------------------------------------------------------------------

func _raft(players: int, integrity: float, kind: CrossingBeat.Kind) -> Crossing:
	return CrossingRig.make(self, &"raft", players, integrity, 60.0, [CrossingRig.beat(2.0, kind)] as Array[RefCounted])


func test_solo_the_knot_says_it_held_at_the_first_rock() -> void:
	var crossing := _raft(1, 100.0, CrossingBeat.Kind.ROCK)
	var body := _listen(crossing.body_of(1))
	body.inventory.add(KNOT, 1)
	CrossingRig.run(crossing, 3.0)
	assert_lt(crossing.integrity.value, 100.0, "it hit")
	assert_eq(_heard, [KNOT] as Array[StringName])
	crossing.tell_hazard_held()
	assert_eq(_heard.size(), 1, "once a run")


func test_solo_a_raft_that_breaks_was_not_held() -> void:
	var crossing := _raft(1, 1.0, CrossingBeat.Kind.ROCK)
	_listen(crossing.body_of(1)).inventory.add(KNOT, 1)
	CrossingRig.run(crossing, 3.0)
	assert_eq(_heard, [] as Array[StringName])


func test_only_its_owner_hears_the_knot() -> void:
	var crossing := _raft(2, 100.0, CrossingBeat.Kind.DEBRIS)
	_listen(crossing.body_of(1))
	crossing.body_of(2).inventory.add(KNOT, 1)
	CrossingRig.run(crossing, 3.0)
	assert_eq(_heard, [] as Array[StringName], "the other rider hears nothing")
	assert_eq(crossing.body_of(2).keepsakes_heard, [KNOT] as Array[StringName])


# A dead rider's knot holds nothing (Recuerdos.riders_factor), so it has nothing to say either.
func test_a_dead_riders_knot_says_nothing() -> void:
	var crossing := _raft(2, 100.0, CrossingBeat.Kind.ROCK)
	crossing.body_of(2).inventory.add(KNOT, 1)
	crossing.body_of(2).meters.dead = true
	CrossingRig.run(crossing, 3.0)
	assert_lt(crossing.integrity.value, 100.0, "it hit")
	assert_eq(crossing.body_of(2).keepsakes_heard, [] as Array[StringName])


# --- on the screen, and in a run kept for later --------------------------------------------------------

func test_the_words_are_in_both_languages() -> void:
	var feather := Recuerdos.data(FEATHER)
	assert_eq(Recuerdos.acted_text(FEATHER), feather.acted_es)
	Habla.set_locale("en")
	assert_eq(Recuerdos.acted_text(FEATHER), feather.acted_en)
	assert_eq(Recuerdos.acted_text(&"foto_familia"), "", "the photo works all the time: its card says it")
	assert_eq(Recuerdos.acted_text(CreatureWorld.NEGATED_BY_TAG), "")


# Through a save and back: test_la_pausa_larga.gd.
func test_a_run_kept_for_later_remembers_who_spoke() -> void:
	assert_has(RunSnapshot.KEPT[RunSnapshot.PLAYER], &"keepsakes_heard")
