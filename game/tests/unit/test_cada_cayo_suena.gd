extends GutTest
## cada-cayo-suena (audio "Each island has its own bed", "Places are heard"): the mangrove by day and by
## night and the cliff's waves for one offline player, a loop and a one-shot from a place, the pieces
## and the buoy that have a voice, and the dominoes table. Sound only.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const T := DataEnums.Terrain
const TILE: float = 16.0

## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	var bank: SoundBank = load(SoundBank.STANDARD_PATH) as SoundBank
	var levels: Dictionary[StringName, float] = {}
	var pans: Dictionary[StringName, float] = {}
	## Each one-shot: [id, db, pan].
	var shots: Array[Array] = []

	func has_loop(id: StringName) -> bool:
		return bank.entry(id) != null and bank.entry(id).loop

	func set_loop_level(id: StringName, level: float) -> void:
		levels[id] = level

	func set_loop_pan(id: StringName, pan: float) -> void:
		pans[id] = pan

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, _pitch: float = 1.0, _take: int = -1) -> void:
		shots.append([id, db, pan])

var ground: GridTerrain
var session: CoopSession
var body: PlayerBody
var ear: Ear


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ground = GridTerrain.new()
	ground.default_terrain = T.BEACH
	session = SESSION_SCENE.instantiate() as CoopSession
	session.terrain = ground
	session.spawn_points = [Vector2(TILE / 2.0, TILE / 2.0)] as Array[Vector2]
	add_child_autofree(session)
	session.start()
	body = session.body(CoopSession.HOST_ID)
	body.player_input.enabled = false
	body.auto_advance = false
	body.set_physics_process(false)
	ear = Ear.new()
	add_child_autofree(ear)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()


func _ambience(phase: Array) -> MonteAmbience:
	var node := MonteAmbience.new()
	node.audio = ear
	node.phase_source = func() -> DataEnums.DayPhase: return phase[0]
	add_child_autofree(node)
	node.set_process(false)
	node.bind(session, CoopSession.HOST_ID)
	return node


func _sounds() -> WorldSounds:
	var node := WorldSounds.new()
	node.audio = ear
	node.phase_source = func() -> DataEnums.DayPhase: return DataEnums.DayPhase.DAY
	add_child_autofree(node)
	node.set_process(false)
	node.bind(session, CoopSession.HOST_ID)
	return node


func _voice(id: StringName) -> PlaceVoice:
	var voice := PlaceVoice.new()
	voice.sound_id = id
	voice.gap_min_s = 2.0
	voice.gap_max_s = 3.0
	return voice


# --- the beds -----------------------------------------------------------------------------------

func test_the_data_is_sound_and_every_bed_is_a_loop_of_the_bank() -> void:
	var tuning := load(MonteTuning.STANDARD_PATH) as MonteTuning
	assert_eq(tuning.problems(), PackedStringArray())
	assert_gt(tuning.beds.size(), 0)
	for bed: PlaceBed in tuning.beds:
		assert_true(ear.has_loop(bed.id), "%s is a loop" % bed.id)


func test_a_solo_player_hears_the_mangrove_by_day_and_its_frogs_at_night() -> void:
	ground.fill_rect(Rect2i(8, -20, 20, 40), T.MANGROVE)
	var phase: Array = [DataEnums.DayPhase.DAY]
	var node := _ambience(phase)
	assert_eq(ear.levels[&"manglar"], 0.0, "eight tiles off, on the beach")
	body.global_position = Vector2(12.5, 0.5) * TILE
	node.step()
	assert_eq(ear.levels[&"manglar"], 1.0, "in the roots by day")
	assert_eq(ear.levels[&"ranas"], 0.0, "the frogs sleep")
	phase[0] = DataEnums.DayPhase.NIGHT
	node.step()
	assert_gt(ear.levels[&"ranas"], 0.5, "and wake at night")
	assert_lt(ear.levels[&"manglar"], 1.0)
	body.left_island = true
	node.step()
	assert_eq(ear.levels[&"ranas"], 0.0, "nothing for a player who left")


func test_the_waves_break_on_the_cliff_only_where_the_sea_is() -> void:
	ground.fill_rect(Rect2i(-3, -10, 6, 20), T.CLIFF)
	var phase: Array = [DataEnums.DayPhase.DAY]
	var node := _ambience(phase)
	assert_eq(ear.levels[&"rompiente"], 0.0, "a cliff inland is only rock")
	ground.fill_rect(Rect2i(3, -14, 20, 28), T.DEEP)
	node._has_reading = false
	node.step()
	assert_gt(ear.levels[&"rompiente"], 0.8, "the sea at its foot")
	assert_gt(ear.pans[&"rompiente"], 0.0, "heard from the sea's side")


# --- the places ---------------------------------------------------------------------------------

func test_a_loop_is_heard_near_its_place_while_it_speaks() -> void:
	var on: Array = [true]
	var speaker := PlaceSpeaker.make(_voice(&"murmullo"), func() -> bool: return on[0])
	speaker.position = Vector2(4.0, 0.0) * TILE
	session.add_child(speaker)
	var sounds := _sounds()
	assert_almost_eq(ear.levels[&"murmullo"], 1.0, 0.001, "four tiles away")
	body.global_position = Vector2(-40.0, 0.0) * TILE
	sounds.step(0.1)
	assert_eq(ear.levels[&"murmullo"], 0.0, "out of earshot")
	body.global_position = Vector2.ZERO
	sounds.step(0.1)
	assert_gt(ear.levels[&"murmullo"], 0.5)
	on[0] = false
	sounds.step(0.1)
	assert_eq(ear.levels[&"murmullo"], 0.0, "it fell silent")


func test_a_one_shot_comes_back_after_its_gap_from_its_side() -> void:
	var speaker := PlaceSpeaker.make(_voice(&"campana_boya"))
	speaker.position = Vector2(9.0, 0.0) * TILE
	session.add_child(speaker)
	var sounds := _sounds()
	for i: int in 200:
		sounds.step(0.1)
	assert_between(ear.shots.size(), 6, 10, "twenty seconds of a bell every two or three")
	for shot: Array in ear.shots:
		assert_eq(shot[0], &"campana_boya")
		assert_gt(shot[2] as float, 0.0, "from the east")


func test_the_places_that_should_be_heard_have_a_voice() -> void:
	var content: ContentCatalog = GameState.content
	var voices: Dictionary[StringName, PlaceVoice] = {
		&"la_cola": (content.get_entry(&"set_pieces", &"la_cola") as SetPieceData).voice,
		&"the_wedding": (content.get_entry(&"set_pieces", &"the_wedding") as SetPieceData).voice,
		&"mastil_de_la_boya": (content.get_entry(&"pois", &"mastil_de_la_boya") as PoiData).voice,
		&"dominoes": DominoTuning.standard().voice,
	}
	for id: StringName in voices:
		assert_not_null(voices[id], "%s" % id)
		assert_eq(voices[id].problems(), PackedStringArray(), "%s" % id)
		assert_not_null(ear.bank.entry(voices[id].sound_id), "%s plays a sound of the bank" % id)
	assert_true(voices[&"the_wedding"].when_closed, "nobody ends the party")
	assert_false(voices[&"la_cola"].when_closed, "the queue comes apart")


func test_the_queue_murmurs_until_it_closes_and_the_wedding_plays_on() -> void:
	for id: StringName in [&"la_cola", &"the_wedding"] as Array[StringName]:
		var piece := GameState.content.get_entry(&"set_pieces", id) as SetPieceData
		var site := SetPieceSites.SITE_SCENE.instantiate() as SetPieceSite
		site.setup(piece, Vector2i(2, 2), null)
		session.add_child(site)
		var speaker := site.get_node(NodePath(PlaceSpeaker.NODE_NAME)) as PlaceSpeaker
		assert_true(speaker.is_speaking(DataEnums.DayPhase.DAY), "%s is heard while it is open" % id)
		site.choice_id = piece.choices[0].id
		assert_eq(speaker.is_speaking(DataEnums.DayPhase.DAY), piece.voice.when_closed, "%s once closed" % id)


func test_the_buoy_rings_on_the_island_it_stands_on() -> void:
	var layout := IslandLayoutData.new()
	layout.id = &"boya_de_prueba"
	var built := IslandLayout.new()
	built.poi_cells[&"mastil_de_la_boya"] = Vector2i(3, 3)
	PoiFittings.furnish(session, built)
	var speaker := session.get_node_or_null(NodePath(PlaceSpeaker.NODE_NAME + "mastil_de_la_boya")) as PlaceSpeaker
	assert_not_null(speaker)
	assert_eq(speaker.global_position, IslandLayout.cell_center(Vector2i(3, 3)))


func test_the_places_write_nothing_to_the_run() -> void:
	var speaker := PlaceSpeaker.make(_voice(&"ficha_domino"))
	session.add_child(speaker)
	var sounds := _sounds()
	seed(77)
	var expected: int = randi()
	seed(77)
	var before: Array = [body.global_position, body.meters.thirst, body.meters.animo]
	for i: int in 60:
		sounds.step(0.1)
	assert_eq([body.global_position, body.meters.thirst, body.meters.animo], before)
	assert_eq(randi(), expected, "the game's dice were not touched")
