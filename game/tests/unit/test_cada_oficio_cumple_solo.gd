extends GutTest
## cada-oficio-cumple through the shell, offline, in a whole run: the domino lock forced by quieter hands,
## the ending that asks only for the people who came along, and the prize of a first landing, with the
## player alive (exactly 1 player) or dead before a teammate landed.

const ISLAND: int = 4
const STEP_S: float = 1.0 / 60.0

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cada_oficio_cumple_solo")
	rig.before()


func after_each() -> void:
	rig.after()


# How far, in tiles, the lock is heard while a player of `background` forces it.
func _forced_as(shell: GameShell, background: StringName) -> float:
	var locks := NpcKeeper.of(shell.session).locks
	var body := shell.session.body(1)
	body.background_id = background
	body.global_position = locks.box().global_position
	PeopleRig.hold(body, &"pliers", 1)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	var noises: int = shell.session.events.noise_count
	for i: int in 4:
		body.advance(0.25)
		locks.step(0.25)
	assert_gt(shell.session.events.noise_count, noises, "%s: it is heard" % background)
	assert_eq(shell.session.events.last_noise.source, DominoKeeper.NOISE_SOURCE)
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, false)
	body.advance(0.25)
	locks.step(5.0)
	return shell.session.events.last_noise.radius_tiles


func test_solo_the_ex_militar_forces_a_lock_with_half_the_noise() -> void:
	var shell := rig.shell()
	await rig.go_to(shell, ISLAND)
	var full: float = NpcKeeper.of(shell.session).locks.table.force_noise_tiles
	assert_eq(_forced_as(shell, &"pescador"), full)
	assert_eq(_forced_as(shell, &"ex_militar"), full * 0.5)


# The hint of "Todos" asks for the people who came along: somebody met and never asked along is no loss.
func test_solo_todos_counts_only_who_came_along() -> void:
	var shell := rig.shell()
	await wait_process_frames(2)
	var companions := NpcKeeper.of(shell.session).companions
	shell.session.run_record.set_flag(&"met_papo")
	companions._join(&"dayana", shell.session.body(1).global_position)
	companions.members[&"dayana"].where = CompanionKeeper.Where.ABOARD
	companions.members[&"dayana"].riders = [1] as Array[int]
	assert_eq(companions.fates().keys(), [&"dayana"], "Papo was met and is not in the party")
	var made := RunSummary.new()
	made.landed = true
	made.entries = [{"peer": 1, "dead": false}] as Array[Dictionary]
	made.companion_fates = companions.fates()
	made.companions_saved = 1
	EndingScene.fill(made, false, GameState.content, "es")
	assert_eq(made.ending_id, DataEnums.Ending.TODOS)
	var hint: DialogueLineData = null
	for state: DialogueStateData in (GameState.content.get_entry(&"dialogue", &"ending_todos") as DialogueData).states:
		if state.state == &"hint":
			hint = state.lines[0]
	assert_string_contains(hint.text_es, "los que se montaron contigo")
	assert_string_contains(hint.text_en, "everyone who came along with you")


# The prizes of a run that landed as `entries` say, for the player of this peer.
func _landing_prize(entries: Array[Dictionary]) -> PackedStringArray:
	var shell := rig.shell()
	await wait_process_frames(2)
	shell.travel.landed = true
	var made := RunSummary.new()
	made.entries = entries
	LibretaKeeper.of(shell.session).close_run(made)
	var titles := PackedStringArray()
	for prize: RunPrize in made.prizes:
		if prize.kind == RunPrize.Kind.LANDED_AS:
			titles.append(prize.title())
	return titles


func test_solo_the_first_landing_is_an_arrival() -> void:
	assert_eq(await _landing_prize([{"peer": 1, "dead": false}] as Array[Dictionary]), PackedStringArray(["Primera llegada de Pescador."]))


# Dead on the way, and a teammate landed: the trip counts, and it does not say they arrived.
func test_a_player_who_died_on_the_way_reads_that_the_trip_landed() -> void:
	assert_eq(await _landing_prize([{"peer": 1, "dead": true, "cause": DeathCause.THIRST, "cause_label": "sed"}, {"peer": 2, "dead": false}] as Array[Dictionary]), PackedStringArray(["Primer viaje de Pescador que llega."]))
