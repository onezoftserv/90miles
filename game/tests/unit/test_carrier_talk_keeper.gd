extends GutTest
## CarrierTalkKeeper (npcs-dialogue "A skipper talks at his moored boat"), with exactly 1 player,
## offline, on a run whose coast cay rolls Ramón's cove. test_la_caleta_solo.gd plays his greeting,
## chat, ready lines and sailing; here what that run does not reach: the greeting comes first even
## with the price in hand, who is and is not a skipper at a boat, what counts as having met him, and
## which departures take him along.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const ROUTE: StringName = &"esperanza_ii"
const RAMON: StringName = &"ramon"
## Run seeds searched for one whose coast cay rolls the cove.
const SEARCH: int = 40

var settings_path: String = UserTmp.path("test_carrier_talk_keeper_settings.cfg")


func before_each() -> void:
	WeatherManager.stop()


func after_each() -> void:
	WeatherManager.sky.weather.rolls_enabled = true
	WeatherManager.sky.start_at(0.0)
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# A solo shell on the coast cay with the cove, or null.
func _at_the_cove() -> GameShell:
	var found: int = 0
	for run_seed: int in range(1, SEARCH + 1):
		var resolved: Dictionary = IslandSource.resolve(&"coast_cay", 2, run_seed)
		if IslandRoutes.offered_ids(resolved["layout"]).has(ROUTE):
			found = run_seed
			break
	assert_gt(found, 0, "one of the first %d runs rolls the cove" % SEARCH)
	if found == 0:
		return null
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return found
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	await wait_process_frames(2)
	WeatherManager.sky.weather.rolls_enabled = false
	WeatherManager.stop()
	shell.travel.travel(&"coast_cay")
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	if NpcKeeper.of(shell.session).body_of(RAMON) == null:
		fail_test("Ramón stands by his boat")
		return null
	return shell


# The price of the boat, as her route asks it, into the player's pack.
func _give_the_price(body: PlayerBody) -> RouteData:
	var route := GameState.content.get_entry(&"routes", ROUTE) as RouteData
	for need: ConditionData in route.requirements:
		body.inventory.add(need.ref_id, int(need.amount))
	assert_true(RouteLauncher.can_start(route, body), "the price is in hand")
	return route


func _starts_with(lines: Variant, state: String) -> bool:
	var said: Array = lines
	return not said.is_empty() and String(said[0]).begins_with("ramon_%s_%s" % [ROUTE, state])


func test_the_first_talk_greets_even_with_the_price_in_hand() -> void:
	var shell: GameShell = await _at_the_cove()
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var skippers := keeper.skippers
	var ramon := keeper.talk_of(RAMON)
	_give_the_price(body)
	var first: Dictionary = skippers.talk(RAMON, body, ramon)
	assert_true(_starts_with(first.get("lines", []), "greet"), str(first))
	assert_eq(first.get("first"), true)
	assert_eq(first.get("paid"), false, "a talk takes nothing")
	var second: Dictionary = skippers.talk(RAMON, body, ramon)
	assert_true(_starts_with(second.get("lines", []), "ready"), str(second))
	assert_eq(second.get("first"), false)


func test_meeting_him_at_the_boat_is_each_players_own() -> void:
	var shell: GameShell = await _at_the_cove()
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var ramon := keeper.talk_of(RAMON)
	keeper.skippers.talk(RAMON, shell.session.body(1), ramon)
	var other := CoopSession.PLAYER_SCENE.instantiate() as PlayerBody
	other.auto_advance = false
	add_child_autofree(other)
	var greeted: Dictionary = keeper.skippers.talk(RAMON, other, ramon)
	assert_true(_starts_with(greeted.get("lines", []), "greet"), str(greeted))


func test_no_skipper_no_player_or_no_boat_lines_leaves_the_talk_alone() -> void:
	var shell: GameShell = await _at_the_cove()
	if shell == null:
		return
	var body := shell.session.body(1)
	var keeper := NpcKeeper.of(shell.session)
	var skippers := keeper.skippers
	var ramon := keeper.talk_of(RAMON)
	assert_eq(skippers.talk(RAMON, null, ramon), {})
	assert_eq(skippers.talk(RAMON, body, null), {})
	assert_null(skippers.boat_of(&"nobody"))
	assert_eq(skippers.talk(&"nobody", body, ramon), {}, "an NPC with no boat of his own")
	# A skipper with nothing to say about his boat: no answer, and he has not been met there.
	var mute := NpcTalk.new()
	mute.npc = ramon.npc
	mute.dialogue = DialogueData.new()
	assert_eq(skippers.talk(RAMON, body, mute), {})
	var greeted: Dictionary = skippers.talk(RAMON, body, ramon)
	assert_true(_starts_with(greeted.get("lines", []), "greet"), "still his first: %s" % greeted)


func test_once_the_boat_is_gone_he_is_nobodys_skipper() -> void:
	var shell: GameShell = await _at_the_cove()
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var routes := shell.session.get_node("Routes") as IslandRoutes
	var route: RouteData = keeper.skippers.boat_of(RAMON)
	assert_not_null(route)
	if route == null:
		return
	assert_eq(route.id, ROUTE)
	(routes.sightings[ROUTE] as RouteSighting).gone = true
	assert_null(keeper.skippers.boat_of(RAMON))
	assert_eq(keeper.skippers.talk(RAMON, shell.session.body(1), keeper.talk_of(RAMON)), {})


func test_only_his_own_boats_departure_takes_him() -> void:
	var shell: GameShell = await _at_the_cove()
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var skippers := keeper.skippers
	var index: int = shell.travel.history.current_index()
	var sailed: Array[StringName] = []
	skippers.sailed_off.connect(func(id: StringName) -> void: sailed.append(id))
	# The role's own handler, so that no crossing starts.
	skippers._on_route_started(&"raft", [1] as Array[int])
	assert_false(skippers.is_gone(RAMON, index), "the raft is nobody's boat")
	assert_not_null(keeper.body_of(RAMON))
	skippers._on_route_started(ROUTE, [1] as Array[int])
	assert_true(skippers.is_gone(RAMON, index))
	assert_false(skippers.is_gone(RAMON, index + 1), "gone from that island only")
	assert_null(keeper.body_of(RAMON))
	skippers._on_route_started(ROUTE, [1] as Array[int])
	skippers.sailed("nobody")
	assert_eq(sailed, [RAMON] as Array[StringName], "he sails once")
	await wait_process_frames(2)
