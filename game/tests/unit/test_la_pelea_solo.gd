extends GutTest
## la-pelea through the session, with exactly 1 player, offline, on island 3 of the reef: the host's
## swing for the lone player kills a crab with a knife, its loot lands on the ground, the fight is
## heard, and the attack button is a project action.

const T := DataEnums.Terrain

var settings_path: String = UserTmp.path("test_la_pelea_solo_settings.cfg")
var reef: FoodReef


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


func test_the_attack_button_is_a_project_action() -> void:
	assert_true(InputMap.has_action(PlayerInput.ATTACK_ACTION))
	assert_gt(InputMap.action_get_events(PlayerInput.ATTACK_ACTION).size(), 1, "a key and a pad input")


func test_one_player_kills_a_crab_and_takes_the_meat() -> void:
	await reef.land(self, settings_path)
	var body := reef.body
	var session := reef.session
	reef.stand_on(reef.built().landing_cells()[0])
	reef.in_hand(&"knife")
	var data := GameState.content.get_entry(&"creatures", &"land_crab") as CreatureData
	var crab := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(14, 0))
	crab.set_physics_process(false)
	var noises: int = session.events.noise_count
	assert_eq(session.attack_for(1), Pelea.Outcome.KILLED, "a sneak knife kills a crab")
	await wait_process_frames(2)
	assert_false(is_instance_valid(crab), "it is gone")
	assert_eq(reef.pickups(&"crab_raw").size(), 1, "its meat is on the ground")
	assert_gt(session.events.noise_count, noises, "the fight is heard")
	assert_eq(session.attack_for(1), Pelea.Outcome.REFUSED, "too soon for another swing")


func test_a_downed_player_does_not_swing() -> void:
	await reef.land(self, settings_path)
	reef.body.meters.health = 0.5
	reef.body.meters.harm(1.0, &"test")
	assert_eq(reef.session.attack_for(1), Pelea.Outcome.REFUSED)
