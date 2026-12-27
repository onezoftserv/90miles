extends GutTest
## nadie-va-solo (survival-meters "Company aboard", art-pass "The castaway aboard is seen") with exactly 1 player, offline
## (no hosting, no port, no second peer), through the real shell: at night, whoever rides on the same vessel keeps the
## lone rider company as they would ashore, a companion or the man pulled out of the water, so their Ánimo does not fall
## for being alone and no word says it does; with nobody aboard it falls as ever. The castaway is seen aboard till the
## crossing ends.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const PAPO: StringName = &"papo"
const CASTAWAY: StringName = &"naufrago"
const TURTLE: StringName = &"tortuga_enredada"
const NIGHT_S: float = DayClock.NIGHT_START_S + 10.0

var settings_path: String = UserTmp.path("test_nadie_va_solo_settings.cfg")
var shell: GameShell


func before_each() -> void:
	_forget()
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(NIGHT_S)


func after_each() -> void:
	get_tree().paused = false
	WeatherManager.stop()
	NetManager.leave()
	_forget()


func _forget() -> void:
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _run() -> PlayerBody:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 0
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	shell.island.with_creatures = false
	return shell.session.body(1)


# A raft at sea with the lone rider aboard, at night, with `pieces` to come on the water.
func _at_sea(pieces: Array[StringName] = []) -> Crossing:
	var beats: Array[RefCounted] = []
	for piece: StringName in pieces:
		beats.append(CrossingBeat.create(40.0, CrossingBeat.Kind.FLOTSAM, 3, CrossingTuning.standard().flotsam_items.find(piece)))
	var crossing := CrossingRig.launch_on(shell.session, &"raft", [1] as Array[int], 100.0, 60.0, beats)
	WeatherManager.sky.start_at(NIGHT_S)
	return crossing


# Papo, travelling with the lone player and aboard with them, as the keeper has him after a launch.
func _papo_aboard() -> CompanionKeeper.Member:
	var keeper := CompanionKeeper.of(shell.session)
	var member := CompanionKeeper.Member.new()
	member.npc = GameState.content.get_entry(&"npcs", PAPO) as NpcData
	member.state = CompanionState.new()
	member.where = CompanionKeeper.Where.ABOARD
	member.riders = [1] as Array[int]
	keeper.members[PAPO] = member
	return member


func _look(crossing: Crossing) -> CrossingCompanionsLook:
	return crossing.get_node_or_null(^"Companions") as CrossingCompanionsLook


func _alone(body: PlayerBody) -> bool:
	return body.meter_context().alone_in_the_dark()


func test_nobody_aboard_is_a_lonely_night() -> void:
	var body := _run()
	_at_sea()
	assert_true(_alone(body), "a lone rider at night is alone, as ever")
	assert_eq(AnimoAuras.around(body).ids, [] as Array[StringName])


func test_a_companion_aboard_keeps_the_lone_rider_company() -> void:
	var body := _run()
	var crossing := _at_sea()
	var member := _papo_aboard()
	assert_false(_alone(body), "Papo sits two steps away")
	assert_true(AnimoAuras.around(body).has(AnimoAuraTable.standard().company_id), "with the company he is ashore")
	# On another vessel, or gone for good, he is no company here.
	member.riders = [7] as Array[int]
	assert_true(_alone(body), "somebody else's companion")
	member.riders = [1] as Array[int]
	member.fate = EndingRoleData.NpcEndState.DIED
	assert_true(_alone(body), "one the sea kept")
	member.fate = EndingRoleData.NpcEndState.ANY
	crossing.finished = true
	assert_true(_alone(body), "and not once the crossing is over")


func test_the_man_out_of_the_water_is_seen_and_keeps_company() -> void:
	var body := _run()
	var crossing := _at_sea([CASTAWAY] as Array[StringName])
	var look := _look(crossing)
	look.step()
	assert_eq(look.shown(), [] as Array[StringName], "nobody aboard before he is pulled up")
	assert_true(_alone(body))
	assert_true(crossing.take_flotsam(0, 1), "pulled aboard")
	look.step()
	assert_eq(look.shown(), [CASTAWAY] as Array[StringName], "he is seen aboard")
	assert_true(look.seated(CASTAWAY), "seated on the deck")
	assert_true(crossing.deck_rect().has_point(look.sprites[CASTAWAY].global_position))
	assert_false(_alone(body), "and the night is no longer a lonely one")
	# Beside a companion he takes the next seat.
	_papo_aboard()
	look.step()
	assert_eq(look.shown().size(), 2)
	assert_ne(look.sprites[PAPO].global_position, look.sprites[CASTAWAY].global_position, "each in their own seat")
	assert_eq(AnimoAuras.around(body).ids.count(AnimoAuraTable.standard().company_id), 1, "company counts once")
	crossing.finished = true
	look.step()
	assert_eq(look.shown(), [] as Array[StringName], "he gets off with the party")


func test_a_castaway_left_behind_and_a_turtle_ride_with_nobody() -> void:
	var body := _run()
	var crossing := _at_sea([CASTAWAY, TURTLE] as Array[StringName])
	crossing.encounter_of(CASTAWAY).read([CrossingEncounter.LOST, 41.0], crossing)
	assert_true(crossing.take_flotsam(1, 1), "the turtle is freed")
	var look := _look(crossing)
	look.step()
	assert_eq(look.shown(), [] as Array[StringName])
	assert_true(_alone(body), "she swam off")
