extends GutTest
## creatures-ai "First creatures": the three files load, pass the content check and are read as data.

var temp_root: String = UserTmp.path("test_creature_content")


func after_each() -> void:
	FsHelpers.remove_tree(temp_root)


func _creature(id: StringName) -> CreatureData:
	return GameState.content.get_entry(&"creatures", id) as CreatureData


func test_the_three_creatures_load_with_their_numbers() -> void:
	var shark := _creature(&"reef_shark")
	var crab := _creature(&"land_crab")
	var gull := _creature(&"seagull")
	for data: CreatureData in [shark, crab, gull]:
		assert_not_null(data)
		assert_false(data.name_es.is_empty())
		assert_gt(data.health, 0)
		assert_gt(data.speed_tiles_s, 0.0)
		assert_false(data.domains.is_empty())
		assert_false(data.spawn_rules.is_empty())
	assert_eq(shark.behavior, CreatureData.Behavior.PATROL_CIRCLE_STRIKE)
	assert_eq(crab.behavior, CreatureData.Behavior.NIGHT_THIEF)
	assert_eq(gull.behavior, CreatureData.Behavior.SWOOP_STEAL)
	assert_eq(shark.damage, 25.0)
	assert_eq(shark.circle_time_s, Vector2(6.0, 10.0))
	assert_eq(shark.retreat_time_s, 4.0)
	assert_eq(shark.low_energy_threshold, 20.0)
	assert_eq(shark.keep_off_shore_tiles, 2)
	assert_eq(crab.spawn_rules[0].count, Vector2i(6, 6))
	assert_true(crab.spawn_rules[0].per_beach)
	assert_eq(crab.spawn_rules[0].phases, [DataEnums.DayPhase.NIGHT])
	assert_eq(gull.spawn_rules[0].anchor, CreatureSpawnRuleData.Anchor.NEST_PALM)
	assert_eq(gull.spawn_rules[0].count, Vector2i(2, 2))


func test_perch_ride_is_appended_after_trade_or_rob_and_both_new_machines_load() -> void:
	# creature-perch-ride: appended, so no saved behavior number moves.
	assert_eq(CreatureData.Behavior.PERCH_RIDE, CreatureData.Behavior.TRADE_OR_ROB + 1)
	# island-threats re-pin: NIGHT_RAID and NEST are appended after it, so PERCH_RIDE is no longer the
	# last one; what the test protects (no saved behavior number moves) is pinned by number instead.
	assert_eq(CreatureData.Behavior.PERCH_RIDE, 14)
	assert_eq(CreatureData.Behavior.NIGHT_RAID, CreatureData.Behavior.PERCH_RIDE + 1)
	assert_eq(CreatureData.Behavior.NEST, CreatureData.Behavior.NIGHT_RAID + 1)
	# perro-flaco re-pin (2026-12-10): STRAY_FOLLOW is appended after NEST for the stray dog's brain,
	# so NEST is no longer the last one.
	assert_eq(CreatureData.Behavior.STRAY_FOLLOW, CreatureData.Behavior.NEST + 1)
	# el-tigre re-pin (2026-12-11): TIGER_HUNT is appended after STRAY_FOLLOW for the reef boss.
	assert_eq(CreatureData.Behavior.STRAY_FOLLOW, 17)
	assert_eq(CreatureData.Behavior.TIGER_HUNT, CreatureData.Behavior.STRAY_FOLLOW + 1)
	# el-viejo re-pin (2026-12-13): NEST_GUARD is appended after TIGER_HUNT for the mangrove boss.
	assert_eq(CreatureData.Behavior.NEST_GUARD, CreatureData.Behavior.TIGER_HUNT + 1)
	# la-jauria re-pin (2026-12-14): PACK_HUNT is appended after NEST_GUARD for the resort's feral dogs,
	# so NEST_GUARD is no longer the last one.
	assert_eq(CreatureData.Behavior.NEST_GUARD, 19)
	assert_eq(CreatureData.Behavior.PACK_HUNT, CreatureData.Behavior.NEST_GUARD + 1)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.PACK_HUNT) is PackHunt)
	# ladrones-de-pesca re-pin (2026-12-15): CATCH_THIEF is appended after PACK_HUNT for the pelican
	# and the frigatebird, so PACK_HUNT is no longer the last one.
	assert_eq(CreatureData.Behavior.PACK_HUNT, 20)
	assert_eq(CreatureData.Behavior.CATCH_THIEF, CreatureData.Behavior.PACK_HUNT + 1)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.CATCH_THIEF) is CatchThief)
	# la-fauna-del-cruce re-pin (2026-12-14): the five crossing creatures' machines are appended after
	# CATCH_THIEF, in this order.
	assert_eq(CreatureData.Behavior.CLING_THIEF, CreatureData.Behavior.CATCH_THIEF + 1)
	assert_eq(CreatureData.Behavior.DRIFT_FIELD, CreatureData.Behavior.CLING_THIEF + 1)
	assert_eq(CreatureData.Behavior.LIGHT_LEAP, CreatureData.Behavior.DRIFT_FIELD + 1)
	assert_eq(CreatureData.Behavior.ESCORT_STRIKE, CreatureData.Behavior.LIGHT_LEAP + 1)
	assert_eq(CreatureData.Behavior.SURFACE_DIVE, CreatureData.Behavior.ESCORT_STRIKE + 1)
	assert_eq(CreatureData.Behavior.size(), CreatureData.Behavior.SURFACE_DIVE + 1, "the last one")
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.CLING_THIEF) is ClingThief)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.DRIFT_FIELD) is DriftField)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.LIGHT_LEAP) is LightLeap)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.ESCORT_STRIKE) is EscortStrike)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.SURFACE_DIVE) is SurfaceDive)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.NIGHT_RAID) is NightRaid)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.NEST) is Nest)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.PERCH_RIDE) is PerchRide)
	assert_true(CreatureBrain.for_behavior(CreatureData.Behavior.AMBIENT) is Ambient)


func test_the_content_check_reports_no_problem() -> void:
	assert_eq(ContentValidator.validate(GameState.content), PackedStringArray())


func test_the_sandbar_names_two_valid_nest_palms() -> void:
	var layout := preload("res://resources/islands/sandbar.tres") as IslandLayoutData
	var built := IslandLayout.build(layout)
	assert_eq(layout.nest_palms.size(), 2)
	for index: int in layout.nest_palms:
		assert_between(index, 0, built.palms.size() - 1)
	assert_eq(built.problems(), PackedStringArray())


func test_a_new_shark_from_data_only_runs_the_shark_brain() -> void:
	var data := (_creature(&"reef_shark")).duplicate() as CreatureData
	data.id = &"tiburon_prueba"
	FsHelpers.save_content(temp_root, "creatures", "tiburon_prueba", data)
	var catalog := ContentCatalog.new(temp_root)
	var made := Creature.make(catalog.get_entry(&"creatures", &"tiburon_prueba") as CreatureData)
	add_child_autofree(made)
	assert_true(made.brain is PatrolCircleStrike)
