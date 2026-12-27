extends GutTest
## un-tiburon-y-sangrando with exactly 1 player, offline: the first shark anybody ever sees is told as it
## is: "que no sangro... todavía" is not said by whoever is bleeding, the one it goes for.

const DAY_S: float = 100.0

var settings_path: String = UserTmp.path("test_un_tiburon_y_sangrando_settings.cfg")
var perfil_path: String = Perfil.path_beside(UserTmp.path("test_un_tiburon_y_sangrando_settings.cfg"))
var reef: FoodReef
var album: AlbumKeeper
var data: CreatureData


func before_each() -> void:
	_remove(perfil_path)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	data = GameState.content.get_entry(&"creatures", &"reef_shark") as CreatureData


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_remove(settings_path)
	_remove(perfil_path)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A shark three tiles from the player, who bleeds or not and has `energy`, and the album looking round once.
func _shark_beside(bleeding: bool, energy: float = 100.0) -> void:
	await reef.land(self, settings_path)
	WeatherManager.sky.start_at(DAY_S)
	album = AlbumKeeper.of(reef.session)
	album.set_process(false)
	# una-a-la-vez: nothing is said under the fade.
	ScreenFade.over(album).fade_in(0.0)
	for creature: Creature in (reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	album.said.clear()
	album.perfil.album_seen = PackedStringArray()
	reef.body.meters.set_status(DataEnums.Status.BLEEDING, bleeding)
	reef.body.meters.energy = energy
	var shark := reef.session.spawn_creature(data, reef.session.to_local(reef.body.global_position + Vector2(3.0, 0.0) * CreatureNav.TILE))
	shark.set_physics_process(false)
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)


func test_solo_whole_they_say_they_are_not_bleeding() -> void:
	await _shark_beside(false)
	assert_eq(album.said, [data.sight_line_es] as Array[String])


func test_solo_bleeding_they_say_that() -> void:
	await _shark_beside(true)
	assert_eq(album.said, [data.bleeding_sight_line_es] as Array[String])
	assert_string_contains(data.bleeding_sight_line_es, "sangrando")
	assert_string_contains(data.bleeding_sight_line_en, "bleeding")


func test_solo_worn_out_nobody_says_easy() -> void:
	# en-primera-persona: the other one it goes for is whoever has no strength left.
	assert_true(data.strike_conditions.has(CreatureData.TargetCondition.LOW_ENERGY))
	await _shark_beside(false, data.low_energy_threshold - 1.0)
	assert_eq(album.said, [data.worn_sight_line_es] as Array[String])
	assert_string_contains(data.worn_sight_line_es, "sin fuerzas")
	assert_string_contains(data.worn_sight_line_en, "worn out")


func test_solo_bleeding_comes_before_worn_out() -> void:
	await _shark_beside(true, data.low_energy_threshold - 1.0)
	assert_eq(album.said, [data.bleeding_sight_line_es] as Array[String])


func test_solo_tired_but_not_spent_is_whole() -> void:
	await _shark_beside(false, data.low_energy_threshold)
	assert_eq(album.said, [data.sight_line_es] as Array[String], "it does not strike at this much")


func test_both_languages_or_none_and_short_enough_for_a_bubble() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var other := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_eq(other.bleeding_sight_line_es.is_empty(), other.bleeding_sight_line_en.is_empty(), "%s: both languages or none" % id)
		assert_lt(other.bleeding_sight_line_es.length(), 70, "%s" % id)
		assert_lt(other.bleeding_sight_line_en.length(), 70, "%s" % id)
		assert_eq(other.worn_sight_line_es.is_empty(), other.worn_sight_line_en.is_empty(), "%s: both languages or none" % id)
		assert_lt(other.worn_sight_line_es.length(), 70, "%s" % id)
		assert_lt(other.worn_sight_line_en.length(), 70, "%s" % id)
