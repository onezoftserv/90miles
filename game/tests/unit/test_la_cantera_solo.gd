extends GutTest
## la-cantera with exactly 1 player, offline, through the game shell (island-generation "The quarry",
## "The quarry's flooded pit"; creatures-ai "The scorpion under the stone"; ui-shell "A hidden
## creature is seen once it shows"). On a journey whose second stop is the rocky key, pinned to the
## quarry: the lone player lands on "La cantera" (the map page names it so) and says the quarry's line
## once; the quarry stands with its pit and no colony; four to six scorpions hide round it as stones;
## the pit gives 20 cups through the interact path, one a second with no wait, and is dry for good; a
## hidden scorpion stings through worn sandals (15 health, 30 energy) and comes out, the album says its
## line once it is out and the libreta writes it after 10 s watched; the player's first fist brings
## one out and the second breaks it; a minute on the island prints no error. Pinned to the standard,
## the colony stands and no scorpion does.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const MAP_PAGE_SCENE: PackedScene = preload("res://scenes/shell/map_page.tscn")
const PIEDRA_SOLO: GDScript = preload("res://tests/unit/test_la_piedra_solo.gd")
const CHAIN: StringName = &"rock_colony"
const QUARRY: StringName = &"cantera"
const COLONY: StringName = &"colonia_de_aves"
const SCORPION: StringName = &"alacran"
const RAIN: StringName = &"rain_cup"
## pa-donde-queda: with the way the pit lies on this seed.
const LINE_ES: String = "Bloques cortaos... Esto fue una cantera. Allá pa'l sur tiene que haber agua."
const RUN_SEED: int = 1
const LAND_S: float = 20.0
var settings_path: String = UserTmp.path("test_la_cantera_solo_settings.cfg")
## The session's fight clock in these tests (a member: a lambda copies the locals it captures).
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(PIEDRA_SOLO._piedra_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the rocky key pinned to `variant_id` (&"" the standard), its creatures standing
# when `creatures`. Null when the travel did not land there.
func _on_the_rock(variant_id: StringName, creatures: bool) -> GameShell:
	ChainVariants.pin(CHAIN, variant_id)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = creatures
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.auto_advance = false
	await wait_physics_frames(2)
	return shell


static func _spawner(shell: GameShell) -> CreatureSpawner:
	return shell.session.get_node_or_null(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner


static func _clear(body: PlayerBody) -> void:
	for index: int in body.inventory.slots.size():
		body.inventory.take_stack(index)


static func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))


func test_a_lone_player_lands_on_the_quarry() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, true)
	assert_not_null(shell, "the lone player lands on the rocky key")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), QUARRY, "the quarry")
	assert_eq(IslandSource.source_id(layout), CHAIN, "still the rocky key")
	assert_eq(layout.get_display_name("es"), "La cantera", "its name")
	var built: IslandLayout = shell.island.built
	assert_true(built.poi_cells.has(QUARRY), "the quarry stands")
	assert_false(built.poi_cells.has(COLONY), "no bird colony")
	for id: StringName in [&"cueva_de_la_radio", &"mojon", &"pocetas"]:
		assert_true(built.poi_cells.has(id), "%s stands" % id)
	var pit := shell.session.get_node_or_null("Well_cantera") as Well
	assert_not_null(pit, "the pit is fitted")
	if pit != null:
		assert_eq(pit.cups_left, 20, "full")
		assert_eq(pit.look(), Well.LOOK_UP)
		assert_eq(pit.frames(), (GameState.content.get_entry(&"pois", QUARRY) as PoiData).fitting_frames, "drawn as the quarry")
	var spawner := _spawner(shell)
	assert_not_null(spawner, "creatures stand")
	if spawner == null or not built.poi_cells.has(QUARRY):
		return
	var stones: Array[Creature] = spawner.creatures(SCORPION)
	assert_between(stones.size(), 4, 6, "four to six scorpions")
	for scorpion: Creature in stones:
		assert_lte(_chebyshev(CreatureNav.cell_of(scorpion.position), built.poi_cells[QUARRY]), 5, "round the quarry")
		assert_false(scorpion.brain.shows(scorpion), "each a stone")
		assert_eq(scorpion.world, spawner.world, "on the island's world")
	for gull: Creature in spawner.creatures(&"gull_colony"):
		var ground: int = built.terrain.terrain_at(CreatureNav.cell_of(gull.position))
		assert_false([DataEnums.Terrain.ROCK, DataEnums.Terrain.CLIFF].has(ground), "no gulls roost on the rock")
	assert_false(multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer is ENetMultiplayerPeer, "no port opened")


func test_the_lone_player_says_the_quarry_line_once_and_the_map_names_it() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var watch: VariantWatch = shell.hud.variant_watch
	assert_not_null(watch, "the run HUD watches the island's variant")
	if watch == null:
		return
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_eq(watch.told, [QUARRY] as Array[StringName], "told once")
	assert_eq(watch.last_line, LINE_ES)
	var bubble := body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	assert_not_null(bubble, "the lone player says it")
	if bubble != null:
		assert_eq(bubble.text, LINE_ES)
	watch.step(60.0)
	await wait_physics_frames(10)
	assert_eq(watch.told.size(), 1, "once only")
	var page := MAP_PAGE_SCENE.instantiate() as MapPage
	add_child_autofree(page)
	page.bind(shell.session)
	assert_true(page.where_line().begins_with("La cantera · "), "the map page names it: %s" % page.where_line())


# cabos-de-los-textos: who cannot speak reads the line in the row, which holds two rows of letters: a longer one,
# as with the large letters of a phone, turns its pages.
func test_who_cannot_speak_reads_the_whole_line_in_the_row() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, false)
	assert_not_null(shell)
	if shell == null:
		return
	var watch: VariantWatch = shell.hud.variant_watch
	var notice: HudNotice = shell.hud.notice
	shell.session.body(1).meters.dead = true
	AlbumRig.free_bubble_in(shell.session)
	var lines := PackedStringArray([LINE_ES])
	for variant: ChainVariantData in (GameState.content.get_entry(&"chains", &"mangrove_maze") as ChainData).variants:
		lines.append_array([variant.landing_line("es"), variant.landing_line("en")])
	Letra.size = Letra.Size.LARGE
	for line: String in lines:
		notice.pages.clear()
		notice.clear()
		watch._write(line)
		var read := PackedStringArray()
		while not notice.shown_text().is_empty() and read.size() < 9:
			assert_lte(Letra.wrap(notice.shown_text(), HudNotice.TEXT_PX).size(), HudNotice.ROWS_MAX, "nothing of it is cut")
			read.append(notice.shown_text())
			notice.clear()
			notice.pages.step(0.1)
		assert_eq(" ".join(read), line)
	Letra.size = Letra.Size.NORMAL


func test_the_pit_gives_twenty_cups_and_is_dry_for_good() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, false)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var pit := shell.session.get_node("Well_cantera") as Well
	body.global_position = pit.global_position + Vector2(0.0, 12.0)
	_clear(body)
	assert_eq(pit.hold_time_for(body), Well.HOLD_S, "a 1 s hold")
	var cups: int = 0
	for draw: int in 20:
		assert_true(pit.enabled, "offered")
		pit.use(body)
		cups += body.inventory.count_id(RAIN)
		_clear(body)
	assert_eq(cups, 20, "twenty cups, one a draw, no wait")
	assert_true(pit.is_dry())
	assert_eq(pit.look(), Well.LOOK_DRY)
	assert_eq(pit.prompt_id_for(body), Well.PROMPT_DRY)
	pit.use(body)
	assert_eq(body.inventory.count_id(RAIN), 0, "dry")
	WeatherManager.sky.weather.start_weather(&"squall")
	WeatherManager.sky.weather.start_weather(&"calm")
	await wait_physics_frames(5)
	assert_true(pit.is_dry(), "a squall does not fill it")
	assert_eq(pit.cups_left, 0)


func test_a_hidden_scorpion_stings_through_sandals_and_is_seen_once_out() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, true)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var spawner := _spawner(shell)
	var stones: Array[Creature] = spawner.creatures(SCORPION)
	assert_false(stones.is_empty(), "a scorpion to step on")
	if stones.is_empty():
		return
	var album := AlbumKeeper.of(shell.session)
	var notes := ApuntesKeeper.of(shell.session)
	album.set_process(false)
	notes.set_process(false)
	# la-iguana: the key's iguanas are no news here, so the scorpion is the only kind to see.
	album.perfil.album_seen = PackedStringArray(["iguana"])
	AlbumRig.hush(album)
	var scorpion: Creature = stones[0]
	_clear(body)
	body.inventory.add(&"sandals", 1)
	for index: int in body.inventory.slots.size():
		if body.inventory.slots[index].item_id == &"sandals":
			assert_true(Equipo.toggle(body.inventory, index), "sandals on")
	# Beside it, the album sees a stone.
	body.global_position = scorpion.global_position + Vector2(40.0, 0.0)
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said, [] as Array[String], "a stone says nothing")
	var health: float = body.meters.health
	var energy: float = body.meters.energy
	body.global_position = scorpion.global_position
	await wait_physics_frames(3)
	assert_almost_eq(body.meters.health, health - 15.0, 0.5, "stung through the sandals")
	assert_lt(body.meters.energy, energy - 25.0, "and 30 energy gone")
	assert_true(scorpion.brain.shows(scorpion), "out with its tail up")
	body.global_position = scorpion.global_position + Vector2(40.0, 0.0)
	body.velocity = Vector2.ZERO
	album.step(AlbumKeeper.LOOK_S)
	var data := GameState.content.get_entry(&"creatures", SCORPION) as CreatureData
	assert_eq(album.said, [data.sight_line_es] as Array[String], "its line once it shows")
	# bicho-que-se-ve-venir: nobody takes notes with the sting still burning; the scorpion stays out for longer than that.
	notes.step(0.1)
	assert_false(notes.apuntes.has(SCORPION), "not while it burns")
	assert_gt(data.retreat_time_s, notes.table.calm_after_s + notes.table.watch_s, "there is time for it on the same sting")
	notes.step(notes.table.calm_after_s)
	notes.step(10.0)
	assert_true(notes.apuntes.has(SCORPION), "the libreta writes it after 10 s watched while it is out")


func test_the_first_fist_brings_one_out_and_the_second_breaks_it() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, true)
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	var session := shell.session
	session.clock = func() -> float: return now_s
	var stones: Array[Creature] = _spawner(shell).creatures(SCORPION)
	if stones.is_empty():
		fail_test("no scorpion")
		return
	var scorpion: Creature = stones[0]
	_clear(body)
	body.global_position = scorpion.global_position + Vector2(14.0, 0.0)
	assert_eq(session.attack_for(1), Pelea.Outcome.HIT, "a fist on the stone")
	assert_true(is_instance_valid(scorpion) and scorpion.brain.shows(scorpion), "out from under it")
	assert_eq((scorpion.brain as StaticHazard).pricks, 0, "the blow stings nobody")
	now_s += 2.0
	assert_eq(session.attack_for(1), Pelea.Outcome.KILLED, "the second fist breaks it")
	await wait_process_frames(2)
	assert_false(is_instance_valid(scorpion), "gone")


func test_a_minute_on_the_quarry_prints_no_error() -> void:
	var shell: GameShell = await _on_the_rock(QUARRY, true)
	assert_not_null(shell)
	if shell == null:
		return
	var stones: int = _spawner(shell).creatures(SCORPION).size()
	var sky := WeatherManager.sky
	for second: int in 60:
		sky.advance(1.0)
		await wait_physics_frames(2)
	assert_true(is_instance_valid(shell.island), "still on the island")
	assert_eq(shell.island.layout.get_display_name("es"), "La cantera")
	assert_eq(_spawner(shell).creatures(SCORPION).size(), stones, "the stones lie where they were")
	for scorpion: Creature in _spawner(shell).creatures(SCORPION):
		assert_false(scorpion.brain.shows(scorpion), "nobody stepped on them")


func test_the_standard_rocky_key_keeps_its_colony_and_no_scorpion() -> void:
	var shell: GameShell = await _on_the_rock(&"", true)
	assert_not_null(shell)
	if shell == null:
		return
	var layout: IslandLayoutData = shell.island.layout
	assert_eq(ChainVariants.variant_id(layout), &"", "the standard")
	assert_eq(layout.get_display_name("es"), "El cayo de piedra")
	assert_true(shell.island.built.poi_cells.has(COLONY), "the colony stands")
	assert_false(shell.island.built.poi_cells.has(QUARRY), "no quarry")
	assert_null(shell.session.get_node_or_null("Well_cantera"), "no pit")
	assert_eq(_spawner(shell).creatures(SCORPION).size(), 0, "no scorpion")
	var watch: VariantWatch = shell.hud.variant_watch
	watch.step(VariantWatch.DELAY_S + 0.1)
	assert_true(watch.told.is_empty(), "nothing said")
