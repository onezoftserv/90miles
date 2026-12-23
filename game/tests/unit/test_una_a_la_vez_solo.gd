extends GutTest
## una-a-la-vez, with exactly 1 player, offline: the line said the first time ever a kind is seen has its
## whole time before the next kind's; only one that can hurt cuts in, and what it cut is said again; with
## several in sight the one that can hurt goes first; and none is said, nor used up, while the player says
## something else or the shell's fade covers the picture.

var reef: FoodReef
var settings_path: String = UserTmp.path("test_una_a_la_vez_settings.cfg")
var perfil_path: String = Perfil.path_beside(settings_path)
var album: AlbumKeeper


func before_each() -> void:
	_remove(perfil_path)
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()
	await reef.land(self, settings_path)
	album = AlbumKeeper.of(reef.session)
	album.set_process(false)
	for creature: Creature in (reef.session.get_node(NodePath(SandbarIsland.CREATURES_NAME)) as CreatureSpawner).creatures():
		creature.queue_free()
	await wait_process_frames(1)
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	_remove(settings_path)
	_remove(perfil_path)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A creature of `id` standing `tiles` east of the player, and the line said of it.
func _put(id: StringName, tiles: float) -> String:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var made := reef.session.spawn_creature(data, reef.session.to_local(reef.body.global_position) + Vector2(16.0 * tiles, 0.0))
	made.set_physics_process(false)
	return data.sight_line_es


# The album's looks for `seconds`, as many as a run takes.
func _look(seconds: float) -> void:
	for _turn: int in roundi(seconds / AlbumKeeper.LOOK_S):
		album.step(AlbumKeeper.LOOK_S)


func _over_head() -> String:
	var bubble := reef.body.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


func test_two_harmless_kinds_take_turns() -> void:
	var near: String = _put(&"hutia", 2.0)
	var far: String = _put(&"pelican", 4.0)
	_look(1.0)
	assert_eq(album.said, [near] as Array[String], "the nearest first")
	_look(AlbumKeeper.show_s_for(near) - 1.0)
	assert_eq(_over_head(), near, "up for its whole time")
	assert_false(album.perfil.has_seen(&"pelican"), "the other is not used up")
	_look(1.0)
	assert_eq(album.said, [near, far] as Array[String], "then the other")


func test_one_that_can_hurt_cuts_in_and_the_harmless_line_is_said_again() -> void:
	var calm: String = _put(&"hutia", 2.0)
	_look(0.5)
	assert_eq(_over_head(), calm)
	var warning: String = _put(&"land_crab", 4.0)
	_look(0.5)
	assert_eq(_over_head(), calm, "not in its first second")
	_look(0.5)
	assert_eq(_over_head(), warning, "a warning does not wait")
	_look(AlbumKeeper.show_s_for(warning) - 0.5)
	assert_eq(_over_head(), warning, "and has its whole time")
	_look(1.0)
	assert_eq(_over_head(), calm, "then what it cut, once more")
	assert_eq(album.said, [calm, warning] as Array[String], "each kind is told once")


func test_the_one_that_can_hurt_goes_first_though_it_is_farther() -> void:
	var calm: String = _put(&"hutia", 2.0)
	var warning: String = _put(&"land_crab", 5.0)
	_look(0.5)
	assert_eq(album.said, [warning] as Array[String])
	_look(AlbumKeeper.show_s_for(warning) + 0.5)
	assert_eq(album.said, [warning, calm] as Array[String])


func test_a_harmless_kind_waits_while_the_player_says_something_else() -> void:
	var calm: String = _put(&"hutia", 2.0)
	reef.session.show_bubble(reef.body, "Tengo una sed que me bebo el Malecón.")
	_look(1.0)
	assert_eq(album.said, [] as Array[String])
	AlbumRig.free_bubble(album)
	_look(0.5)
	assert_eq(album.said, [calm] as Array[String])


func test_nothing_is_said_under_the_fade() -> void:
	var fade := ScreenFade.over(album)
	assert_not_null(fade, "the shell's fade")
	fade.set_process(false)
	fade.fade_out(Color.BLACK, 0.0)
	var warning: String = _put(&"land_crab", 3.0)
	_look(2.0)
	assert_eq(album.said, [] as Array[String], "nobody would read it")
	assert_false(album.perfil.has_seen(&"land_crab"), "and it is not used up")
	fade.fade_in(0.0)
	_look(0.5)
	assert_eq(album.said, [warning] as Array[String])
