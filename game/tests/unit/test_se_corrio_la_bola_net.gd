extends GutTest
## se-corrio-la-bola with two real games over ENet (ShellHarness): a companion's news is over its head for
## everybody on the island, so whoever walks up next does not make it say it again; and a friend's second
## death is given its minute like the first. test_se_corrio_la_bola plays the same alone, offline.

const SYNC_S: float = 10.0
const CHINO: StringName = &"el_chino"
const ACTA: StringName = &"ya_hay_acta"

var shells: ShellHarness
var host: GameShell
var papo: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	# The test turns the host's clock by hand.
	_keeper().news.set_physics_process(false)
	_keeper().companions._join(CHINO, _body(1).global_position + Vector2(16.0, 0.0))


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _keeper() -> NpcKeeper:
	return NpcKeeper.of(host.session)


# The host's body of player `peer_id`.
func _body(peer_id: int) -> PlayerBody:
	return host.session.body(peer_id)


func _friend() -> PlayerBody:
	return _body(shells.peer_id(papo))


func _far() -> Vector2:
	return Vector2(NewsKeeper.EARSHOT_TILES * 2.0 * PlayerBody.TILE_SIZE, 0.0)


func test_news_over_the_head_is_told_to_everybody_who_reads_it() -> void:
	var by_him: Vector2 = _body(1).global_position
	_friend().global_position = by_him + _far()
	var read: Array[String] = []
	papo.session.call_shown.connect(func(_who: Node2D, words: String) -> void: read.append(words))
	host.session.run_record.set_flag(ACTA)
	assert_true(_keeper().news.speak_up(), "to the host, who is beside him")
	assert_true(await shells.wait(func() -> bool: return read.size() == 1, SYNC_S), "and the friend far off reads it too")
	_body(1).global_position = by_him + _far()
	_friend().global_position = by_him
	assert_false(_keeper().news.speak_up(), "so it is no news when the friend walks up")


func test_a_second_death_is_given_its_minute_too() -> void:
	var news := _keeper().news
	_friend().meters.dead = true
	# El Chino joined just now, so he looks round a little later (lo-que-acaba-de-pasar).
	news._physics_process(NewsKeeper.TALKED_S)
	assert_true(news.mourning)
	# He comes back with the next landing, and they talk again.
	_friend().meters.dead = false
	_friend().meters.came_back = true
	news.island_ready()
	assert_false(news.mourning)
	host.session.run_record.set_flag(ACTA)
	_friend().meters.dead = true
	news._physics_process(NewsKeeper.FIRST_S)
	assert_true(news.mourning, "lost again")
	assert_eq(_keeper().companions.last_call, &"", "and nobody chats over it")
	news._physics_process(NewsKeeper.MOURN_S)
	assert_eq(_keeper().companions.last_call, &"el_chino_noticias_murio", "then the word is for him")
