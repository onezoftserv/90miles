extends GutTest
## con-el-oido-puesto (audio "A call waits for the picture", "A boss comes in once", "A weapon breaks on what it
## struck", "An animal studied, fed and asleep is heard", "The album waits for the remark") with exactly 1 player,
## offline, in a run started from the shell; and "A friend who swims is heard", in one session with others and no
## network. Each thing once, nothing for what was so already, and nothing changed by listening. The sea is in
## test_con_el_oido_puesto_mar_solo.gd. Sound only.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const BEASTS: CreatureSoundTuning = preload("res://resources/creature_sounds.tres")
const HANDS: HandSoundTuning = preload("res://resources/hand_sounds.tres")
const ALARMS: AlarmSoundTuning = preload("res://resources/alarm_sounds.tres")
const COMPANY: CompanySoundTuning = preload("res://resources/company_sounds.tres")
const HOST: int = CoopSession.HOST_ID
const TITA: int = 9
const TILE: float = 16.0
const STEP_S: float = 0.02
const NONE: Array[StringName] = []
const CRAB: StringName = &"crab_cooked"
const BLADE: StringName = &"machete"


## Stands in for the AudioManager: what was asked for.
class Ear extends Node:
	## Each one-shot: [id, db, pan, pitch].
	var shots: Array[Array] = []

	func play_sfx(id: StringName, db: float = 0.0) -> void:
		shots.append([id, db, 0.0, 1.0])

	func play_sfx_at(id: StringName, db: float = 0.0, pan: float = 0.0, pitch: float = 1.0, _take: int = -1, _guard: StringName = &"") -> void:
		shots.append([id, db, pan, pitch])

	func set_loop_level(_id: StringName, _level: float) -> void:
		pass

	func set_loop_pan(_id: StringName, _pan: float) -> void:
		pass

	func count(id: StringName) -> int:
		return shots.filter(func(shot: Array) -> bool: return shot[0] == id).size()

	func last(id: StringName) -> Array:
		var found: Array[Array] = shots.filter(func(shot: Array) -> bool: return shot[0] == id)
		return found.back() if not found.is_empty() else []


var settings_path: String = UserTmp.path("test_con_el_oido_puesto_solo.cfg")
var shell: GameShell
var session: CoopSession
var body: PlayerBody
var ear: Ear
var hands: HandSounds
var beasts: CreatureSounds
var world: WorldSounds
var alarms: AlarmSounds


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	ear = Ear.new()
	add_child_autofree(ear)
	shell = null


func after_each() -> void:
	AudioManager.stop_loops()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A run alone, its listeners read by hand and its animals gone.
func _start() -> void:
	shell = SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return 7
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	WeatherManager.stop()
	session = shell.session
	body = session.body(HOST)
	body.player_input.enabled = false
	body.auto_advance = false
	shell.island.with_creatures = false
	await wait_physics_frames(2)
	body.set_physics_process(false)
	for node: Node in session.entities.get_children():
		if node is Creature:
			node.free()
	var fade := ScreenFade.over(shell.hud)
	fade.set_process(false)
	fade.advance(fade.tuning.safety_s)
	hands = shell.hud.get_node("HandSounds") as HandSounds
	beasts = shell.hud.get_node("CreatureSounds") as CreatureSounds
	world = shell.hud.get_node("WorldSounds") as WorldSounds
	alarms = shell.hud.get_node("AlarmSounds") as AlarmSounds
	for listener: Node in [hands, beasts, world, alarms, AlbumKeeper.of(session), ApuntesKeeper.of(session)]:
		listener.set_process(false)
	hands.out.audio = ear
	alarms.out.audio = ear
	beasts.audio = ear
	world.audio = ear
	_run(3.0)
	_heard()


func _run(seconds: float) -> void:
	for i: int in roundi(seconds / STEP_S):
		hands.step(STEP_S)
		beasts.step(STEP_S)
		world.step(STEP_S)
		alarms.step(STEP_S)


# What was heard since the last look.
func _heard() -> Array[StringName]:
	var list: Array[StringName] = []
	for shot: Array in ear.shots:
		list.append(shot[0])
	ear.shots.clear()
	return list


# A creature of kind `id`, `tiles` east of the player, held still.
func _creature(id: StringName, tiles: float = 1.5) -> Creature:
	var data := GameState.content.get_entry(&"creatures", id) as CreatureData
	var creature := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(tiles * TILE, 0.0))
	creature.set_physics_process(false)
	_run(STEP_S * 2.0)
	_heard()
	return creature


# `count` of `id` in this player's hand, on `uses` left.
func _hold(id: StringName, count: int = 1, uses: int = -1) -> void:
	body.inventory.add(id, count, uses)
	_select(id)
	hands.step(STEP_S)
	_heard()


func _select(id: StringName) -> void:
	for i: int in body.inventory.slots.size():
		if body.inventory.slots[i].item_id == id:
			body.held_slot = i


# --- the data -------------------------------------------------------------------------------------

func test_every_sound_and_number_they_name_holds() -> void:
	for tuning: Resource in [BEASTS, HANDS, ALARMS, COMPANY, SeaSoundTuning.standard()]:
		assert_eq(tuning.call(&"problems"), PackedStringArray(), tuning.resource_path)
	assert_eq(BEASTS.call_cover_wait_s, CallWindows.COVER_WAIT_S, "the voice waits as long as its window")
	assert_eq(HANDS.fed_prompts, [Feeding.PROMPT_SLEEP, Feeding.PROMPT_FEED] as Array[StringName])
	assert_eq(COMPANY.swim_stride_tiles, (load(PatrolCueTuning.STANDARD_PATH) as PatrolCueTuning).stroke_tiles, "a friend's stroke is as long as one's own")
	var bank := load(SoundBank.STANDARD_PATH) as SoundBank
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		for sound: StringName in [data.fed_sound_id, data.asleep_sound_id]:
			assert_true(sound.is_empty() or bank.entry(sound) != null, "%s: %s is in the bank" % [id, sound])
		if not data.fed_sound_id.is_empty():
			assert_true(Feeding.is_fed(data), "%s takes what it is heard to eat" % id)


# Whether a bite puts `data`'s kind to sleep: its own counter says so, or its brain does after enough of them (El Viejo).
func _sleeps_on_a_bite(data: CreatureData) -> bool:
	var fed_to_sleep := func(counter: CreatureCounterData) -> bool: return counter.trigger == CreatureCounterData.Trigger.ITEM_FED and counter.response == CreatureCounterData.Response.SLEEP
	return data.id == &"el_viejo" or data.counters.any(fed_to_sleep)


func test_whoever_can_be_put_to_sleep_with_a_bite_snores_but_for_the_fish_and_the_nest() -> void:
	var quiet: Array[StringName] = [&"crab_nest", &"reef_shark", &"tiburon_toro"]
	var snorers: Array[StringName] = []
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if not _sleeps_on_a_bite(data) or quiet.has(id):
			assert_eq(data.asleep_sound_id, &"", "%s does not" % id)
			continue
		assert_eq(data.asleep_sound_id, &"snore", String(id))
		snorers.append(id)
	assert_eq_deep(snorers, [&"el_viejo", &"fisherman_dog"] as Array[StringName])


func test_whatever_eats_out_of_a_hand_is_heard_to_but_for_the_shark_and_the_dog_that_wags() -> void:
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		if Feeding.is_fed(data):
			assert_eq(data.fed_sound_id.is_empty(), id in [&"reef_shark", &"tiburon_toro", &"stray_dog"], String(id))


# --- a call and the picture -----------------------------------------------------------------------

func _neighbour() -> NpcBody:
	var npc := NPC_SCENE.instantiate() as NpcBody
	npc.data = GameState.content.get_entry(&"npcs", &"eusebio") as NpcData
	npc.name = "TestNpc_eusebio"
	session.add_child(npc)
	npc.global_position = body.global_position + Vector2(3.0 * TILE, 0.0)
	return npc


# Seconds until the first note of whoever talks, or INF with none in `within_s`.
func _until_talk(within_s: float) -> float:
	for i: int in roundi(within_s / STEP_S):
		_run(STEP_S)
		if _heard().any(func(id: StringName) -> bool: return String(id).begins_with("habla_")):
			return (i + 1) * STEP_S
	return INF


func test_solo_a_call_said_under_the_fade_is_heard_as_the_picture_comes() -> void:
	await _start()
	var npc := _neighbour()
	var fade := ScreenFade.over(shell.hud)
	fade.fade_out(Color.BLACK, 0.0)
	assert_true(fade.is_busy())
	session.call_shown.emit(npc, "¡Oye, compadre, ven acá!")
	assert_eq(_until_talk(1.0), INF, "nobody talks in the dark")
	assert_eq(shell.hud.call_windows.count(), 1, "and their window is not used up")
	fade.advance(fade.tuning.safety_s)
	assert_false(fade.is_busy())
	assert_lte(_until_talk(1.0), STEP_S * 2.0, "at once, with the words")
	_run(4.0)
	_heard()
	session.call_shown.emit(npc, "¡Oye, compadre, ven acá!")
	assert_lte(_until_talk(1.0), STEP_S * 2.0, "with a clear picture it never waits")


func test_solo_a_fade_that_stays_holds_a_call_no_longer_than_its_window() -> void:
	await _start()
	var npc := _neighbour()
	ScreenFade.over(shell.hud).cover(Color.BLACK)
	session.call_shown.emit(npc, "¡Oye, compadre, ven acá!")
	assert_almost_eq(_until_talk(5.0), CallWindows.COVER_WAIT_S, 0.1)
	_run(4.0)
	_heard()
	session.show_bubble(body, "Tengo un hambre que me como el remo.")
	assert_lte(_until_talk(1.0), STEP_S * 2.0, "a line over one's own head is not a call")


# --- a boss ---------------------------------------------------------------------------------------

func _bar(boss: Creature) -> BossBar:
	var bar := boss.get_node(NodePath(String(BossBar.NODE_NAME))) as BossBar
	bar.set_process(false)
	return bar


# `boss` stands `tiles` from the player for `seconds`.
func _stand(boss: Creature, tiles: float, seconds: float) -> void:
	# A bar shows for the player whose keys these are.
	body.player_input.enabled = true
	boss.global_position = body.global_position + Vector2(tiles * TILE, 0.0)
	_bar(boss).step()
	body.player_input.enabled = false
	_run(seconds)


func test_solo_a_boss_comes_in_once_and_again_after_a_good_while() -> void:
	await _start()
	var tiger := _creature(&"el_tigre", 40.0)
	_stand(tiger, 40.0, 0.2)
	assert_eq(_heard(), NONE)
	for i: int in 4:
		_stand(tiger, 17.0, 2.0)
		_stand(tiger, 19.0, 5.0)
	assert_eq(ear.count(&"boss_sting"), 1, "whoever walks the edge has met it")
	_stand(tiger, 17.0, BEASTS.boss_again_s + 5.0)
	assert_eq(ear.count(&"boss_sting"), 1, "however long it stays")
	_stand(tiger, 40.0, BEASTS.boss_again_s - 1.0)
	_stand(tiger, 17.0, 0.2)
	assert_eq(ear.count(&"boss_sting"), 1)
	_stand(tiger, 40.0, BEASTS.boss_again_s + 1.0)
	_stand(tiger, 17.0, 0.2)
	assert_eq(ear.count(&"boss_sting"), 2, "a minute away and it comes in again")


func test_solo_only_the_furious_one_roars_and_only_once() -> void:
	await _start()
	for id: StringName in [&"el_viejo", &"el_tigre"]:
		var boss := _creature(id, 8.0)
		_stand(boss, 8.0, 0.2)
		_heard()
		boss.health_left = boss.data.health * 0.4
		_stand(boss, 8.0, 0.2)
		var roars: int = 1 if id == &"el_tigre" else 0
		assert_eq(ear.count(&"boss_rage"), roars, "%s, under half its health" % id)
		for i: int in 3:
			_stand(boss, 40.0, 1.0)
			_stand(boss, 8.0, 1.0)
		assert_eq(ear.count(&"boss_rage"), roars, "%s, met again" % id)
		boss.free()
		_run(0.1)
		_heard()


func test_solo_one_that_turned_furious_out_of_sight_does_not_roar_at_its_return() -> void:
	await _start()
	var tiger := _creature(&"el_tigre", 40.0)
	_stand(tiger, 40.0, 0.2)
	tiger.health_left = tiger.data.health * 0.4
	_run(0.2)
	_stand(tiger, 8.0, 1.0)
	assert_eq(_heard(), [&"boss_sting"] as Array[StringName])


# This player's swing at `target`, stopped at its start.
func _swing_at(target: Creature, weapon: StringName) -> SwingArc:
	session.show_swing(HOST, target.global_position - body.global_position, true, String(weapon))
	var arc := body.get_child(body.get_child_count() - 1) as SwingArc
	arc.set_process(false)
	return arc


func test_solo_the_roar_comes_with_the_blow_that_did_it() -> void:
	await _start()
	var tiger := _creature(&"el_tigre", 2.0)
	_stand(tiger, 2.0, 0.2)
	_heard()
	var arc := _swing_at(tiger, BLADE)
	tiger.health_left = tiger.data.health * 0.4
	tiger.hit_serial += 1
	_run(arc.blow_in_s() - 2.0 * STEP_S)
	assert_eq(ear.count(&"boss_rage"), 0, "the machete is still in the air")
	_run(4.0 * STEP_S)
	assert_eq(ear.count(&"boss_rage"), 1)


# --- a weapon that breaks -------------------------------------------------------------------------

func test_solo_a_weapon_breaks_as_its_blow_lands() -> void:
	await _start()
	var croc := _creature(&"el_viejo", 1.2)
	_hold(BLADE, 1, 1)
	assert_eq(session.attack_for(HOST), Pelea.Outcome.HIT)
	assert_eq(body.inventory.count_id(BLADE), 0, "its last use")
	var arc := body.get_child(body.get_child_count() - 1) as SwingArc
	arc.set_process(false)
	var blow_s: float = arc.blow_in_s()
	assert_gt(blow_s, STEP_S * 3.0)
	_run(blow_s - 2.0 * STEP_S)
	assert_eq(ear.count(&"tool_break"), 0, "not while the arm is on its way")
	assert_eq(ear.count(croc.data.hurt_sound_id), 0)
	_run(4.0 * STEP_S)
	assert_eq(ear.count(&"tool_break"), 1, "on what it struck")
	assert_eq(ear.count(croc.data.hurt_sound_id), 1)
	_run(1.0)
	assert_eq(ear.count(&"tool_break"), 1, "once")


func test_solo_a_miss_breaks_nothing_and_a_tool_worn_out_at_work_breaks_at_once() -> void:
	await _start()
	_hold(BLADE, 1, 1)
	assert_eq(session.attack_for(HOST), Pelea.Outcome.MISSED)
	_run(1.0)
	assert_eq(ear.count(&"tool_break"), 0)
	assert_eq(body.inventory.count_id(BLADE), 1, "the air wears nothing")
	for child: Node in body.get_children():
		if child is SwingArc:
			child.free()
	_heard()
	body.inventory.spend_use(body.held_slot)
	_run(STEP_S)
	assert_eq(_heard(), [&"tool_break"] as Array[StringName])


# --- an animal studied ----------------------------------------------------------------------------

# `seconds` of looking, as the notes and the listener share them; the moments the pencil was heard, in seconds.
func _look(seconds: float) -> Array[float]:
	var notes := ApuntesKeeper.of(session)
	var strokes: Array[float] = []
	var before: int = ear.count(&"pencil_line")
	for i: int in roundi(seconds / STEP_S):
		notes.step(STEP_S)
		alarms.step(STEP_S)
		if ear.count(&"pencil_line") > before + strokes.size():
			strokes.append((i + 1) * STEP_S)
	return strokes


func test_solo_a_pencil_is_heard_while_an_animal_is_watched_and_its_page_at_the_end() -> void:
	await _start()
	var notes := ApuntesKeeper.of(session)
	var crab := _creature(&"land_crab", 3.0)
	# The pages of the landing are read: the next one shows at once.
	var card: LibretaCard = LibretaKeeper.of(session).card
	card.set_process(false)
	card.clear()
	_heard()
	_look(0.1)
	assert_eq(notes.watching, [crab] as Array[Creature])
	var strokes := _look(notes.apuntes.watch_s_for(&"land_crab") - 0.2)
	assert_eq(strokes.size(), 3, "now and then: %s" % [strokes])
	if strokes.size() == 3:
		assert_almost_eq(strokes[0], ALARMS.note_after_s, 0.2)
		assert_almost_eq(strokes[1] - strokes[0], ALARMS.note_every_s, 0.05)
	assert_eq(float(ear.last(&"pencil_line")[1]), ALARMS.note_db, "softly")
	assert_eq(ear.count(&"fresh_page"), 0)
	ear.shots.clear()
	_look(0.4)
	assert_true(notes.apuntes.has(&"land_crab"))
	_look(5.0)
	assert_eq(_heard(), [&"fresh_page"] as Array[StringName], "the page, and no pencil after it")


func test_solo_the_pencil_stops_with_the_watching_and_waits_for_the_hands() -> void:
	await _start()
	var crab := _creature(&"land_crab", 3.0)
	assert_eq(_look(2.0).size(), 1)
	crab.global_position += Vector2(60.0 * TILE, 0.0)
	ear.shots.clear()
	assert_eq(_look(6.0).size(), 0, "it went away")
	crab.global_position = body.global_position + Vector2(3.0 * TILE, 0.0)
	assert_eq(_look(1.2).size(), 0, "from the start again")
	body.intent = MoveIntent.create(Vector2.ZERO, false, false, true)
	assert_eq(_look(2.0).size(), 0, "hands that work write nothing")
	body.intent = MoveIntent.new()
	assert_eq(_look(2.0).size(), 1, "and it goes on")


func test_solo_the_pencil_waits_for_the_work_of_a_bench_too() -> void:
	await _start()
	_creature(&"land_crab", 3.0)
	var bench := Workbench.new()
	session.add_child(bench)
	bench.global_position = body.global_position + Vector2(8.0, 0.0)
	body.inventory.add(&"dry_grass", 2)
	assert_true(body.crafter.start(GameState.content.get_entry(&"recipes", &"rope_twist") as RecipeData, bench))
	assert_false(body.intent != null and body.intent.interact_held, "a bench's work runs by itself")
	assert_eq(_look(3.0).size(), 0, "they twist a rope")
	assert_gt(ApuntesKeeper.of(session).apuntes.progress(&"land_crab"), 0.0, "and see the crab all the same")
	body.crafter.cancel()
	assert_eq(_look(2.0).size(), 1, "the rope is put away")
	# A guest knows of its own craft by the host's row.
	body.work_shown.take([BodyTask.BENCH, bench.global_position, 0.0, 20.0, "rope_twist"])
	assert_eq(_look(3.0).size(), 0)


func test_the_pencil_is_not_heard_from_whoever_sleeps() -> void:
	await _start()
	_creature(&"land_crab", 3.0)
	for rest: int in [PlayerBody.REST_SLEEP, PlayerBody.REST_TABLE]:
		body.rest_state = rest
		assert_eq(_look(3.5).size(), 0, "resting: %d" % rest)
	assert_gt(ApuntesKeeper.of(session).apuntes.progress(&"land_crab"), 0.0, "though the note goes on")
	body.rest_state = 0
	assert_eq(_look(ALARMS.note_after_s - 0.2).size(), 0, "they rub their eyes")
	assert_eq(_look(0.4).size(), 1, "and write")


func test_solo_a_kind_known_from_another_run_has_no_stroke_under_its_page() -> void:
	await _start()
	var notes := ApuntesKeeper.of(session)
	notes.apuntes.known = PackedStringArray(["land_crab"])
	var card: LibretaCard = LibretaKeeper.of(session).card
	card.set_process(false)
	card.clear()
	_creature(&"land_crab", 3.0)
	var takes_s: float = notes.apuntes.watch_s_for(&"land_crab")
	var second_s: float = ALARMS.note_after_s + ALARMS.note_every_s
	assert_between(takes_s - second_s, 0.0, ALARMS.note_end_s, "the second stroke would fall just before the page")
	assert_eq(_look(takes_s - 0.1).size(), 1, "so there is only the first")
	ear.shots.clear()
	_look(3.0)
	assert_true(notes.apuntes.has(&"land_crab"))
	assert_eq(_heard(), [&"fresh_page"] as Array[StringName])


func test_solo_the_hurricane_studied_from_shelter_is_heard_with_nothing_to_see() -> void:
	await _start()
	var storm := HurricaneKeeper.furnish(session, GameState.content.get_entry(&"chains", &"storm_family") as ChainData)
	WeatherManager.sky.weather.start_weather(storm.weather.id)
	assert_true(storm.is_blowing())
	assert_eq(_look(3.0).size(), 0, "out in it nobody writes")
	(session.terrain as GridTerrain).set_shaded(Rect2i(body.cell(), Vector2i.ONE))
	assert_eq(_look(5.0).size(), 2, "under a roof they do")
	assert_eq(ApuntesKeeper.of(session).watching.size(), 0, "with no body to draw the note over")


func test_solo_with_nothing_to_study_there_is_no_pencil() -> void:
	await _start()
	assert_eq(_look(8.0).size(), 0)
	assert_eq(_heard(), NONE)


# --- an animal fed --------------------------------------------------------------------------------

# This player presses the button beside `creature`, with `food` in hand, as the game's own frame runs it.
func _tap(creature: Creature, food: StringName = CRAB) -> void:
	_select(food)
	var at: Vector2 = creature.global_position - Vector2(TILE, 0.0)
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		(node as Interactable).enabled = node.get_parent() == creature and not creature.asleep
	for down: bool in [false, true, false]:
		body.intent = MoveIntent.create(Vector2.ZERO, false, false, down)
		body.advance(STEP_S)
		body.global_position = at
		shell.hud.prompt._physics_process(STEP_S)
		_run(STEP_S)


func test_solo_el_viejo_eats_his_crabs_and_snores_them_off() -> void:
	await _start()
	var croc := _creature(&"el_viejo", 1.0)
	_stand(croc, 1.0, 0.2)
	_hold(CRAB, 5)
	for i: int in 4:
		_tap(croc)
	assert_eq(body.inventory.count_id(CRAB), 1)
	assert_eq(ear.count(&"munch"), 4, "a bite for each")
	assert_almost_eq(float(ear.last(&"munch")[3]), croc.data.fed_pitch, 0.001, "and a big mouth")
	assert_gt(float(ear.last(&"munch")[2]), 0.0, "from where he lies")
	_run(12.0)
	assert_eq(ear.count(&"snore"), 0, "he is awake yet")
	_tap(croc)
	assert_true(croc.asleep)
	assert_eq(ear.count(&"munch"), 5)
	_run(BEASTS.asleep_after_s + 0.1)
	assert_eq(ear.count(&"snore"), 1)
	assert_almost_eq(float(ear.last(&"snore")[3]), croc.data.asleep_pitch, 0.001)
	_run(BEASTS.asleep_every_s * 2.0)
	assert_eq(ear.count(&"snore"), 3, "steadily")
	croc.wake()
	_run(BEASTS.asleep_every_s * 2.0)
	assert_eq(ear.count(&"snore"), 3, "and no more once he wakes")


func test_solo_what_an_animal_will_not_have_is_not_heard_eaten() -> void:
	await _start()
	var croc := _creature(&"el_viejo", 1.0)
	_hold(CRAB, 2)
	(croc.brain as NestGuard).drive_off(croc, body.global_position)
	croc.state_id = croc.brain.state
	_run(1.0)
	_heard()
	_tap(croc)
	_run(HANDS.fed_within_s + 0.2)
	assert_eq(body.inventory.count_id(CRAB), 2, "he wants none")
	assert_eq(_heard(), NONE)
	_tap(croc)
	body.inventory.remove_id(CRAB, 1)
	_run(HANDS.fed_within_s + 0.2)
	assert_eq(_heard(), NONE, "a crab set down at once is not in his belly")


func test_solo_a_crab_nest_is_heard_to_take_its_bait() -> void:
	await _start()
	var nest := _creature(&"crab_nest", 1.0)
	_hold(&"carnada_dormida", 1)
	_tap(nest, &"carnada_dormida")
	assert_true(nest.asleep)
	assert_eq(ear.count(&"munch"), 1)
	assert_almost_eq(float(ear.last(&"munch")[3]), nest.data.fed_pitch, 0.001, "many small mouths")
	_run(BEASTS.asleep_every_s * 2.0)
	assert_eq(ear.count(&"snore"), 0, "a hole does not snore")


# `creature`'s state is `named`, as the host's word has it.
func _state(creature: Creature, named: StringName) -> void:
	creature.state_id = creature.brain.names().find(named)
	_run(STEP_S)


func test_solo_the_pack_is_heard_to_eat_what_it_took() -> void:
	await _start()
	var dog := _creature(&"perro_jibaro", 2.0)
	for way: StringName in [&"DART", &"FETCH"]:
		_state(dog, way)
		_heard()
		_state(dog, &"FEAST")
		assert_eq(_heard(), [&"munch"] as Array[StringName], "out of a hand or off the ground: %s" % way)
		_run(5.0)
		assert_eq(_heard(), NONE, "once")
	_state(dog, &"PROWL")
	dog.world = CreatureWorld.new()
	_hold(&"fish_raw", 1)
	_tap(dog, &"fish_raw")
	assert_eq(body.inventory.count_id(&"fish_raw"), 0)
	assert_eq(dog.brain.names()[dog.state_id], &"FEAST")
	assert_eq(ear.count(&"munch"), 1, "and what is handed to it is one bite")


func test_solo_a_sleeper_met_asleep_waits_and_one_far_off_is_not_heard() -> void:
	await _start()
	var data := GameState.content.get_entry(&"creatures", &"fisherman_dog") as CreatureData
	var dog := session.spawn_creature(data, session.to_local(body.global_position) + Vector2(3.0 * TILE, 0.0))
	dog.set_physics_process(false)
	dog.asleep = true
	_run(BEASTS.asleep_every_s - 1.0)
	assert_eq(ear.count(&"snore"), 0, "he was asleep already")
	_run(1.5)
	assert_eq(ear.count(&"snore"), 1)
	dog.global_position += Vector2((BEASTS.hear_tiles + 1.0) * TILE, 0.0)
	_run(BEASTS.asleep_every_s * 2.0)
	assert_eq(ear.count(&"snore"), 1)


# --- a first animal -------------------------------------------------------------------------------

func test_solo_the_album_waits_for_the_remark() -> void:
	await _start()
	var album := AlbumKeeper.of(session)
	album.first_seen.emit(&"hutia", "¡Mira, una jutía!")
	LibretaKeeper.of(session).card.page_shown.emit("", "")
	_run(ALARMS.animal_after_s - 0.1)
	assert_eq(_heard(), NONE, "the player is still talking, and the page of it says nothing")
	album.first_seen.emit(&"serpiente", "¡Cuidado, un majá!")
	_run(ALARMS.animal_after_s - 0.1)
	assert_eq(_heard(), NONE, "nothing falls on the warning that cut in")
	_run(0.2)
	assert_eq(_heard(), [&"album_new"] as Array[StringName])
	_run(3.0)
	assert_eq(_heard(), NONE, "two together are one page turned")
	album.first_seen.emit(&"iguana", "")
	_run(STEP_S * 2.0)
	assert_eq(_heard(), [&"album_new"] as Array[StringName], "nothing to wait for")
	album.first_seen.emit(&"hutia", "¡Mira, una jutía!")
	_run(0.5)
	album.first_seen.emit(&"iguana", "")
	_run(ALARMS.animal_after_s - 0.6)
	assert_eq(_heard(), NONE, "one with nothing to say does not cut the wait short")
	_run(0.2)
	assert_eq(_heard(), [&"album_new"] as Array[StringName], "nor make it longer")


## The same with the album itself, which lets one that can hurt cut in on a harmless one.
func test_solo_the_chime_never_falls_on_a_warning() -> void:
	await _start()
	var album := AlbumKeeper.of(session)
	AlbumRig.hush(album)
	album.perfil.album_seen = PackedStringArray()
	_run(3.0)
	_heard()
	var at: Array[float] = []
	var chime_s: float = -1.0
	_creature(&"hutia", 3.0)
	album.first_seen.connect(func(_id: StringName, _line: String) -> void: at.append(0.0))
	for i: int in roundi(6.0 / STEP_S):
		if i == 40:
			_creature(&"perro_jibaro", 2.0)
		album.step(STEP_S)
		alarms.step(STEP_S)
		for k: int in at.size():
			at[k] += STEP_S
		if chime_s < 0.0 and ear.count(&"album_new") > 0:
			chime_s = at[-1]
	assert_eq(album.said.size(), 2, "%s" % [album.said])
	assert_lt(at[0] - at[1], ALARMS.animal_after_s, "the second cut in before the album had its turn")
	assert_almost_eq(chime_s, ALARMS.animal_after_s, 0.1, "after the last of the two")
	assert_eq(ear.count(&"album_new"), 1)
	# The remark that was cut goes with the frame.
	await wait_process_frames(1)


## No remark is longer than what the album waits: the last of its notes has begun before.
func test_the_wait_is_as_long_as_the_longest_remark() -> void:
	var longest_s: float = 0.0
	for id: StringName in GameState.content.list_ids(&"creatures"):
		var data := GameState.content.get_entry(&"creatures", id) as CreatureData
		for line: String in [data.sight_line_es, data.sight_line_en, data.night_sight_line_es, data.night_sight_line_en]:
			var said := Habladera.of(line, DataEnums.Emotion.NEUTRAL, HabladeraTuning.standard().call_notes)
			if not said.syllables.is_empty():
				longest_s = maxf(longest_s, (said.syllables[-1].at - said.syllables[0].at) / CaptureScene.REVEAL_CHARS_PER_S)
	assert_gt(longest_s, 0.5)
	assert_gt(ALARMS.animal_after_s, longest_s)
	assert_lt(ALARMS.animal_after_s, longest_s + 0.5, "and not much longer")


func test_solo_an_animal_that_got_the_better_of_them_is_not_celebrated() -> void:
	await _start()
	AlbumKeeper.of(session).first_seen.emit(&"reef_shark", "¡Tiburón!")
	_run(0.3)
	body.meters.add(DataEnums.Meter.HEALTH, -body.meters.health)
	_run(3.0)
	assert_true(body.meters.last_stand or body.meters.downed)
	assert_eq(ear.count(&"album_new"), 0)


# --- a friend who swims ---------------------------------------------------------------------------

func _company(peers: Array[int]) -> CompanySounds:
	session = SESSION_SCENE.instantiate() as CoopSession
	add_child_autofree(session)
	session.start()
	var ground := GridTerrain.new()
	ground.fill_rect(Rect2i(0, 0, 60, 60), DataEnums.Terrain.BEACH)
	for peer: int in peers:
		session._add_player(peer)
	for peer: int in session.peer_ids():
		var each := session.body(peer)
		each.player_input.enabled = false
		each.auto_advance = false
		each.set_physics_process(false)
		each.terrain = ground
		each.position = Vector2(200.0, 200.0)
	body = session.body(HOST)
	var company := CompanySounds.new()
	company.out.audio = ear
	add_child_autofree(company)
	company.set_process(false)
	company.bind(session, HOST)
	return company


# `who` goes `tiles` down the screen, a tenth of a tile a step.
func _go(company: CompanySounds, who: PlayerBody, tiles: float) -> void:
	for i: int in roundi(tiles * 10.0):
		who.position.y += 0.1 * TILE
		company.step(STEP_S)


# How loud `id` was last heard, with its place in the bank.
func _heard_db(id: StringName) -> float:
	return float(ear.last(id)[1]) + (load(SoundBank.STANDARD_PATH) as SoundBank).entry(id).volume_db


func test_a_friends_stroke_is_about_as_loud_as_their_step() -> void:
	var level: Dictionary[MovementStep.Move, float] = {}
	for move: MovementStep.Move in [MovementStep.Move.WALK, MovementStep.Move.SWIM]:
		# The first of each: every other one is a little softer.
		var company := _company([TITA])
		var tita := session.body(TITA)
		tita.position = body.position + Vector2(3.0 * TILE, 0.0)
		tita.movement_state = move
		company.step(STEP_S)
		ear.shots.clear()
		while ear.shots.is_empty():
			_go(company, tita, 0.1)
		var tiles: float = tita.position.distance_to(body.position) / TILE
		level[move] = _heard_db(StringName(ear.shots[0][0])) - float(COMPANY.distance_db(tiles, COMPANY.friend_tiles))
		if move == MovementStep.Move.SWIM:
			assert_almost_eq(float(ear.last(&"swim_stroke")[1]), COMPANY.friend_db + COMPANY.swim_db + float(COMPANY.distance_db(tiles, COMPANY.friend_tiles)), 0.01)
	assert_almost_eq(level[MovementStep.Move.SWIM], level[MovementStep.Move.WALK], 3.0)


func test_a_friend_who_is_down_dead_or_away_does_not_swim() -> void:
	var turns: Dictionary[String, Callable] = {
		"down": func(who: PlayerBody) -> void: who.meters.downed = true,
		"dead": func(who: PlayerBody) -> void: who.meters.dead = true,
		"away": func(who: PlayerBody) -> void: who.left_island = true,
		"captive": func(who: PlayerBody) -> void: who.captive = true,
	}
	for named: String in turns:
		var company := _company([TITA])
		var tita := session.body(TITA)
		tita.position.x += 3.0 * TILE
		tita.movement_state = MovementStep.Move.SWIM
		company.step(STEP_S)
		_go(company, tita, 2.0)
		assert_gt(ear.count(&"swim_stroke"), 0, "they swim")
		turns[named].call(tita)
		company.step(STEP_S)
		ear.shots.clear()
		# The water moves them on, and the last thing they did in it was swim.
		assert_eq(tita.movement_state, MovementStep.Move.SWIM)
		_go(company, tita, 4.0)
		assert_eq(ear.count(&"swim_stroke"), 0, named)


func test_a_friend_who_swims_is_heard_stroke_by_stroke() -> void:
	var company := _company([TITA])
	var tita := session.body(TITA)
	tita.position.x += 3.0 * TILE
	tita.movement_state = MovementStep.Move.SWIM
	company.step(STEP_S)
	_go(company, tita, 6.1)
	assert_eq(_heard(), [&"swim_stroke", &"swim_stroke", &"swim_stroke", &"swim_stroke", &"swim_stroke"] as Array[StringName], "one each 1.2 tiles")
	tita.movement_state = MovementStep.Move.WALK
	tita.position.y = body.position.y
	company.step(STEP_S)
	_go(company, tita, 6.1)
	assert_gt(_heard().size(), 5, "and steps come oftener")
	for quiet: MovementStep.Move in [MovementStep.Move.FLOAT, MovementStep.Move.DIVE, MovementStep.Move.DRAGGED]:
		tita.movement_state = quiet
		tita.position.y = body.position.y
		company.step(STEP_S)
		_go(company, tita, 4.0)
		assert_eq(_heard(), NONE, "carried, under the water or pulled along they take no stroke")
	tita.movement_state = MovementStep.Move.SWIM
	tita.position = body.position + Vector2((COMPANY.friend_tiles + 1.0) * TILE, 0.0)
	company.step(STEP_S)
	_go(company, tita, 4.0)
	assert_eq(_heard(), NONE, "nor far away")


func test_solo_ones_own_strokes_are_heard_once_and_not_by_this() -> void:
	var company := _company([])
	body.movement_state = MovementStep.Move.SWIM
	company.step(STEP_S)
	_go(company, body, 6.0)
	assert_eq(_heard(), NONE)


# --- and nothing changes --------------------------------------------------------------------------

func test_solo_listening_changes_nothing() -> void:
	await _start()
	var croc := _creature(&"el_viejo", 1.0)
	croc.sleep_for(60.0)
	_hold(CRAB, 3)
	var picture := func() -> Array:
		return [body.position, body.meters.health, body.meters.hunger, body.inventory.to_net(), croc.asleep, croc.health_left, croc.state_id, ApuntesKeeper.of(session).apuntes.written.duplicate()]
	var before: Array = picture.call()
	seed(77)
	var dice: int = randi()
	seed(77)
	_run(12.0)
	assert_gt(ear.count(&"snore"), 0)
	assert_eq(randi(), dice, "none of the game's dice are thrown")
	assert_eq(picture.call(), before)
