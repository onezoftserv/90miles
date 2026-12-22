extends GutTest
## los-recuerdos-que-faltan with a host and a client over ENet on localhost (ShellHarness): a client
## who is no Músico plays the casete; the host runs the song, both hear it and both gain its Ánimo.
## The 1-player cases are in test_los_recuerdos_que_faltan.gd.

const TAPE: StringName = &"casete_son"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func test_a_clients_casete_plays_for_the_party_on_every_peer() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	papo_on_host.global_position = yuni.global_position + Vector2(32.0, 0.0)
	papo_on_host.inventory.add(TAPE, 1)
	var sabor: Sabor = Sabor.of(papo_on_host)
	sabor.auto = false
	sabor.step(0.1)
	yuni.meters.morale = 40.0
	papo_on_host.meters.morale = 40.0
	var slot: int = -1
	for i: int in papo_on_host.inventory.slots.size():
		if papo_on_host.inventory.slots[i].item_id == TAPE:
			slot = i
	assert_true(host.session.use_for(papo_id, slot, 0, 0))
	assert_eq(sabor.song_id, &"son")
	var own: Sabor = Sabor.of(papo.session.body(papo_id))
	assert_true(await shells.wait(func() -> bool: return own.song_id == &"son"), "the client hears the song they put on")
	assert_false(own.play_tape(TAPE), "a client's copy starts nothing")
	sabor.step(5.0)
	assert_almost_eq(yuni.meters.morale, 41.0, 0.3, "the host beside them gains")
	assert_almost_eq(papo_on_host.meters.morale, 41.0, 0.3)
