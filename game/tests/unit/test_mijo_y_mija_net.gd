extends GutTest
## mijo-y-mija with real shells over ENet (ShellHarness): each player is spoken of as who they are on every
## screen, and a crew that goes on with its run looks as it did, whoever comes back first. (The shells here
## share one Habla, so what each screen's own player is called is checked with 1 player.)

const SYNC_S: float = 10.0
const HER: String = "body_woman:0:hair_6"
const HIM: String = "body_man:2:hair_0"

var shells: ShellHarness
var host: GameShell


func before_each() -> void:
	RunSave.enabled = true
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Balsero", func() -> int: return 7)
	host.group_save().forget()


func after_each() -> void:
	var save := host.group_save()
	shells.teardown()
	save.forget()
	RunSave.enabled = false
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _bodies(shell: GameShell) -> Dictionary[int, PlayerBody]:
	var found: Dictionary[int, PlayerBody] = {}
	for peer: int in shell.session.peer_ids():
		found[peer] = shell.session.body(peer)
	return found


func test_everybody_reads_her_as_her_and_him_as_him() -> void:
	var friend: GameShell = await shells.join_lobby("Balsera")
	assert_eq(host.session.roster[shells.peer_id(friend)], "Balsero 2", "one name is sent, whatever it is shown as")
	assert_true(await shells.begin_run(), "in the run")
	var hers: int = shells.peer_id(friend)
	host.session.body(hers).pinta = HER
	host.session.body(1).pinta = HIM
	for shell: GameShell in [host, friend]:
		assert_true(await shells.wait(func() -> bool: return shell.session.is_woman(hers) and not shell.session.is_woman(1), SYNC_S))
		assert_eq(shell.session.player_name(hers), "Balsera 2")
		assert_eq(shell.session.player_name(1), "Balsero")
		assert_almost_eq(HablaVoice.of(shell.session.body(hers)).pitch, HablaVoice.of_player(shell.session.body(hers).look_slot, true).pitch, 0.0001)


func test_a_crew_that_goes_on_looks_as_it_did() -> void:
	var papo: GameShell = await shells.join_lobby("Papo")
	var yeny: GameShell = await shells.join_lobby("Yeny")
	assert_true(await shells.begin_run(), "in the run")
	await wait_seconds(PartySaveKeeper.COMING_MS / 1000.0 + 0.5)
	assert_eq(host.session.body(shells.peer_id(papo)).look_slot, 1)
	assert_eq(host.session.body(shells.peer_id(yeny)).look_slot, 2)
	assert_true((RunSaveKeeper.of(host.session) as PartySaveKeeper).leave())
	assert_true(await shells.wait(func() -> bool: return not host.session.waits_to_be_heard(), SYNC_S))
	shells.go_home(host)
	for friend: GameShell in [papo, yeny]:
		assert_true(await shells.wait(func() -> bool: return friend.host_lost_screen != null, SYNC_S))
		friend._leave_host_lost()
		shells.go_home(friend)
	for id: String in host.group_save().read()["arrival"]["players"]:
		assert_true(host.group_save().read()["arrival"]["players"][id].has("slot"), "each one's seat is kept")
	shells.go_on_group()
	# Yeny comes back first, and Papo's seat waits for him.
	shells.rejoin(yeny)
	assert_true(await shells.wait(func() -> bool: return yeny.flow == GameShell.Flow.LOBBY and host.session.roster.has(shells.peer_id(yeny)), SYNC_S))
	assert_eq(host.session.carried_looks.get(shells.peer_id(yeny), -1), 2, "seat 3, a man's look as before")
	assert_true(await shells.begin_run(), "in the run again")
	assert_eq(host.session.body(shells.peer_id(yeny)).look_slot, 2)
	assert_eq(host.session.body(1).look_slot, 0)
	shells.rejoin(papo)
	assert_true(await shells.wait(func() -> bool: return papo.flow == GameShell.Flow.RUN and host.session.body(shells.peer_id(papo)) != null, SYNC_S))
	assert_eq(host.session.body(shells.peer_id(papo)).look_slot, 1, "and he is who he was")
	var clothes: Dictionary[int, bool] = {}
	for body: PlayerBody in _bodies(host).values():
		clothes[body.look_slot] = true
	assert_eq(clothes.size(), 3, "no two in the same clothes")
