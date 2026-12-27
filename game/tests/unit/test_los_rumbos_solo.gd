extends GutTest
## los-rumbos with exactly 1 player, offline, through the game shell (journey "The heading at a
## fork", "The arrow post"; endings-progression "Run structure"): on a fixture journey whose second
## stop offers two fixture cays, the arrow post stands beside the raft site with the first offer, a
## hold at it turns the heading and the board, a crossing that leaves holds it, the next island is
## the chosen one at the fork's index and its own heading is free again; an island with no fork has
## no post; the notice row names the offers after a landing and the turn.

const SHELL_SCENE: PackedScene = preload("res://scenes/shell/game_shell.tscn")
const RUN_SEED: int = 7
var settings_path: String = UserTmp.path("test_los_rumbos_solo_settings.cfg")


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	FixtureIslands.put_in()


func after_each() -> void:
	Journey.use(null)
	FixtureIslands.take_out()
	WeatherManager.stop()
	NetManager.leave()
	for path: String in [settings_path, Perfil.path_beside(settings_path)]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _shell() -> GameShell:
	var shell := SHELL_SCENE.instantiate() as GameShell
	shell.settings_path = settings_path
	shell.seed_source = func() -> int: return RUN_SEED
	add_child_autofree(shell)
	(shell.screen as TitleScreen).solo_requested.emit()
	shell.session.body(1).player_input.enabled = false
	return shell


func _post(shell: GameShell) -> RumboPost:
	return RumboKeeper.of(shell.session).post()


func test_the_shipped_journey_has_no_post() -> void:
	var shell := _shell()
	assert_not_null(RumboKeeper.of(shell.session), "the keeper is attached")
	assert_false(shell.travel.fork_ahead())
	assert_null(_post(shell), "no fork ahead, no post")
	assert_eq(shell.travel.next_id(), &"coast_cay")


func test_a_lone_player_turns_the_heading_and_sails_there() -> void:
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	var shell := _shell()
	var body := shell.session.body(1)
	var offers: Array[StringName] = shell.travel.next_offers()
	assert_eq(offers.size(), 2, "the fork offers both cays")
	assert_true(offers.has(&"chain_b") and offers.has(&"chain_c"))
	assert_eq(offers, Journey.offers(2, RUN_SEED), "dealt from the run seed")
	assert_true(shell.travel.fork_ahead())
	# The post: beside the raft site, on a dry cell the player can walk to, showing the first offer.
	var post := _post(shell)
	assert_not_null(post, "a fork ahead puts the post up")
	if post == null:
		return
	var built: IslandLayout = shell.island.built
	var cell: Vector2i = RumboKeeper.cell_near_site(built)
	assert_eq(post.position, IslandLayout.cell_center(cell))
	var offset: Vector2i = cell - built.raft_site
	assert_gte(offset.x * offset.x + offset.y * offset.y, RumboKeeper.SITE_GAP * RumboKeeper.SITE_GAP, "clear of the raft site")
	assert_true(NpcPlacement.free_cells(built).has(cell), "a free dry cell reached from the landing")
	assert_eq(post.heading, offers[0])
	assert_eq(post.look(), RumboPost.LOOK_LEFT)
	assert_true(post.enabled)
	assert_eq(post.hold_time_s, RumboPost.HOLD_S)
	assert_eq(InteractPrompt.head_text(post, body, "E", HudText.load_default(), "es"), "[E] Cambiar el rumbo (ahora: %s)" % Journey.island_name(offers[0]))
	assert_eq(shell.travel.next_id(), offers[0], "unchosen, the first offer")
	# A hold at the post turns the heading to the other cay, and the board with it.
	post.use(body)
	assert_eq(shell.travel.heading_for(2), offers[1])
	assert_eq(shell.travel.next_id(), offers[1])
	assert_eq(post.heading, offers[1])
	assert_eq(post.look(), RumboPost.LOOK_RIGHT)
	assert_eq(shell.hud.rumbo_words.last_line, "Rumbo: %s." % Journey.island_name(offers[1]), "the lone player reads the heading")
	assert_eq(shell.hud.notice.shown_text(), shell.hud.rumbo_words.last_line)
	# A second turn wraps back to the first offer, and a third returns: the last turn stands.
	post.use(body)
	assert_eq(shell.travel.heading_for(2), offers[0])
	post.use(body)
	assert_eq(shell.travel.heading_for(2), offers[1])
	# A crossing leaves (any route: the island's own handler, as IslandRoutes' route_started calls it).
	shell.island._on_route_started(&"dolphins", [1] as Array[int])
	assert_true(shell.travel.heading_locked(), "the heading holds once a crossing has left")
	assert_false(post.enabled, "and the post can no longer be turned")
	assert_false(shell.travel.turn_heading(1), "a turn is refused")
	assert_eq(shell.travel.heading_for(2), offers[1])
	# The host moves the party on: the chosen cay at the fork's index, mile and stage.
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_id(), offers[1], "the chosen cay")
	assert_eq(shell.travel.history.current_index(), 2)
	assert_true(shell.travel.on_journey(), "an island its stop may hold is on the journey")
	assert_false(shell.travel.heading_locked(), "the new island's heading is free")
	assert_eq(shell.travel.next_id(), &"chain_a", "the stop after the fork is the line")
	assert_null(_post(shell), "no fork ahead of the cay, no post")


func test_landing_before_a_fork_names_the_offers() -> void:
	Journey.use(ForkJourney.make([&"chain_c", &"chain_a"] as Array[StringName], &"chain_c", 3))
	var shell := _shell()
	assert_false(shell.travel.fork_ahead(), "the sandbar leads to the line's cay")
	assert_null(_post(shell))
	shell.travel.travel(shell.travel.next_id())
	await wait_process_frames(2)
	assert_eq(shell.travel.history.current_id(), &"chain_b")
	assert_true(shell.travel.fork_ahead(), "a fork lies ahead of island 2")
	var post := _post(shell)
	assert_not_null(post, "the cay with no raft site puts the post by its solo spawn")
	if post == null:
		return
	var built: IslandLayout = shell.island.built
	var offset: Vector2i = RumboKeeper.cell_near_site(built) - built.solo_spawn
	assert_gte(offset.x * offset.x + offset.y * offset.y, RumboKeeper.SITE_GAP * RumboKeeper.SITE_GAP)
	var words: RumboWords = shell.hud.rumbo_words
	words.step(RumboWords.ARRIVAL_DELAY_S - 0.5)
	assert_eq(words.last_line, "", "nothing during the travel fade")
	words.step(1.0)
	var offers: Array[StringName] = shell.travel.next_offers()
	var expected: String = "Más pa'lante el rumbo se parte: %s o %s. Se escoge virando la flecha que 'tá al lao de la balsa." % [Journey.island_name(offers[0]), Journey.island_name(offers[1])]
	assert_eq(words.last_line, expected)
	assert_eq(words.fork_line(offers, "en"), "The way splits up ahead: %s or %s. You pick by turning the arrow by the raft." % [RumboWords.mid_sentence(Journey.island_name(offers[0], "en")), RumboWords.mid_sentence(Journey.island_name(offers[1], "en"))])
	assert_true(shell.hud.notice.shown_text().begins_with("Más pa'lante el rumbo se parte"), "on the notice row: %s" % shell.hud.notice.shown_text())


func test_three_offers_join_with_commas() -> void:
	var words := RumboWords.new()
	var line: String = words.fork_line([&"sandbar", &"coast_cay", &"reef_traps"] as Array[StringName], "es")
	assert_eq(line, "Más pa'lante el rumbo se parte: el banco de arena, el cayo de la costa o el cayo del arrecife. Se escoge virando la flecha que 'tá al lao de la balsa.")
	words.free()


func test_a_heading_a_stop_cannot_hold_is_dropped() -> void:
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	var shell := _shell()
	var offers: Array[StringName] = shell.travel.next_offers()
	shell.travel._follow_headings({"headings": PackedStringArray(["", "coast_cay"]), "heading_locked": 1})
	assert_true(shell.travel.headings.is_empty(), "the coast cay is not in stop 2's pool")
	assert_eq(shell.travel.heading_for(2), offers[0], "so the stop heads for its first offer")
	assert_true(shell.travel.heading_locked())
	shell.travel._follow_headings({"headings": PackedStringArray(["", String(offers[1])]), "heading_locked": 0})
	assert_eq(shell.travel.heading_for(2), offers[1])
	assert_false(shell.travel.heading_locked())
	assert_eq(shell.travel.headings_text(), PackedStringArray(["", String(offers[1])]))


# al-pie-de-la-flecha: a plank lying on the post's own cell took its press until somebody carried it off.
func test_solo_what_comes_to_rest_on_the_posts_cell_lies_beside_it() -> void:
	Journey.use(ForkJourney.make([&"chain_b", &"chain_c"] as Array[StringName], &"chain_a"))
	var shell := _shell()
	var post := _post(shell)
	assert_not_null(post)
	var plank := shell.session.spawn_pickup(&"driftwood", 1, post.position)
	var step: Vector2 = (plank.position - post.position).abs()
	assert_eq(maxf(step.x, step.y), float(IslandLayout.TILE), "on the next cell")
	assert_true(NpcPlacement.free_cells(shell.island.built).has(CreatureNav.cell_of(plank.position)), "dry, with nothing on it")
	var things: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		things.append(node as Interactable)
	var body := shell.session.body(1)
	assert_eq(InteractionPicker.pick(post.position, things, body), post, "at the post the press turns the arrow")
	assert_eq(InteractionPicker.pick(plank.position, things, body).get_parent(), plank, "over the plank it takes it")
	var elsewhere: Vector2 = post.position + Vector2(64.0, 0.0)
	assert_eq(shell.session.spawn_pickup(&"driftwood", 1, elsewhere).position, elsewhere, "nothing else moves")


func test_no_cache_lies_under_the_post() -> void:
	var table := BuriedCacheTable.standard()
	var caches: int = 0
	for run: int in 12:
		var data: IslandLayoutData = IslandSource.resolve(&"reef_traps", 3, 300 + run)["layout"]
		var built := IslandLayout.build(data)
		var post: Vector2i = RumboKeeper.cell_near_site(built)
		for roll: int in 40:
			var cells: Array[Vector2i] = BuriedCaches.pick_cells(built, table, roll)
			caches += cells.size()
			assert_false(cells.has(post), "run %d, roll %d" % [300 + run, roll]) if cells.has(post) else null
	assert_gt(caches, 100)
