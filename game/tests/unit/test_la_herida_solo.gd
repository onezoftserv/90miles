extends GutTest
## la-herida through the session, with exactly 1 player, offline, on island 3 of the reef: the lone
## player's broken bottle cuts a moray that is after them, the cut drips on screen and bleeds it
## down, a second cut and the bleeding finish it, and that death drops its meat and counts as the
## run's kill like a blow's.

const BOTTLE: StringName = &"broken_bottle"

var settings_path: String = UserTmp.path("test_la_herida_solo_settings.cfg")
var reef: FoodReef
## The session's fight clock in these tests (a member: a lambda copies the locals it captures).
var now_s: float = 100.0


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	reef = FoodReef.new()


func after_each() -> void:
	WeatherManager.stop()
	NetManager.leave()
	if FileAccess.file_exists(settings_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))
	# The profile beside it carries levels and keepsakes from run to run.
	if FileAccess.file_exists(Perfil.path_beside(settings_path)):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Perfil.path_beside(settings_path)))


# `seconds` of the host's bleeding steps, as its frames would run them.
func _bleed(creature: Creature, seconds: float) -> void:
	var left: float = seconds
	while left > 0.0001 and is_instance_valid(creature) and not creature.slain:
		var step: float = minf(left, 0.1)
		creature.bleed(step)
		left -= step


func test_one_player_bleeds_a_moray_to_death_with_the_bottle() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var session := reef.session
	reef.stand_on(reef.built().landing_cells()[0])
	reef.in_hand(BOTTLE)
	var data := GameState.content.get_entry(&"creatures", &"morena") as CreatureData
	var moray := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(14, 0))
	moray.set_physics_process(false)
	# One of the island's creatures, so its death counts in the run's record.
	moray.world = (session.get_node(^"Creatures") as CreatureSpawner).world
	moray.brain.chase_target = body
	session.clock = func() -> float: return now_s
	assert_eq(session.attack_for(1), Pelea.Outcome.HIT, "the bottle lands")
	assert_almost_eq(moray.health_left, 12.0, 0.0001, "8 from the blow")
	assert_true(moray.bleeding, "and it bleeds")
	var drops := moray.get_node(NodePath(BleedDrops.NODE_NAME)) as BleedDrops
	await wait_process_frames(2)
	assert_true(drops.dripping(), "the drip shows on the lone player's screen")
	_bleed(moray, 3.0)
	assert_almost_eq(moray.health_left, 9.0, 0.01, "3 s later, 1 a second")
	now_s += 5.0
	assert_eq(session.attack_for(1), Pelea.Outcome.HIT, "a second cut")
	assert_almost_eq(moray.health_left, 1.0, 0.01)
	assert_almost_eq(moray.bleed_left_s, 10.0, 0.0001, "the new cut's 10 s")
	var kills: int = session.run_record.kill_count(&"morena")
	_bleed(moray, 2.0)
	assert_true(moray.slain, "the bleeding finished it")
	await wait_process_frames(2)
	assert_false(is_instance_valid(moray), "it is gone")
	assert_eq(reef.pickups(&"fish_raw").size(), 1, "its meat is on the ground")
	assert_eq(session.run_record.kill_count(&"morena"), kills + 1, "and it counts as a kill")
