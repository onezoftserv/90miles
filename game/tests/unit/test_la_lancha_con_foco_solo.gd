extends GutTest
## la-lancha-con-foco with exactly 1 player, offline: the patrol boat, which circles far offshore, is
## named as soon as it is well inside the view, and by night the line is about its light.

const DAY_S: float = 100.0
const HOUR_S: float = 30.0
const NIGHT_S: float = 16.0 * HOUR_S

var settings_path: String = UserTmp.path("test_la_lancha_con_foco_settings.cfg")
var perfil_path: String = Perfil.path_beside(UserTmp.path("test_la_lancha_con_foco_settings.cfg"))
var reef: FoodReef
var album: AlbumKeeper
var data: CreatureData


func before_each() -> void:
	_remove(perfil_path)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	data = GameState.content.get_entry(&"creatures", &"patrol_boat") as CreatureData


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_remove(settings_path)
	_remove(perfil_path)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The boat alone, `tiles` from the player at `clock_s`, and the album looking round once.
func _boat_at(tiles: Vector2, clock_s: float) -> Creature:
	await reef.land(self, settings_path)
	WeatherManager.sky.start_at(clock_s)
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
	var boat := reef.session.spawn_creature(data, reef.session.to_local(reef.body.global_position + tiles * CreatureNav.TILE))
	boat.set_physics_process(false)
	album.step(AlbumKeeper.GAP_S + AlbumKeeper.LOOK_S)
	return boat


func test_solo_the_boat_across_the_water_is_named_by_day() -> void:
	await _boat_at(Vector2(17.0, 0.0), DAY_S)
	assert_eq(album.said, [data.sight_line_es] as Array[String])


func test_solo_off_the_view_it_is_not() -> void:
	var boat := await _boat_at(Vector2(0.0, 12.0), DAY_S)
	assert_true(album.said.is_empty(), "twelve tiles down is below the view")
	boat.global_position = reef.body.global_position + Vector2(0.0, 8.0) * CreatureNav.TILE
	album.step(AlbumKeeper.LOOK_S)
	assert_eq(album.said.size(), 1)


func test_solo_by_night_the_line_is_about_its_light() -> void:
	await _boat_at(Vector2(12.0, 4.0), NIGHT_S)
	assert_eq(reef.session.climate.phase, DataEnums.DayPhase.NIGHT)
	assert_eq(album.said, [data.night_sight_line_es] as Array[String])


func test_other_creatures_keep_their_few_tiles() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var other := GameState.content.get_entry(&"creatures", id) as CreatureData
		assert_eq(other.seen_from_afar, id == &"patrol_boat", "%s" % id)
		assert_eq(other.night_sight_line_es.is_empty(), other.night_sight_line_en.is_empty(), "%s: both languages or none" % id)
		assert_lt(other.night_sight_line_es.length(), 70, "%s: short enough for a bubble" % id)
