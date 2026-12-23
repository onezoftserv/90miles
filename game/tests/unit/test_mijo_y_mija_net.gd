extends GutTest
## mijo-y-mija with real shells over ENet (ShellHarness): each player is spoken of as who they are on every
## screen. (The shells here share one Habla, so what each screen's own player is called is checked with 1 player.)

const SYNC_S: float = 10.0
const HER: String = "body_woman:0:hair_6"
const HIM: String = "body_man:2:hair_0"

var shells: ShellHarness
var host: GameShell


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.sky.start_at(DayClock.DAY_START_S)
	shells = ShellHarness.new(self)
	host = shells.add_host("Balsero", func() -> int: return 7)


func after_each() -> void:
	shells.teardown()
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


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
