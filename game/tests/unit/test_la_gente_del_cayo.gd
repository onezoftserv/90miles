extends GutTest
## la-gente-del-cayo with exactly 1 player, offline, through the real shell (npcs-dialogue "A rolled
## chance", "La señora del cayo", "The people of the tour boat"; escape-routes "Someone who shows the
## ways out"; ui-shell "Someone drew you the island"): the lady stands by a palm on about half the
## runs' sandbars, the same on every ask; each of three stories is told once for one cup of rain; the
## two women and the tourist stand by the sunk tour boat, never at the river mouth; a tarp charts the
## mangrove and shows its ways out, for the stay and for the island loading anew; a coconut buys a
## minute of the phone, which lifts everyone. And their words pass the checks every dialogue does.

const SENORA: StringName = &"senora_del_cayo"
const YAMILE: StringName = &"yamile"
const SUSET: StringName = &"suset"
const TURISTA: StringName = &"turista"
const CHAIN: StringName = &"mangrove_maze"
const WRECK: StringName = &"lancha_turistica"
const CUP: StringName = &"rain_cup"
const GUIDE: StringName = &"guia_del_manglar"
const STORIES: Array[StringName] = [&"barrio", &"porque", &"quien"]
const LAND_S: float = 20.0

var rig: PeopleRig = PeopleRig.new(self, "test_la_gente_del_cayo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	Journey.use(null)
	ChainVariants.pin(CHAIN, &"")
	rig.after()


func after_all() -> void:
	ChainVariants.unpin(CHAIN)


func _npc(id: StringName) -> NpcData:
	return GameState.content.get_entry(&"npcs", id) as NpcData


# A solo shell on the mangrove key as island 2 of a short journey, in its `variant` look.
func _on_the_mangrove(variant: StringName = &"") -> GameShell:
	ChainVariants.pin(CHAIN, variant)
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	var shell := rig.shell(3)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	if shell.travel.history.current_id() != CHAIN:
		return null
	await wait_process_frames(2)
	shell.session.body(1).player_input.enabled = false
	LibretaKeeper.of(shell.session).card.clear()
	return shell


func test_the_words_are_whole() -> void:
	for id: StringName in [SENORA, YAMILE, SUSET, TURISTA]:
		assert_gt(rig.check_dialogue(StringName("%s_talk" % id), id), 5, "%s talks" % id)
		assert_not_null(NpcLookData.of(id), "%s has a look" % id)
	for id: StringName in [SENORA, YAMILE, TURISTA] as Array[StringName]:
		assert_gt(rig.check_dialogue(StringName("%s_libreta" % id), id), 0, "%s in the libreta" % id)


func test_the_chance_is_rolled_from_the_seed() -> void:
	NpcPlacement.unpin_all()
	var npc := _npc(SENORA)
	var rule := NpcPlacement.rule_for(npc, &"sandbar", 1)
	assert_not_null(rule)
	assert_null(NpcPlacement.rule_for(npc, &"sandbar", 2), "the first island only")
	var stood: int = 0
	for run_seed: int in 400:
		var here: bool = NpcPlacement.rolls_in(SENORA, rule, run_seed, 1)
		assert_eq(NpcPlacement.rolls_in(SENORA, rule, run_seed, 1), here)
		stood += 1 if here else 0
	assert_between(stood, 160, 240, "about half the runs")
	var mirta := _npc(&"mirta")
	assert_true(NpcPlacement.rolls_in(&"mirta", mirta.spawn_rules[0], 1, 4), "a plain rule always places")
	NpcPlacement.hold_off()
	assert_false(NpcPlacement.rolls_in(SENORA, rule, 1, 1), "suites are held clear of her")


func test_solo_three_stories_buy_three_cups() -> void:
	NpcPlacement.pin(SENORA, true)
	var shell := rig.shell()
	await wait_process_frames(2)
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var standing := keeper.body_of(SENORA)
	assert_not_null(standing, "she stands on the sandbar")
	if standing == null:
		return
	var near: float = INF
	for palm: Vector2i in shell.island.built.palms:
		near = minf(near, Vector2(palm - CreatureNav.cell_of(standing.position)).length())
	assert_lte(near, 2.0, "in a palm's shade")
	body.global_position = standing.global_position + Vector2(8.0, 0.0)
	var line: StringName = PeopleRig.talk(shell, SENORA)[-1]
	var talk := keeper.talk_of(SENORA)
	assert_eq(NpcChoices.offered(talk, line, body).size(), 3, "three stories to tell")
	for at: int in STORIES.size():
		assert_true(keeper.choices.decide(1, SENORA, line, STORIES[at]), "tells %s" % STORIES[at])
		assert_eq(body.inventory.count_id(CUP), at + 1, "a cup a story")
		assert_false(keeper.choices.decide(1, SENORA, line, STORIES[at]), "never twice")
		line = keeper.last_heard[-1]
		assert_eq(NpcChoices.offered(talk, line, body).size(), 2 - at, "the ones left")
	line = PeopleRig.talk(shell, SENORA)[-1]
	assert_true(String(line).begins_with("senora_del_cayo_chat_"))
	assert_true(NpcChoices.offered(talk, line, body).is_empty(), "no story left to sell")


func test_solo_a_tarp_buys_the_mangrove() -> void:
	var shell: GameShell = await _on_the_mangrove()
	assert_not_null(shell)
	if shell == null:
		return
	var keeper := NpcKeeper.of(shell.session)
	var body := shell.session.body(1)
	var wreck: Vector2i = shell.island.built.poi_cells[WRECK]
	var cells: Dictionary[Vector2i, bool] = {}
	for id: StringName in [YAMILE, SUSET, TURISTA]:
		var standing := keeper.body_of(id)
		assert_not_null(standing, "%s by the boat" % id)
		if standing == null:
			return
		var cell := CreatureNav.cell_of(standing.position)
		cells[cell] = true
		assert_lte(Vector2(cell - wreck).length(), 8.0, "%s near the wreck" % id)
	assert_eq(cells.size(), 3, "each on a cell of their own")
	var routes := shell.session.get_node(^"Routes") as IslandRoutes
	var map := MapKeeper.of(shell.session)
	map.step()
	assert_false(map.charted, "nobody drew it yet")
	for route: RouteData in routes.offered:
		routes.discovered.erase(route.id)
	PeopleRig.talk(shell, YAMILE)
	PeopleRig.hold(body, &"tarp")
	assert_eq(keeper.prompt_for(YAMILE, body, "es"), "Darle la lona a Yamilé")
	assert_eq(PeopleRig.talk(shell, YAMILE)[0], &"yamile_la_lona_done_1")
	assert_eq(body.inventory.count_id(&"tarp"), 0, "the tarp is theirs")
	assert_gt(routes.offered.size(), 1)
	for route: RouteData in routes.offered:
		assert_true(routes.is_discovered(route.id), "%s shown" % route.id)
	assert_true(shell.session.run_record.has_flag(GUIDE))
	map.step()
	assert_true(map.charted and map.guided, "the whole key on the map")
	assert_eq(map.count_known(MapKeeper.Known.CHARTED), map.layout.size.x * map.layout.size.y)


func test_solo_a_coconut_buys_a_minute() -> void:
	var shell: GameShell = await _on_the_mangrove()
	assert_not_null(shell)
	if shell == null:
		return
	var body := shell.session.body(1)
	PeopleRig.talk(shell, TURISTA)
	PeopleRig.hold(body, &"coco")
	body.meters.morale = 50.0
	PeopleRig.talk(shell, TURISTA)
	assert_almost_eq(body.meters.morale, 62.0, 0.5, "somebody heard they are alive")
	assert_eq(body.inventory.count_id(&"coco"), 0)
	PeopleRig.hold(body, &"coco")
	PeopleRig.talk(shell, TURISTA)
	assert_almost_eq(body.meters.morale, 62.0, 0.5, "one bar, one call")
	assert_eq(body.inventory.count_id(&"coco"), 1)


func test_nobody_at_the_river_mouth() -> void:
	var shell: GameShell = await _on_the_mangrove(&"rio")
	assert_not_null(shell)
	if shell == null:
		return
	for id: StringName in [YAMILE, SUSET, TURISTA]:
		assert_null(NpcKeeper.of(shell.session).body_of(id), "%s went with the other boat" % id)
