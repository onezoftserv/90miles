extends GutTest
## las-rarezas, 1 player, offline: the wreck oddities do what their words say. The GPS wakes beside a
## truck battery and steers the next crossing that has a current; the cigars lift Ánimo by a fire and
## their smoke reaches the boat; the newspaper burns or is read; the hand pump bails; the freighter's
## log reads an entry at a time.

const BATTERY: StringName = &"wreck_battery"
const FLAG: StringName = &"gps_rumbo"
const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const TILE: float = 16.0
const PLACES: Dictionary[StringName, Array] = {
	&"gps": [&"cueva_de_la_radio"],
	&"habanos": [&"casco_carguero", &"lancha_turistica"],
	&"periodico": [&"casco_carguero", &"keepers_house"],
	&"bomba_achique": [&"casco_carguero", &"esquife_varado"],
}

var settings_path: String = UserTmp.path("test_las_rarezas_settings.cfg")
var words: HudText = HudText.load_default()


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _item(id: StringName) -> ItemData:
	return GameState.content.get_entry(&"items", id) as ItemData


# A lone body holding only `id` in its first slot.
func _holding(session: CoopSession, id: StringName, count: int = 1) -> PlayerBody:
	var body := session.body(1)
	for slot: InventorySlot in body.inventory.slots:
		slot.clear()
	body.inventory.add(id, count)
	return body


func test_every_oddity_lies_somewhere_and_moves_no_other_find() -> void:
	for id: StringName in PLACES:
		for poi_id: StringName in PLACES[id]:
			var poi := GameState.content.get_entry(&"pois", poi_id) as PoiData
			var rows: Array = poi.loot.filter(func(row: SpawnEntryData) -> bool: return row.ref_id == id)
			assert_eq(rows.size(), 1, "%s at %s" % [id, poi_id])
			if rows.size() == 1:
				assert_true(rows[0].laid_last and rows[0].own_dice, "%s at %s moves nothing" % [id, poi_id])
				assert_between(rows[0].chance, 0.2, 0.7)


func test_solo_the_gps_wakes_only_beside_a_battery_and_reads_once() -> void:
	var session := CrossingRig.make_session(self, 1)
	var keeper := HeavyLoads.new()
	keeper.name = HeavyLoads.NAME
	session.add_child(keeper)
	assert_eq(HeavyLoads.of(session), keeper)
	var body := _holding(session, &"gps")
	assert_false(session.use_for(1, 0, 0, 0), "nothing to plug it into")
	assert_eq(body.inventory.count_id(&"gps"), 1)
	assert_eq(ItemUser.failed_condition(body, 0, 0).kind, ConditionData.Kind.POWER_NEARBY)
	assert_false(words.refusal(&"need_power", "es").is_empty())
	var battery := keeper.lay(BATTERY, body.global_position + Vector2(5.0 * TILE, 0.0))
	assert_false(session.use_for(1, 0, 0, 0), "five tiles is too far for the wire")
	battery.global_position = body.global_position + Vector2(TILE, 0.0)
	assert_true(session.use_for(1, 0, 0, 0))
	assert_true(session.run_record.has_flag(FLAG))
	assert_eq(body.inventory.count_id(&"gps"), 0, "one reading")
	assert_false(words.flag_line(FLAG, "es").is_empty(), "every player reads what it said")


func test_solo_the_reading_holds_the_course_for_one_crossing() -> void:
	var session := CrossingRig.make_session(self, 1)
	var record := session.run_record
	record.set_flag(FLAG)
	var calm := CrossingRig.launch_on(session, &"raft", [1] as Array[int], 100.0, 60.0)
	calm.drift.take_fix(calm.route, record)
	assert_true(record.has_flag(FLAG), "a crossing with no current keeps it for later")
	calm.free()
	var sailing := CrossingRig.launch_on(session, &"tarp_sail", [1] as Array[int], 100.0, 60.0)
	assert_eq(sailing.drift.mode_of(sailing), CrossingDrift.Mode.STEERED, "the lone rider only steers")
	sailing.drift.take_fix(sailing.route, record)
	assert_eq(sailing.drift.mode_of(sailing), CrossingDrift.Mode.HELD)
	CrossingRig.run(sailing, 10.0)
	assert_eq(sailing.drift.offset_tiles, 0.0, "no push at all")
	assert_false(record.has_flag(FLAG), "spent")
	sailing.free()
	var next := CrossingRig.launch_on(session, &"tarp_sail", [1] as Array[int], 100.0, 60.0)
	next.drift.take_fix(next.route, record)
	CrossingRig.run(next, 10.0)
	assert_gt(next.drift.offset_tiles, 0.0, "the one after drifts again")


func test_solo_the_pump_halves_a_leak_and_softens_the_squall() -> void:
	var lost: Array[Vector2] = []
	for id: StringName in [&"cloth", &"bomba_achique"]:
		var crossing := CrossingRig.make(self, &"raft", 1, 100.0, 90.0)
		_holding(crossing.session(), id)
		crossing.leaks.open(0, true, crossing.tuning.max_leaks)
		CrossingRig.run(crossing, 10.0)
		var leaked: float = 100.0 - crossing.integrity.value
		crossing._squall()
		lost.append(Vector2(leaked, 100.0 - leaked - crossing.integrity.value))
	assert_gt(lost[0].x, 0.0)
	assert_almost_eq(lost[1].x, lost[0].x * 0.5, 0.01, "a leak")
	assert_almost_eq(lost[1].y, lost[0].y * 0.7, 0.01, "the squall")


func test_solo_a_cigar_wants_a_fire_and_sends_up_a_puff() -> void:
	var session := CrossingRig.make_session(self, 1)
	var body := _holding(session, &"habanos", 2)
	body.meters.morale = 40.0
	assert_false(session.use_for(1, 0, 0, 0), "no fire")
	var fire := Node2D.new()
	session.add_child(fire)
	fire.global_position = body.global_position + Vector2(TILE, 0.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)
	assert_true(session.use_for(1, 0, 0, 0))
	assert_almost_eq(body.meters.morale, 55.0, 0.1)
	assert_eq(session.events.puff_count, 1)
	assert_eq(session.events.last_puff_position, body.global_position)
	assert_eq(body.inventory.count_id(&"habanos"), 1)


func test_solo_the_newspaper_lights_a_fire_or_lifts_animo_once() -> void:
	var paper := _item(&"periodico") as TextData
	assert_true(paper.tags.has(DataEnums.ItemTag.TINDER))
	assert_eq(paper.stack_size, 10)
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	await wait_physics_frames(2)
	var session := shell.session
	var body := _holding(session, &"periodico", 10)
	body.player_input.enabled = false
	body.meters.morale = 40.0
	assert_true(session.use_for(1, 0, 0, 0))
	assert_almost_eq(body.meters.morale, 45.0, 0.1, "+5 the first time")
	assert_true(session.use_for(1, 0, 0, 0))
	assert_almost_eq(body.meters.morale, 45.0, 0.1, "old news the second")
	assert_eq(body.inventory.count_id(&"periodico"), 10, "reading spends no sheet")


func test_the_freighters_log_lies_by_the_hull_and_fits_the_card() -> void:
	var table := load("res://resources/found_pages.tres") as FoundPageTable
	var rows: Array = table.pages.filter(func(page: FoundPage) -> bool: return page.item_id == &"diario_capitan")
	assert_eq(rows.size(), 1)
	assert_eq(rows[0].poi_id, &"casco_carguero")
	var log_book := _item(&"diario_capitan") as TextData
	assert_eq(log_book.entries.size(), 4)
	for entry: TextEntryData in log_book.entries:
		assert_false(entry.body_es.is_empty() or entry.body_en.is_empty())
