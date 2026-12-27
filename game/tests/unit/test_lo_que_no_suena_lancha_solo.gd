extends GutTest
## lo-que-no-suena, the smugglers' go-fast boat (specs/audio "What was silent is heard"), with
## exactly 1 player, offline, through the shell: their boat is heard coming ashore by night, putting
## out at dawn, and shoving off for good once they have robbed. The check reads what AudioManager was
## asked for (sfx_placed), never an audio device; its repeat guard is forgotten before each step.

const LANCHEROS: StringName = &"lancheros"

var rig: PeopleRig
var placed: Array[StringName] = []
var _deal_chance: float = 0.5


func before_each() -> void:
	rig = PeopleRig.new(self, "test_lo_que_no_suena_lancha_solo")
	rig.before()
	_deal_chance = SmugglersData.of(LANCHEROS).deal_chance
	placed.clear()
	AudioManager.sfx_placed.connect(_on_placed)


func after_each() -> void:
	if AudioManager.sfx_placed.is_connected(_on_placed):
		AudioManager.sfx_placed.disconnect(_on_placed)
	SmugglersData.of(LANCHEROS).deal_chance = _deal_chance
	rig.after()


func _on_placed(id: StringName, _db: float, _pan: float, _pitch: float) -> void:
	if id == &"gofast_motor":
		placed.append(id)


# A solo shell on the far island where the crew stand, by night; null when no seed tried has them.
func _night_with_them() -> GameShell:
	var data := SmugglersData.of(LANCHEROS)
	var run_seed: int = 1
	for tries: int in 8:
		while not data.turns_up(run_seed, LANCHEROS):
			run_seed += 1
		var shell := rig.shell(run_seed)
		for index: int in range(3, 7):
			await rig.go_to(shell, index)
			if NpcKeeper.of(shell.session).body_of(LANCHEROS) != null:
				var clock: DayClock = WeatherManager.sky.clock
				clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
				return shell
		run_seed += 1
	return null


func _step(shell: GameShell, smugglers: SmugglersKeeper, delta: float) -> void:
	smugglers.step(delta)
	AudioManager.reset_guard()
	(shell.hud.get_node(^"WorldSounds") as WorldSounds).step()


func test_solo_their_boat_is_heard_coming_going_and_shoving_off() -> void:
	SmugglersData.of(LANCHEROS).deal_chance = 0.0
	var shell: GameShell = await _night_with_them()
	assert_not_null(shell, "they stand on a far beach on some seed")
	if shell == null:
		return
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var keeper := NpcKeeper.of(shell.session)
	var smugglers := keeper.smugglers
	smugglers.landed_for_s = 60.0
	var crew := keeper.body_of(LANCHEROS)
	var body := shell.session.body(1)
	var clock: DayClock = WeatherManager.sky.clock
	var reader := shell.hud.get_node(^"WorldSounds") as WorldSounds
	reader.set_process(false)
	body.global_position = crew.global_position + Vector2(3.0 * IslandLayout.TILE, 0.0)
	body.stealth_state = MovementStep.Stealth.HIDDEN
	# By day they are out at sea; the first look only seeds.
	clock.set_time(DayClock.MIDDAY_START_S + 10.0, clock.day)
	_step(shell, smugglers, 0.1)
	_step(shell, smugglers, 0.1)
	placed.clear()
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	_step(shell, smugglers, 0.1)
	assert_true(smugglers.is_ashore(LANCHEROS))
	assert_eq(placed.size(), 1, "their boat is heard running in")
	clock.set_time(DayClock.MIDDAY_START_S + 10.0, clock.day)
	_step(shell, smugglers, 0.1)
	assert_eq(placed.size(), 2, "and putting out by day, unseen")
	clock.set_time(DayClock.NIGHT_START_S + 10.0, clock.day)
	_step(shell, smugglers, 0.1)
	assert_eq(placed.size(), 3, "back by night")
	# Seen, they rob and shove off for good: the boat roars away.
	body.stealth_state = MovementStep.Stealth.VISIBLE
	PeopleRig.empty_hands(body)
	body.inventory.add(&"coco", 2)
	_step(shell, smugglers, 0.1)
	_step(shell, smugglers, SmugglersData.of(LANCHEROS).rob_s)
	await wait_process_frames(2)
	AudioManager.reset_guard()
	reader.step()
	assert_null(keeper.body_of(LANCHEROS), "they shove off")
	assert_eq(placed.size(), 4, "heard once as they go")
