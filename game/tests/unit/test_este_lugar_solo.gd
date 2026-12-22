extends GutTest
## este-lugar (island-generation "A place is told") with exactly 1 player, offline, through the game shell on
## the rocky key's quarry: coming near the quarry shows its name and words on the libreta's card, once ever:
## not again on this run, nor on a new profile read from the same file; it waits for a page already on the
## card and for a player on their feet; a place the island has broken is not told; and every standing
## place has a name and words that fit the card, in both languages.

const CANTERA: GDScript = preload("res://tests/unit/test_la_cantera_solo.gd")
const QUARRY: StringName = &"cantera"

var settings_path: String = UserTmp.path("test_este_lugar_solo_settings.cfg")
var shell: GameShell = null
var body: PlayerBody = null
var keeper: LugaresKeeper = null


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	Journey.use(CANTERA.PIEDRA_SOLO._piedra_journey())


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# Alone on the quarry key, far from the quarry, with an empty card and the keeper stepped by hand.
func _on_the_quarry_key() -> void:
	ChainVariants.pin(CANTERA.CHAIN, QUARRY)
	shell = CANTERA.SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return CANTERA.RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	body = shell.session.body(1)
	body.player_input.enabled = false
	body.set_physics_process(false)
	shell.island.with_creatures = false
	keeper = shell.travel.get_node(NodePath(LugaresKeeper.NODE_NAME)) as LugaresKeeper
	keeper.set_process(false)
	shell.travel.travel(shell.travel.next_id())
	await wait_until(func() -> bool: return is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CANTERA.CHAIN), CANTERA.LAND_S)
	_card().clear()


func _card() -> LibretaCard:
	return keeper.libreta_keeper.card


func _stand_by(id: StringName) -> void:
	body.position = IslandLayout.cell_center(shell.island.built.poi_cells[id]) + Vector2(0.0, 3.0 * IslandLayout.TILE)


func test_solo_the_quarry_is_told_once_ever() -> void:
	await _on_the_quarry_key()
	assert_true(shell.island.built.poi_cells.has(QUARRY))
	body.position = Vector2(-4000.0, -4000.0)
	assert_eq(keeper.look(), &"", "too far from anything")
	_stand_by(QUARRY)
	_card().show_page("x", "y", 60.0)
	assert_eq(keeper.look(), &"", "a page is being read")
	_card().clear()
	body.meters.last_stand = true
	assert_eq(keeper.look(), &"", "not to someone lying down")
	body.meters.last_stand = false
	assert_eq(keeper.look(), QUARRY)
	var quarry := GameState.content.get_entry(&"pois", QUARRY) as PoiData
	assert_eq(_card().header_shown(), quarry.name_es)
	assert_eq(_card().text_shown(), quarry.description_es)
	assert_false(body.hud_holds_interact, "nothing is held")
	_card().clear()
	assert_ne(keeper.look(), QUARRY, "told")
	assert_true(Perfil.load_from(Perfil.path_beside(settings_path)).knows_place(QUARRY), "and kept between runs")


func test_solo_a_broken_place_is_not_told() -> void:
	await _on_the_quarry_key()
	# The same island as the dark lighthouse and as any other, its one place the well where the quarry is.
	var well: StringName = &"lighthouse_well"
	var cell: Vector2i = shell.island.built.poi_cells[QUARRY]
	var here: IslandLayoutData = shell.island.layout
	var dark := here.duplicate() as IslandLayoutData
	dark.id = &"lighthouse_caridad_4"
	dark.set_meta(IslandLayoutWriter.CHAIN_META, &"lighthouse_caridad")
	dark.set_meta(ChainVariants.META, &"apagado")
	for layout: IslandLayoutData in [dark, here]:
		shell.island.layout = layout
		shell.island.built.poi_cells.clear()
		shell.island.built.poi_cells[well] = cell
		_stand_by(well)
		assert_eq(keeper.look(), &"" if layout == dark else well, "told only where its rope has not rotted")


func test_every_standing_place_has_words_that_fit_the_card() -> void:
	var count: int = 0
	for id: StringName in GameState.content.list_ids(&"pois"):
		var poi := GameState.content.get_entry(&"pois", id) as PoiData
		if not poi.stands:
			continue
		count += 1
		assert_true(LugaresKeeper.is_told(poi), "%s has words" % id)
		for locale: String in ["es", "en"]:
			assert_false(poi.get_display_name(locale).is_empty(), String(id))
			assert_lte(SignNote.wrap_count(poi.get_description(locale)), LibretaCard.MAX_LINES, "%s (%s) fits" % [id, locale])
	assert_gt(count, 20)
