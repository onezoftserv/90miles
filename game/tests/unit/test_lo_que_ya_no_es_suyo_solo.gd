extends GutTest
## lo-que-ya-no-es-suyo with exactly 1 player, offline: a hold on a thing that stops being theirs halfway does nothing
## at its end; the line of the sun in the rain waits for a talk to close; a needlefish as it leaps counts as a hunt; and
## the written warning of a bolt keeps its row until the bolt falls.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const PRESSURE: SquallPressureTuning = preload("res://resources/squall_pressure.tres")
const SMALL_FIRE: StringName = &"small_fire"
const NET: StringName = &"net"
const STEP_S: float = 0.1
const TILE: float = 16.0

var settings_path: String = UserTmp.path("test_lo_que_ya_no_es_suyo_solo_settings.cfg")
var session: CoopSession
var me: PlayerBody


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)


func after_each() -> void:
	WrittenSounds.on = false
	WrittenSounds.room_px = WrittenSounds.ROOM_PX
	Letra.size = Letra.Size.NORMAL
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _start(sky: WorldSky = null) -> void:
	session = SESSION_SCENE.instantiate() as CoopSession
	if sky != null:
		session.sky = sky
		session.climate = sky.climate
		session.world_state = {"run_seed": 31}
	add_child_autofree(session)
	session.start()
	me = session.body(CoopSession.HOST_ID)
	me.player_input.enabled = false


func _said() -> String:
	var bubble := me.get_node_or_null(NodePath(CoopSession.BUBBLE_NAME)) as SpeechBubble
	return bubble.text if bubble != null else ""


# --- a hold that is theirs no more -------------------------------------------------------------------

class _Fickle extends Interactable:
	var usable: bool = true

	func usable_by(_by: Node) -> bool:
		return usable


func test_what_stops_being_theirs_halfway_is_not_done_at_the_end_of_the_hold() -> void:
	var point := _Fickle.new()
	point.hold_time_s = 1.0
	add_child_autofree(point)
	watch_signals(point)
	var by := Node.new()
	add_child_autofree(by)
	var hold := InteractionHold.new()
	hold.update(true, 0.5, by, point)
	point.usable = false
	assert_false(hold.update(true, 0.5, by, null), "its ring went as it stopped being theirs")
	point.usable = true
	assert_false(hold.update(true, 2.0, by, null), "and the same press starts nothing")
	assert_signal_not_emitted(point, "interacted")
	hold.update(false, 0.1, by, null)
	hold.update(true, 0.5, by, point)
	assert_true(hold.update(true, 0.5, by, null), "a new press does it")
	assert_signal_emit_count(point, "interacted", 1)


# The net in hand, on ground where it does nothing: the hold makes a fogatica. A thieving crab comes near, the button is
# the net's, and the ring goes.
func test_no_fogatica_is_lit_after_the_net_took_the_button() -> void:
	var reef := FoodReef.new()
	await reef.land(self, settings_path)
	var recipe := GameState.content.get_entry(&"recipes", SMALL_FIRE) as RecipeData
	for need: StringName in recipe.inputs:
		reef.body.inventory.add(need, recipe.inputs[need])
	reef.body.inventory.add(&"dry_grass", 1)
	reef.in_hand(NET)
	var fire: GroundCraft = reef.body.crafter.ground_point
	var walk: Dictionary[Vector2i, int] = reef.built().walk_distances_from(reef.built().landing_cells()[0])
	for cell: Vector2i in walk:
		if SitePlacer.ground_fits(cell, recipe, reef.body.terrain, [] as Array[Vector2]):
			reef.stand_on(cell)
			if reef.pick() == fire:
				break
	assert_eq(reef.pick(), fire, "on some ground the net has nothing to do")
	var bag: Dictionary[StringName, int] = TakeWatch.bag(reef.body)
	var hold_s: float = fire.hold_time_for(reef.body)
	reef.hold(snappedf(hold_s / 2.0, STEP_S))
	var crab: Creature = reef.session.spawn_creature(GameState.content.get_entry(&"creatures", &"raid_crab") as CreatureData, reef.body.position + Vector2(2.0 * TILE, 0.0))
	crab.set_physics_process(false)
	assert_eq(reef.body.crafter.hand_work.verb_for(reef.body), HandWork.Verb.THROW, "the net is for the crab now")
	reef.hold(hold_s)
	reef.let_go()
	assert_eq(reef.structures(SMALL_FIRE).size(), 0, "no fire they did not ask for")
	assert_eq(TakeWatch.bag(reef.body), bag, "and nothing was spent")
	crab.free()
	reef.let_go()
	reef.hold(hold_s + 0.2)
	reef.let_go()
	assert_eq(reef.structures(SMALL_FIRE).size(), 1, "with the crab gone, a new hold lights it")


# --- what they say -----------------------------------------------------------------------------------

class _OpenTalk extends Node:
	var session: CoopSession
	var open: bool = true

	func is_open() -> bool:
		return open

	func talker_id() -> StringName:
		return &""


func test_the_sun_in_the_rain_waits_for_the_talk_to_close() -> void:
	var sky := WorldSky.from_catalog(GameState.content)
	sky.start_at(DayClock.MIDDAY_START_S + 30.0, 31)
	_start(sky)
	var forecast := SquallForecast.new()
	forecast.set_process(false)
	add_child_autofree(forecast)
	forecast.bind(session, CoopSession.HOST_ID, null)
	var talk := _OpenTalk.new()
	talk.session = session
	talk.add_to_group(OwnVoice.TALK_GROUP)
	add_child_autofree(talk)
	sky.weather.apply(WeatherCycle.DEFAULT_ID, 0.0, &"squall", 29.0)
	sky.advance(0.01)
	assert_true(StormRamp.first_drops(sky.weather))
	forecast.step()
	assert_eq(_said(), "", "somebody is talking to them")
	talk.open = false
	forecast.step()
	assert_has(Array(PRESSURE.sunshower_es), _said(), "and it still rains with the sun out")


func test_a_needlefish_that_leaps_counts_as_a_hunt() -> void:
	_start()
	var fish: Creature = session.spawn_creature(GameState.content.get_entry(&"creatures", &"agujon") as CreatureData, session.to_local(me.global_position + Vector2(2.0 * TILE, 0.0)))
	fish.set_physics_process(false)
	fish.state_id = int(LightLeap.State.LURK)
	assert_false(Hunt.after(me), "it follows the raft")
	fish.state_id = int(LightLeap.State.LEAP)
	assert_true(Hunt.after(me), "and now it comes at the light")
	assert_true(Hunt.is_on(fish), "so a bubble lets it be seen")


# --- the sounds in writing ----------------------------------------------------------------------------

func test_with_two_rows_the_bolt_that_is_coming_keeps_its_own_until_it_falls() -> void:
	WrittenSounds.on = true
	WrittenSounds.room_px = 2.0 * Letra.row_px()
	assert_eq(WrittenSounds.most(), 2, "large letters, or a phone's list open")
	Habla.set_locale("es")
	var mark: SoundData = AudioManager.bank.entry((load(IslandSoundTuning.STANDARD_PATH) as IslandSoundTuning).mark_id)
	var written := WrittenSounds.new()
	written.set_process(false)
	add_child_autofree(written)
	written.say("Una racha", WrittenSounds.SHOW_S)
	written.step(0.5)
	written._on_played(mark.id)
	written.step(0.3)
	written._on_played(&"thunder")
	assert_eq(written.texts(), [mark.caption_es, "Trueno"] as Array[String], "the gust makes way, and not the bolt")
	written.step(0.3)
	written._on_played(&"dog_bark")
	assert_eq(written.texts(), [mark.caption_es, "Ladrido"] as Array[String])
	written.step(mark.caption_s - 0.65)
	assert_eq(written.texts(), [mark.caption_es, "Ladrido"] as Array[String], "until it falls")
	written.step(0.1)
	assert_eq(written.texts(), ["Ladrido"] as Array[String], "and then it goes")
	# Beside a warning that goes on, the bolt has the other row, and what is no danger waits.
	written.step(WrittenSounds.SHOW_S)
	written.say("Motor: patrulla", 1.0, 0.0, true)
	written._on_played(mark.id)
	written._on_played(&"thunder")
	assert_eq(written.texts(), ["Motor: patrulla", mark.caption_es] as Array[String])
