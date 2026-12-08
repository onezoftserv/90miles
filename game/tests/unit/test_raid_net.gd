extends GutTest
## island-threats "The raid is announced" and creatures-ai "Host-run creatures", host and one
## client: the host rolls and runs the raid; the client sees the nest, the gathered wave, the
## warning on its notice row with its cue, and the wave leaving. A solo player's own HUD reads the
## same way.

const TIMEOUT_S: float = 5.0
const COAST_CAY: IslandLayoutData = preload("res://resources/islands/coast_cay.tres")
const NOTICE_SCENE: PackedScene = preload("res://scenes/ui/hud_notice.tscn")
const STEP_S: float = 0.1


class FakeAudio:
	extends Node
	var played: Array[StringName] = []

	func play_sfx(id: StringName, _db_offset: float = 0.0) -> void:
		played.append(id)


var net: NetHarness
var tuning: ThreatTuning = load(ThreatTuning.STANDARD_PATH) as ThreatTuning
var spawner: CreatureSpawner
var raid: RaidDirector


func before_each() -> void:
	net = NetHarness.new(self)
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	net.teardown()


# The host's spawner on the coast cay as island 3 (stage 1), stepped by the test.
func _host_island(host: CoopSession) -> void:
	spawner = CreatureSpawner.new()
	spawner.stage = 1
	spawner.journey_index = 3
	host.add_child(spawner)
	spawner.setup(host, COAST_CAY)
	spawner.set_physics_process(false)
	spawner.spawn_permanent()
	raid = spawner.raid


func _warning_on(session: CoopSession) -> Array:
	var notice := NOTICE_SCENE.instantiate() as HudNotice
	add_child_autofree(notice)
	var audio := FakeAudio.new()
	add_child_autofree(audio)
	var warning := RaidWarning.new()
	warning.audio = audio
	add_child_autofree(warning)
	warning.set_process(false)
	warning.bind(session, notice)
	return [warning, notice, audio]


func _raiders_of(session: CoopSession, state: int) -> int:
	var count: int = 0
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and creature.data.id == tuning.raid_creature_id and creature.state_id == state:
			count += 1
	return count


func _nest_of(session: CoopSession) -> Creature:
	for node: Node in session.entities.get_children():
		var creature := node as Creature
		if creature != null and creature.data.id == tuning.nest_creature_id:
			return creature
	return null


func test_a_client_sees_the_nest_the_warning_and_the_crabs() -> void:
	var host := net.add_host()
	var client := await net.join()
	_host_island(host)
	var landing: Vector2 = IslandLayout.cell_center(spawner.built.solo_spawn)
	for peer: int in host.peer_ids():
		host.body(peer).player_input.enabled = false
		host.body(peer).global_position = landing
	assert_true(await wait_until(func() -> bool: return _nest_of(client) != null, TIMEOUT_S), "the nest reaches the client")
	var theirs := _nest_of(client)
	assert_eq(theirs.position, raid.nest.position)
	assert_eq(theirs.interactable.hold_time_s, 3.0)
	var parts: Array = _warning_on(client)
	var warning := parts[0] as RaidWarning
	var notice := parts[1] as HudNotice
	var audio := parts[2] as FakeAudio
	warning.step()
	assert_false(warning.is_warning())
	assert_eq(notice.shown_text(), "")

	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while raid.state == RaidDirector.Stage.WAITING:
		raid.step(STEP_S)
	assert_eq(raid.last_wave, 6, "two players together at stage 1")
	assert_true(await wait_until(func() -> bool: return _raiders_of(client, NightRaid.State.GATHER) == 6, TIMEOUT_S), "the client sees the gathered wave")
	warning.step()
	assert_true(warning.is_warning())
	assert_eq(notice.shown_text(), "¡Ahí vienen los cangrejos!")
	assert_eq(audio.played, [tuning.warning_sound_id] as Array[StringName], "one cue as the warning starts")
	assert_true(await wait_until(func() -> bool: return _nest_of(client).state_id == Nest.State.STIRRING, TIMEOUT_S))
	assert_true(await wait_until(func() -> bool: return not theirs.interactable.enabled, TIMEOUT_S), "no kick prompt on the client while it stirs")
	# A client cannot move or release the wave.
	for node: Node in client.entities.get_children():
		var creature := node as Creature
		if creature.brain is NightRaid:
			(creature.brain as NightRaid).release()
			creature.advance(5.0)
	assert_eq(_raiders_of(host, NightRaid.State.GATHER), 6)

	raid.step(tuning.warning_for(1) + STEP_S)
	assert_eq(raid.state, RaidDirector.Stage.RAID)
	assert_true(await wait_until(func() -> bool: return _raiders_of(client, NightRaid.State.GATHER) == 0, TIMEOUT_S), "the client sees the wave leave")
	notice.clear()
	warning.step()
	assert_false(warning.is_warning())
	assert_eq(notice.shown_text(), tuning.raid_line("es"))
	assert_eq(audio.played.size(), 2, "and one more cue")


func test_solo_offline_the_players_own_hud_shows_the_warning() -> void:
	var host := net.add_host()
	_host_island(host)
	host.body(1).player_input.enabled = false
	host.body(1).global_position = IslandLayout.cell_center(spawner.built.solo_spawn)
	var parts: Array = _warning_on(host)
	var warning := parts[0] as RaidWarning
	var notice := parts[1] as HudNotice
	spawner.apply_phase(DataEnums.DayPhase.NIGHT)
	while raid.state == RaidDirector.Stage.WAITING:
		raid.step(STEP_S)
	assert_eq(raid.last_wave, 4, "one player at stage 1")
	warning.step()
	assert_eq(notice.shown_text(), tuning.warning_line("es"))
	# A refusal shown over it gives the row back to the warning.
	notice.show_line("No puedes.", 0.5)
	warning.step()
	assert_eq(notice.shown_text(), "No puedes.")
	notice.clear()
	warning.step()
	assert_eq(notice.shown_text(), tuning.warning_line("es"))
	warning.screen_shown = true
	notice.clear()
	warning.step()
	assert_eq(notice.shown_text(), "", "nothing while a screen is over the run")
