extends GutTest
## te-sacude (survival-meters "A companion in trouble wakes the sleepers") with exactly 1 player, offline (no
## hosting, no port, no second peer), through the real shell on the real coast cay: El Chino walks along with an
## empty flask and nobody notices, because the lone player is asleep and the night takes seconds. The moment he
## runs dry he shakes the player awake, once; the player who lies down again sleeps on, until he is close to
## dying; and if he dies all the same nobody finds out in the morning. Given water, the count starts again.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const CHINO: StringName = &"el_chino"
const COAST: StringName = &"coast_cay"
const ARRIVAL: Dictionary = {"health": 100.0, "energy": 100.0}
const N := RestKeeper.Note
const S := RestKeeper.State
const STEP_S: float = 0.1
## Longer than a line takes to be shown twice, shorter than anybody needs to die.
const A_WHILE_S: float = 20.0

var settings_path: String = UserTmp.path("test_te_sacude_solo_settings.cfg")
var shell: GameShell
var rest: RestKeeper
var mates: CompanionKeeper
var player: PlayerBody
var chino: CompanionBody
var state: CompanionState


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()


func after_each() -> void:
	Engine.time_scale = 1.0
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# The first run seed whose lot stands El Chino on the coast cay.
func _seed() -> int:
	for run_seed: int in range(1, 200):
		if CompanionLot.plan_for(run_seed, GameState.content).has(CHINO):
			return run_seed
	return 0


# Island 2 at night, El Chino in the party with a dry flask, a fire beside the lone player, and both keepers
# stepped by hand.
func _night_with_him(locale: String = "es") -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	player = shell.session.body(1)
	player.player_input.enabled = false
	shell.session.locale = locale
	shell.island.with_creatures = false
	shell.session.world_state["run_seed"] = _seed()
	shell.session.travel_to(String(COAST), 2, "", {1: ARRIVAL}, 0.0)
	await wait_process_frames(2)
	WeatherManager.sky.start_at(DayClock.NIGHT_START_S + 10.0)
	var standing := NpcKeeper.of(shell.session).body_of(CHINO)
	player.global_position = standing.global_position + Vector2(8.0, 0.0)
	standing.interactable.use(player)
	assert_true(PeopleRig.say_yes(player, standing), "he asks, and the lone player says yes")
	await wait_process_frames(2)
	mates = CompanionKeeper.of(shell.session)
	chino = mates.body_of(CHINO)
	state = mates.members[CHINO].state
	mates.members[CHINO].flask = 0.0
	mates.set_physics_process(false)
	rest = shell.session.get_node(NodePath(RestKeeper.NODE_NAME)) as RestKeeper
	rest.set_physics_process(false)
	rest.rate_sink = func(_rate: float) -> void: pass
	rest.threat_source = func() -> bool: return false
	var fire := Node2D.new()
	shell.session.add_child(fire)
	fire.global_position = player.global_position + Vector2(PlayerBody.TILE_SIZE, 0.0)
	fire.add_to_group(PlayerBody.FIRE_GROUP)


# Both keepers for `seconds`, or until the player gets up; returns the seconds that went by.
func _sleep(seconds: float) -> float:
	var past_s: float = 0.0
	while past_s < seconds:
		mates._physics_process(STEP_S)
		rest.step(STEP_S)
		past_s += STEP_S
		if rest.state_of(1) == S.AWAKE:
			break
	return past_s


func test_solo_is_shaken_awake_once_when_he_runs_dry_and_again_when_he_is_close_to_dying() -> void:
	await _night_with_him()
	state.thirst = 1.0
	assert_eq(rest.rest_for(1), N.NONE)
	var dry_after_s: float = _sleep(60.0)
	assert_eq(rest.state_of(1), S.AWAKE, "nobody sleeps through it")
	assert_almost_eq(dry_after_s, 1.0 / CompanionVitals.SURVIVAL.thirst_per_s, 1.0, "the moment nothing is left to drink")
	assert_gt(state.health_share(), 0.99, "with all the time in the world to find him water")
	assert_eq(rest.last_note, N.MATE_DRY)
	assert_eq(rest.note_text(N.MATE_DRY), "El Chino te sacude: ni una gota en el pomo. Sin agua no llega a mañana.")
	# Whoever knows and lies down again sleeps on.
	assert_eq(rest.rest_for(1), N.NONE)
	assert_almost_eq(_sleep(A_WHILE_S), A_WHILE_S, 0.2)
	assert_eq(rest.state_of(1), S.SLEEP, "told once")
	# Until he is close to dying.
	_sleep(200.0)
	assert_eq(rest.last_note, N.MATE_FADING)
	assert_eq(rest.state_of(1), S.AWAKE)
	assert_true(state.alive)
	assert_almost_eq(state.health_share() * 100.0, (load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning).health_need_at, 1.0, "when his badge says he is in a bad way")
	# And nobody finds out in the morning.
	assert_eq(rest.rest_for(1), N.NONE)
	_sleep(200.0)
	assert_false(state.alive)
	assert_eq(rest.last_note, N.MATE_GONE)
	assert_eq(rest.state_of(1), S.AWAKE)
	assert_eq(rest.rest_for(1), N.NONE)
	_sleep(A_WHILE_S)
	assert_eq(rest.state_of(1), S.SLEEP, "and that is told once too")


func test_solo_who_gave_him_water_is_told_again_the_next_time() -> void:
	await _night_with_him("en")
	state.thirst = 0.0
	assert_eq(rest.rest_for(1), N.NONE, "nothing refuses the bed")
	_sleep(1.0)
	assert_eq(rest.last_note, N.MATE_DRY)
	assert_eq(rest.note_text(N.MATE_DRY), "El Chino shakes you awake: not a drop in the flask. No water, no morning.")
	state.thirst = 5.0
	rest.rest_for(1)
	rest.last_note = N.NONE
	_sleep(A_WHILE_S)
	assert_eq(rest.state_of(1), S.SLEEP, "he drank")
	_sleep(60.0)
	assert_eq(rest.last_note, N.MATE_DRY, "and ran dry again")


func test_solo_awake_reads_the_badge_and_no_line() -> void:
	await _night_with_him()
	state.thirst = 0.0
	_sleep_awake(5.0)
	assert_eq(rest.last_note, N.NONE)
	state.health = 0.1
	_sleep_awake(5.0)
	assert_false(state.alive, "he died before their eyes")
	assert_eq(rest.rest_for(1), N.NONE)
	_sleep(A_WHILE_S)
	assert_eq(rest.last_note, N.NONE, "and nobody is woken with old news")
	assert_eq(rest.state_of(1), S.SLEEP)


func test_solo_hunger_alone_wakes_nobody_until_it_matters() -> void:
	await _night_with_him()
	state.hunger = 0.0
	assert_eq(rest.rest_for(1), N.NONE)
	_sleep(A_WHILE_S)
	assert_eq(rest.state_of(1), S.SLEEP, "an empty belly waits for breakfast")
	state.health = state.max_health * 0.4
	_sleep(1.0)
	assert_eq(rest.last_note, N.MATE_FADING)


# The same steps with the player on their feet.
func _sleep_awake(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		mates._physics_process(STEP_S)
		rest.step(STEP_S)


# mientras-duerme: what he lacked while they were up was on his badge, not told: whoever lies down on it is shaken once.
func test_solo_who_lies_down_on_a_dry_flask_is_told_all_the_same() -> void:
	await _night_with_him()
	state.thirst = 0.0
	for i: int in 5:
		mates._physics_process(STEP_S)
		rest.step(STEP_S)
	assert_eq(rest.last_note, N.NONE, "up, nobody shakes them")
	assert_eq(rest.rest_for(1), N.NONE)
	_sleep(1.0)
	assert_eq(rest.state_of(1), S.AWAKE)
	assert_eq(rest.last_note, N.MATE_DRY)


# mientras-duerme: with a friend up to see it (moved by hand, no second peer), his death gets nobody out of their sleep.
func test_a_death_that_a_friend_was_up_to_see_wakes_nobody() -> void:
	await _night_with_him()
	shell.session._add_player(2)
	var friend := shell.session.body(2)
	friend.player_input.enabled = false
	friend.set_physics_process(false)
	friend.global_position = player.global_position
	assert_eq(rest.rest_for(1), N.NONE)
	rest.step(STEP_S)
	assert_false(rest.all_asleep(), "the friend is up")
	state.alive = false
	rest.step(STEP_S)
	assert_eq(rest.state_of(1), S.SLEEP)
	assert_eq(rest.last_note, N.NONE)
