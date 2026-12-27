extends GutTest
## el-que-se-va-primero with real shells over ENet (ShellHarness): a friend who leaves before the host saves
## keeps their part of the run and what they carried, whether they come back the same evening, another day,
## or on another island. Leaving is still no way out of trouble. The 1-player cases are in
## test_el_que_se_va_primero.gd.

const SYNC_S: float = 10.0

var shells: ShellHarness
var host: GameShell
var papo: GameShell


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Yuni", func() -> int: return 7)
	host.group_save().forget()
	papo = await shells.join_lobby("Papo")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	assert_true(_keeper().save())


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _keeper() -> PartySaveKeeper:
	return RunSaveKeeper.of(host.session) as PartySaveKeeper


func _his() -> PlayerBody:
	return host.session.body(shells.peer_id(papo))


# Papo closes his game, and his 90 s go by.
func _papo_goes() -> void:
	var peer: int = shells.peer_id(papo)
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S), "he drops")
	host.session._dropped[peer] = 0.01
	assert_true(await shells.wait(func() -> bool: return host.session.body(peer) == null, SYNC_S), "and is out of the run")


func _papo_comes_back() -> void:
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and _his() != null, SYNC_S), "he is back")
	await wait_seconds(0.5)


func _yuni_saves() -> void:
	assert_eq(_keeper().why_not(), "")
	assert_true(_keeper().leave())
	shells.go_home(host)


func _another_day() -> void:
	shells.go_on_group()
	assert_string_contains((host.screen as LobbyScreen).rematch_line.text, "Papo")
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(papo)), SYNC_S), "in the lobby")
	assert_true(await shells.begin_run(), "in the run again")
	assert_true(await shells.wait(func() -> bool: return _his() != null, SYNC_S))
	await wait_seconds(0.5)


func test_he_goes_first_and_she_saves_two_minutes_later() -> void:
	_his().inventory.add(&"rope", 3)
	host.travel.travel(host.travel.next_id())
	assert_true(await shells.wait(func() -> bool: return papo.travel.history.current_index() == 2, SYNC_S))
	await wait_seconds(0.5)
	var ropes: int = _his().inventory.count_id(&"rope")
	var oficio: StringName = _his().background_id
	_his().inventory.add(&"driftwood", 4)
	_his().meters.health = 52.0
	await _papo_goes()
	assert_eq(Array(host.session.removed_names()), ["Papo"], "for the rest of this evening he is out")
	_yuni_saves()
	var run: Dictionary = host.group_save().worst(host.group_save().read())
	assert_eq(run["removed"], ["Papo"], "missing by name for as long as he is away")
	assert_eq(PartySave.companions_of(run).values(), ["Papo"])
	await _another_day()
	assert_eq(host.session.removed_names().size(), 0, "and back among them")
	assert_eq(papo.session.removed_names().size(), 0)
	assert_eq(_his().inventory.count_id(&"rope"), ropes, "what he brought to the island")
	assert_eq(_his().inventory.count_id(&"driftwood"), 0, "what he found on it is found again, as hers is")
	assert_almost_eq(_his().meters.health, 52.0, 1.0)
	assert_eq(_his().background_id, oficio)


func test_the_guest_knows_whose_run_it_is() -> void:
	shells.go_home(papo)
	var kept: Dictionary = GuestBook.whose(Perfil.load_from(Perfil.path_beside(papo.settings_path)).guest_run)
	assert_eq(kept, {GuestBook.HOST: "Yuni", GuestBook.ISLAND: 1})


func test_he_comes_back_the_same_evening() -> void:
	_his().inventory.add(&"driftwood", 4)
	_his().meters.thirst = 33.0
	var oficio: StringName = _his().background_id
	await _papo_goes()
	await _papo_comes_back()
	assert_eq(_his().inventory.count_id(&"driftwood"), 4, "with what he carried")
	assert_almost_eq(_his().meters.thirst, 33.0, 2.0)
	assert_eq(_his().background_id, oficio)
	assert_eq(host.session.removed_names().size(), 0, "and is not counted out any more")
	assert_eq(papo.session.removed_names().size(), 0, "on his screen either")


func test_he_comes_back_when_the_others_are_an_island_on() -> void:
	_his().inventory.add(&"driftwood", 4)
	await _papo_goes()
	host.travel.travel(host.travel.next_id())
	await wait_seconds(0.5)
	_yuni_saves()
	await _another_day()
	assert_eq(host.travel.history.current_index(), 2)
	assert_eq(_his().inventory.count_id(&"driftwood"), 4, "it went with him")


func test_leaving_is_no_way_out_of_trouble() -> void:
	var peer: int = shells.peer_id(papo)
	shells.go_home(papo)
	assert_true(await shells.wait(func() -> bool: return host.session.is_dropped(peer), SYNC_S))
	host.session.body(peer).captive = true
	host.session._dropped[peer] = 0.01
	assert_true(await shells.wait(func() -> bool: return host.session.body(peer) == null, SYNC_S))
	assert_eq(_keeper()._away.size(), 0, "whom the guard has does not wait anywhere")
	assert_true(_keeper().save())
	assert_eq(host.group_save().read()["arrival"]["players"].size(), 1)


func test_nobody_else_takes_his_part() -> void:
	await _papo_goes()
	var id: String = papo.settings.identity.id
	var outcome := host.session._identities.claim(id, PlayerIdentity.create().proof(), 99, func(_peer: int) -> bool: return false)
	assert_eq(outcome.kind, IdentityRegistry.Claim.GUEST)


## The dead who leave are kept dead, and their name is as much theirs as anybody's (la-firma).
func test_nobody_else_takes_the_part_of_the_dead() -> void:
	var id: String = papo.settings.identity.id
	_his().meters.dead = true
	await _papo_goes()
	var nobody := func(_peer: int) -> bool: return false
	assert_eq(host.session._identities.claim(id, PlayerIdentity.create().proof(), 99, nobody).kind, IdentityRegistry.Claim.GUEST)
	assert_eq(_keeper()._arrival["players"][id]["proof"], papo.settings.identity.proof())
	assert_ne(host.session._identities.claim(id, papo.settings.identity.proof(), 100, nobody).kind, IdentityRegistry.Claim.GUEST)
