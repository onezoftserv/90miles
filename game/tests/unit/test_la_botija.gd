extends GutTest
## la-botija: the pure rules (crafting-inventory "The botija", "A meter effect for the players nearby";
## inventory-hud "Effect line"; island-generation "The fishing village", "What the hotel holds instead
## of the family"; escape-routes "Almendrón route"; audio "A noise with a sound is heard on every
## screen"). The botija is data: played at a lit fire for 20 s, never spent, it lifts the morale of every
## living player within 5 tiles once a day each, 5 more when a Músico is among them, and its note is an
## 8-tile noise. A meter effect for the players nearby lands on each of them on its own claim, its
## conditions read over them; a plain meter effect still has none. The HUD's line says the Músico's 5
## only while he is near, added to the first. The village's third house always holds one, the generator
## shed half the time, and starting the almendrón hands its starter one. The host hears a noise the
## cues map to a sound (the botija's) and nothing for one they do not. The 1-player run through the shell
## is in test_la_botija_solo.gd, the networked one in test_la_botija_net.gd.

# The player's scene first: a test that loads the fire's script before the player's leaks scripts at
# exit (the two name each other), as test_a_la_brasa.gd's order shows.
const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const M := DataEnums.Meter
const T := DataEnums.Terrain
const K := ConditionData.Kind
const TILE: float = 16.0
const BOTIJA: StringName = &"botija"
const MUSICO: StringName = &"musico"
const VILLAGE_PATH: String = "res://resources/islands/variants/coast_cay_caserio.tres"
## The third house's roof on the village's rocky point.
const HOUSE_3: Rect2i = Rect2i(60, 37, 3, 3)
const STORM: StringName = &"storm_family"
const HOTEL: StringName = &"hotel"
const SHED: StringName = &"planta_electrica"
const STORM_INDEX: int = 5

var catalog: ContentCatalog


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


func _botija() -> ItemData:
	return catalog.get_entry(&"items", BOTIJA) as ItemData


# An offline session with its host's player, input off.
func _session() -> CoopSession:
	var session := SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	session.body(CoopSession.HOST_ID).player_input.enabled = false
	return session


# One more player in `session`, as peer `peer`, at `at` (the session's own spawn, as a joiner's).
func _join(session: CoopSession, peer: int, at: Vector2) -> PlayerBody:
	var body := session._spawn_player({"peer": peer, "position": at}) as PlayerBody
	session.players.add_child(body)
	body.player_input.enabled = false
	return body


static func _morale_effect(limit: EffectData.Limit = EffectData.Limit.NONE) -> EffectData:
	var effect := EffectData.new()
	effect.target = EffectData.Target.NEARBY_PLAYERS
	effect.meter = M.MORALE
	effect.amount = 5.0
	effect.radius_tiles = 5.0
	effect.limit = limit
	return effect


static func _musico_present() -> ConditionData:
	var condition := ConditionData.new()
	condition.kind = K.BACKGROUND_PRESENT
	condition.scope = ConditionData.Scope.PARTY
	condition.ref_id = MUSICO
	return condition


# --- the item ----------------------------------------------------------------------------------------


func test_the_botija_is_data() -> void:
	var item: ItemData = _botija()
	assert_not_null(item, "items/botija.tres")
	if item == null:
		return
	assert_eq(item.get_display_name("es"), "Botija")
	assert_eq(item.get_display_name("en"), "Botija", "the slang stays untranslated")
	assert_eq(item.category, ItemData.Category.ODDITY)
	assert_eq(item.tags, [DataEnums.ItemTag.CONTAINER] as Array[DataEnums.ItemTag], "an emptied jug")
	assert_eq(item.weight, 1.0, "an empty jug; the full one weighs 4")
	assert_eq(item.stack_size, 1)
	assert_eq(item.durability, 0, "it never wears out")
	assert_eq(item.spawn_weight, 0.0, "no tag spawn draws it: it lies only where its sources put it")
	assert_true(item.description_es.contains("En Cuba nada se bota: se reasigna."), "ITEMS.md's line")
	assert_eq(item.uses.size(), 1, "one use")
	var use: ItemUseData = item.uses[0]
	assert_eq(use.action, ItemUseData.UseAction.PLAY, "Tocar")
	assert_eq(use.time_s, 20.0)
	assert_false(use.spends_use, "never spent")
	assert_eq(use.conditions.size(), 1)
	assert_eq(use.conditions[0].kind, K.LIT_FIRE_NEARBY)
	assert_eq(use.conditions[0].radius_tiles, 2.0, "within 2 tiles of a lit fire, the wild tobacco's reach")
	assert_eq(use.effects.size(), 3, "the morale, the Músico's morale and the note")
	for index: int in 2:
		var morale: EffectData = use.effects[index]
		assert_eq(morale.kind, EffectData.Kind.METER_ADD)
		assert_eq(morale.meter, M.MORALE)
		assert_eq(morale.amount, 5.0)
		assert_eq(morale.target, EffectData.Target.NEARBY_PLAYERS)
		assert_eq(morale.radius_tiles, 5.0)
		assert_eq(morale.limit, EffectData.Limit.ONCE_PER_DAY)
	assert_true(use.effects[0].conditions.is_empty(), "the first 5 for everyone near")
	assert_eq(use.effects[1].conditions.size(), 1, "the second only with a Músico among them")
	var musico: ConditionData = use.effects[1].conditions[0]
	# Re-pinned 2026-12-22 (los-recuerdos-que-faltan): whoever plays songs, the Músico or a casete.
	assert_eq(musico.kind, K.PERK_PRESENT)
	assert_eq(musico.scope, ConditionData.Scope.PARTY)
	assert_eq(musico.perk, DataEnums.Perk.PLAYS_SONGS)
	var note: EffectData = use.effects[2]
	assert_eq(note.kind, EffectData.Kind.NOISE)
	assert_eq(note.radius_tiles, 8.0, "smaller than the guamo's 15")
	assert_eq(note.ref_id, BOTIJA, "the note's source names the botija")


func test_the_botija_has_its_icon() -> void:
	var item: ItemData = _botija()
	assert_not_null(item.sprite)
	assert_eq(item.sprite.resource_path, "res://assets/art/items/botija.png")
	assert_eq(item.sprite.get_size(), Vector2(16, 16))
	var jug := catalog.get_entry(&"items", &"bidon") as ItemData
	assert_ne(item.sprite.get_image().get_data(), jug.sprite.get_image().get_data(), "not the full jug's icon")


# --- a meter effect for the players nearby ------------------------------------------------------------


func test_a_nearby_effect_lands_on_the_players_within_its_radius() -> void:
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.global_position = Vector2(100.0, 100.0)
	var near := _join(session, 2, host.global_position + Vector2(4.0 * TILE, 0.0))
	var far := _join(session, 3, host.global_position + Vector2(0.0, 7.0 * TILE))
	for body: PlayerBody in [host, near, far]:
		body.meters.morale = 50.0
	assert_eq(EffectApplier.players_nearby(host, 5.0), [host, near] as Array[PlayerBody], "the actor first, then who stands within 5 tiles")
	EffectApplier.apply(_morale_effect(), host, host)
	assert_eq(host.meters.morale, 55.0, "the one who played it")
	assert_eq(near.meters.morale, 55.0, "4 tiles off")
	assert_eq(far.meters.morale, 50.0, "7 tiles off: nothing")


func test_a_limited_nearby_effect_lands_once_a_day_on_each() -> void:
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.global_position = Vector2(100.0, 100.0)
	var near := _join(session, 2, host.global_position + Vector2(3.0 * TILE, 0.0))
	host.meters.morale = 50.0
	near.meters.morale = 50.0
	var once := _morale_effect(EffectData.Limit.ONCE_PER_DAY)
	EffectApplier.apply(once, host, host)
	EffectApplier.apply(once, near, near)
	assert_eq(host.meters.morale, 55.0)
	assert_eq(near.meters.morale, 55.0, "the teammate's own note that day gives nobody more")
	WeatherManager.sky.clock.day += 1
	EffectApplier.apply(once, near, near)
	assert_eq(host.meters.morale, 60.0, "the next day, again")
	assert_eq(near.meters.morale, 60.0)


func test_a_player_who_claimed_it_is_skipped_and_a_newcomer_is_not() -> void:
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.global_position = Vector2(100.0, 100.0)
	var once := _morale_effect(EffectData.Limit.ONCE_PER_DAY)
	host.meters.morale = 50.0
	EffectApplier.apply(once, host, host)
	var late := _join(session, 2, host.global_position + Vector2(2.0 * TILE, 0.0))
	late.meters.morale = 50.0
	EffectApplier.apply(once, host, host)
	assert_eq(host.meters.morale, 55.0, "already lifted today")
	assert_eq(late.meters.morale, 55.0, "who was not there the first time is lifted the second")


func test_the_dead_and_the_departed_are_not_near() -> void:
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.global_position = Vector2(100.0, 100.0)
	var dead := _join(session, 2, host.global_position + Vector2(TILE, 0.0))
	var gone := _join(session, 3, host.global_position + Vector2(0.0, TILE))
	dead.meters.dead = true
	gone.left_island = true
	assert_eq(EffectApplier.players_nearby(host, 5.0), [host] as Array[PlayerBody])


func test_a_body_in_no_session_is_the_only_player_nearby() -> void:
	var bare := PLAYER_SCENE.instantiate() as PlayerBody
	bare.local_player = false
	add_child_autofree(bare)
	bare.meters.morale = 50.0
	assert_eq(EffectApplier.players_nearby(bare, 5.0), [bare] as Array[PlayerBody])
	EffectApplier.apply(_morale_effect(EffectData.Limit.ONCE_PER_DAY), bare, bare)
	assert_eq(bare.meters.morale, 55.0, "solo, the lone player")


func test_a_condition_is_read_over_the_listeners() -> void:
	# crafting-inventory "A meter effect for the players nearby", scenario "A condition read over the
	# listeners".
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.background_id = MUSICO
	host.global_position = Vector2(100.0, 100.0)
	var client := _join(session, 2, host.global_position + Vector2(3.0 * TILE, 0.0))
	client.background_id = &"pescador"
	host.meters.morale = 50.0
	client.meters.morale = 50.0
	var with_musico := _morale_effect(EffectData.Limit.ONCE_PER_DAY)
	with_musico.conditions = [_musico_present()] as Array[ConditionData]
	EffectApplier.apply(with_musico, client, client)
	assert_eq(host.meters.morale, 55.0, "the Músico himself")
	assert_eq(client.meters.morale, 55.0, "and the one who played, with a Músico among them")
	WeatherManager.sky.clock.day += 1
	host.global_position = client.global_position + Vector2(6.0 * TILE, 0.0)
	EffectApplier.apply(with_musico, client, client)
	assert_eq(host.meters.morale, 55.0, "6 tiles off: not among the players nearby")
	assert_eq(client.meters.morale, 55.0, "and no Músico among those who are")
	host.global_position = client.global_position + Vector2(2.0 * TILE, 0.0)
	EffectApplier.apply(with_musico, client, client)
	assert_eq(client.meters.morale, 60.0, "a failed condition claimed nothing: back near him, the day's 5 lands")


func test_no_plain_meter_effect_carries_conditions() -> void:
	# The applier reads a meter effect's conditions only for the players nearby (la-botija D3); a
	# plain one (on the actor or a target) would land whatever they say. This scan keeps it so: give
	# a plain meter effect conditions only after `_add_meter` reads them.
	var offenders: PackedStringArray = []
	var files: PackedStringArray = []
	_tres_files("res://resources", files)
	for path: String in files:
		for offender: String in _plain_meter_effects_with_conditions(path):
			offenders.append(offender)
	assert_eq(offenders, PackedStringArray(), "plain meter effects with conditions")
	assert_gt(files.size(), 300, "the scan read the content (%d files)" % files.size())


func _tres_files(dir_path: String, into: PackedStringArray) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_tres_files(dir_path.path_join(sub), into)
	for file: String in dir.get_files():
		if file.ends_with(".tres"):
			into.append(dir_path.path_join(file))


# The effects of `path` (read as text, so no resource is loaded) that add to a meter on the actor or a
# target and list conditions.
static func _plain_meter_effects_with_conditions(path: String) -> PackedStringArray:
	var found: PackedStringArray = []
	var text: String = FileAccess.get_file_as_string(path)
	var script_ids: PackedStringArray = []
	for line: String in text.split("\n"):
		if line.begins_with("[ext_resource") and line.contains("res://scripts/data/effect_data.gd"):
			var at: int = line.find(" id=\"")
			if at >= 0:
				script_ids.append(line.substr(at + 5).get_slice("\"", 0))
	if script_ids.is_empty():
		return found
	for block: String in text.split("\n[sub_resource"):
		var is_effect: bool = false
		for id: String in script_ids:
			if block.contains("script = ExtResource(\"%s\")" % id):
				is_effect = true
		if not is_effect:
			continue
		var kind: int = EffectData.Kind.METER_ADD
		var target: int = EffectData.Target.ACTOR
		var conditions: bool = false
		for line: String in block.split("\n"):
			if line.begins_with("kind = "):
				kind = line.substr(7).to_int()
			elif line.begins_with("target = "):
				target = line.substr(9).to_int()
			elif line.begins_with("conditions = ") and line.contains("SubResource("):
				conditions = true
		if kind == EffectData.Kind.METER_ADD and conditions and target != EffectData.Target.NEARBY_PLAYERS:
			found.append("%s: %s" % [path, block.get_slice("\n", 0)])
	return found


# --- the HUD's line ------------------------------------------------------------------------------------


func test_the_line_says_the_musicos_five_only_with_a_musico_near() -> void:
	var session := _session()
	var host := session.body(CoopSession.HOST_ID)
	host.global_position = Vector2(100.0, 100.0)
	host.meters.morale = 50.0
	var words := HudText.load_default()
	var use: ItemUseData = _botija().uses[0]
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +5", "Hace ruido"]), "alone, no Músico")
	var musico := _join(session, 2, host.global_position + Vector2(3.0 * TILE, 0.0))
	musico.background_id = MUSICO
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +10", "Hace ruido"]), "a Músico 3 tiles off: the two fives as one")
	assert_eq(EffectLine.parts(use, host, null, words, "en"), PackedStringArray(["Morale +10", "Makes noise"]))
	musico.global_position = host.global_position + Vector2(6.0 * TILE, 0.0)
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +5", "Hace ruido"]), "6 tiles off: not near")
	host.meters.morale = 98.0
	musico.global_position = host.global_position + Vector2(TILE, 0.0)
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +10 (cabían 2)", "Hace ruido"]), "what would land, summed")
	# cada-loco-con-su-tema: a friend in low spirits beside a player in high ones gets all of it.
	musico.meters.morale = 40.0
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +10", "Hace ruido"]), "the friend has room for it")
	musico.meters.morale = 100.0
	host.meters.morale = 100.0
	assert_eq(EffectLine.parts(use, host, null, words, "es"), PackedStringArray(["Ánimo +10 (no cabe)", "Hace ruido"]), "nobody near has")
	host.background_id = MUSICO
	musico.global_position = host.global_position + Vector2(9.0 * TILE, 0.0)
	assert_eq(EffectLine.parts(use, host, null, words, "es", true), PackedStringArray(["Ánimo +10", "Hace ruido"]), "the card: the player is the Músico")


# --- where it is found ---------------------------------------------------------------------------------


func test_the_villages_third_house_holds_a_botija() -> void:
	var coast := catalog.get_entry(&"islands", &"coast_cay") as IslandLayoutData
	var built := IslandLayout.build(ChainVariants.layout_as(coast, coast.variant(&"caserio")))
	assert_eq(built.problems().size(), 0)
	var cells: Array[Vector2i] = []
	for pickup: Dictionary in built.pickups:
		if pickup["item_id"] == BOTIJA:
			cells.append(pickup["cell"])
			assert_eq(int(pickup["count"]), 1)
			assert_eq(pickup["respawn"], DataEnums.RespawnTrigger.NEVER, "one for the stay")
	assert_eq(cells.size(), 1, "one botija in the village, always")
	if cells.is_empty():
		return
	assert_true(HOUSE_3.has_point(cells[0]), "in the third house, %s" % cells[0])
	assert_true(built.terrain.is_shaded(cells[0]), "under its roof")
	assert_eq(built.terrain.terrain_at(cells[0]), T.ROCK, "on the house's floor")
	var standard := IslandLayout.build(coast)
	for pickup: Dictionary in standard.pickups:
		assert_ne(pickup["item_id"], BOTIJA, "the standard coast cay has none")


func test_the_generator_shed_holds_one_half_the_time() -> void:
	var shed := catalog.get_entry(&"pois", SHED) as PoiData
	var row: SpawnEntryData = null
	for entry: SpawnEntryData in shed.loot:
		if entry.ref_id == BOTIJA:
			row = entry
	assert_not_null(row, "the shed lists a botija")
	if row == null:
		return
	assert_eq(row.chance, 0.5)
	assert_eq(row.count, Vector2i(1, 1))
	assert_eq(row.within_tiles, 2, "by the shed, like its drums")
	var chain := catalog.get_entry(&"chains", STORM) as ChainData
	var with_one: int = 0
	ChainVariants.pin(STORM, HOTEL)
	for seed_value: int in range(1, 81):
		var island: GeneratedIsland = IslandSource.reef_island(chain, STORM_INDEX, seed_value, catalog)
		var here: int = 0
		for pickup: Dictionary in island.built.pickups:
			if pickup["item_id"] == BOTIJA:
				assert_eq(pickup["group"], SHED, "seed %d: only the shed lays one" % seed_value)
				here += int(pickup["count"])
		assert_lte(here, 1, "seed %d: never more than one" % seed_value)
		with_one += here
	ChainVariants.unpin_all()
	assert_between(with_one, 24, 56, "about half of 80 hotels (%d)" % with_one)
	gut.p("80 hotels: %d with a botija in the shed" % with_one)


func test_the_family_storm_key_has_none() -> void:
	var chain := catalog.get_entry(&"chains", STORM) as ChainData
	ChainVariants.pin(STORM, &"")
	for seed_value: int in [1, 2, 3]:
		var island: GeneratedIsland = IslandSource.reef_island(chain, STORM_INDEX, seed_value, catalog)
		for pickup: Dictionary in island.built.pickups:
			assert_ne(pickup["item_id"], BOTIJA, "seed %d: the family's key holds no shed" % seed_value)
	ChainVariants.unpin_all()


func test_starting_the_almendron_hands_its_starter_a_botija() -> void:
	var route := catalog.get_entry(&"routes", &"almendron") as RouteData
	var given: Array[StringName] = []
	for effect: EffectData in route.on_start_effects:
		if effect.kind == EffectData.Kind.GIVE_ITEM:
			given.append(effect.ref_id)
			assert_eq(effect.count, 1)
			assert_eq(effect.target, EffectData.Target.ACTOR, "the starter")
	assert_eq(given, [BOTIJA] as Array[StringName], "the emptied fuel jug")
	var session := _session()
	var starter := session.body(CoopSession.HOST_ID)
	for effect: EffectData in route.on_start_effects:
		if effect.kind == EffectData.Kind.GIVE_ITEM:
			EffectApplier.apply(effect, starter, starter)
	assert_eq(starter.inventory.count_id(BOTIJA), 1, "in the starter's bag")


# --- the note on every screen -------------------------------------------------------------------------


func test_the_cues_map_the_botijas_noise_to_its_note() -> void:
	var tuning := CreatureSoundTuning.standard()
	# Re-pinned 2026-12-22 (los-recuerdos-que-faltan): the casete's crackle and the thrown ball.
	# Re-pinned 2026-12-22 (la-balsa-suena): the almendrón's engine.
	# Re-pinned 2026-12-22 (las-manos-suenan): the maracas, and the living room's wall coming down.
	# Re-pinned 2026-12-22 (la-guardia-y-los-bichos): the ones who watch, heard as they give a player away.
	assert_eq(tuning.noise_sound_ids, {&"almendron": &"almendron_start", BOTIJA: &"botija_note", &"casete_son": &"radio_sintonia", &"chivato": &"informer_call", &"comite": &"informer_call", &"conch_horn": &"guamo", &"inspector": &"guard_whistle", &"maracas": &"maracas", &"pared": &"wall_fall", &"pelota_firmada": &"swing", &"pelota": &"swing"} as Dictionary[StringName, StringName])
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	assert_not_null(bank.entry(&"botija_note"), "the note is in the bank")


func test_the_host_hears_a_mapped_noise_and_nothing_for_another() -> void:
	var session := _session()
	var heard: Array = []
	session.noise_heard.connect(func(at: Vector2, source: StringName) -> void: heard.append([at, source]))
	session.events.make_noise(Vector2(40.0, 8.0), 8.0, BOTIJA)
	assert_eq(heard, [[Vector2(40.0, 8.0), BOTIJA]], "the botija's note, once, at its place")
	session.events.make_noise(Vector2(40.0, 8.0), 15.0, &"guamo")
	session.events.make_noise(Vector2(40.0, 8.0), 12.0, &"fight")
	assert_eq(heard.size(), 1, "a noise with no sound of its own is told to nobody")
