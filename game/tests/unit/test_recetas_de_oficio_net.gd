extends GutTest
## recetas-de-oficio with a host and a client over ENet on localhost (real shells, ShellHarness):
## each peer's own background reaches the host from its install's settings, the client is told what
## its player is, the host refuses a craft of another player's background whatever the client asks,
## a mixed party covers more recipes than either player alone, a second choice changes nothing, and
## what the run teaches a client's player reaches that client and no one else. The 1-player cases
## are in test_recetas_de_oficio_solo.gd.

const BENCH: NodePath = ^"HutWorkbench"

var shells: ShellHarness


func before_each() -> void:
	NetManager.start_solo()
	WeatherManager.stop()
	WeatherManager.sky.start_at(0.0)
	shells = ShellHarness.new(self)


func after_each() -> void:
	shells.teardown()
	WeatherManager.stop()
	get_tree().paused = false
	NetManager.leave()


func _known(body: PlayerBody) -> PackedStringArray:
	var ids := PackedStringArray()
	for recipe: RecipeData in body.crafter.known_recipes():
		if recipe.is_oficio():
			ids.append(String(recipe.id))
	ids.sort()
	return ids


func test_a_mixed_party_covers_more_and_the_host_checks_each_player() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	host.settings.background_id = &"mecanico"
	papo.settings.background_id = &"medico"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_on_host.background_id == &"medico"), "the client's background reaches the host")
	assert_eq(yuni.background_id, &"mecanico", "the host's own is set at once")
	var papo_own: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_own.background_id == &"medico"), "and the client is told what its player is")
	assert_eq(_known(papo_own), PackedStringArray(["suero_casero"]), "the client's list shows the Médico's recipe")
	assert_eq(_known(yuni), PackedStringArray(["raft_calafateo"]))
	assert_eq(_known(papo_on_host), PackedStringArray(["suero_casero"]), "a mixed party covers two")
	# The host decides: Papo asks for the Mecánico's recipe and for the Músico's, with the inputs.
	var bench := host.session.get_node(BENCH) as Workbench
	var path: NodePath = host.session.get_path_to(bench)
	papo_on_host.global_position = bench.global_position + Vector2(0.0, 10.0)
	papo_on_host.inventory.add(&"coco", 3)
	papo_on_host.inventory.add(&"driftwood", 1)
	# Re-pinned 2026-12-12 (todo-aparece): the suero takes salt, not a sea grape.
	papo_on_host.inventory.add(&"salt", 1)
	assert_false(host.session.craft_for(papo_id, &"maracas", path), "no maracas for a Médico")
	assert_false(papo_on_host.crafter.is_crafting())
	assert_true(host.session.craft_for(papo_id, &"suero_casero", path), "their own starts")
	papo_on_host.crafter.cancel()
	# A second choice changes nothing, and is answered with what the host holds.
	Oficio.of(papo_own).choose(&"musico")
	await wait_process_frames(6)
	assert_eq(papo_on_host.background_id, &"medico", "one background a run")
	assert_eq(papo_own.background_id, &"medico")
	# The run teaches Papo's player: Papo's peer hears it, the host's player learns nothing.
	var papo_oficio := Oficio.of(papo_own)
	watch_signals(papo_oficio)
	assert_true(Oficio.of(papo_on_host).learn(&"raft_calafateo"))
	assert_true(await shells.wait(func() -> bool: return papo_oficio.has_learned(&"raft_calafateo")), "the client learns it")
	assert_signal_emitted_with_parameters(papo_oficio, "learned", [&"raft_calafateo"])
	assert_eq(_known(papo_own), PackedStringArray(["raft_calafateo", "suero_casero"]))
	assert_true(await shells.wait(func() -> bool: return papo.hud.notice.shown_text() == "Aprendiste: Calafateo"), "and its notice row says so")
	assert_false(Oficio.of(yuni).has_learned(&"suero_casero"), "nobody else learned anything")
	# A message that is not from the host changes nothing on the host's copy of Papo.
	var yuni_on_papo: PlayerBody = papo.session.body(1)
	Oficio.of(yuni_on_papo).choose(&"musico")
	await wait_process_frames(6)
	assert_eq(yuni.background_id, &"mecanico", "a client cannot choose for another player")


func test_a_party_teaching_reaches_every_player() -> void:
	var host := shells.add_host("Yuni", func() -> int: return 7)
	var papo := await shells.join_lobby("Papo")
	assert_not_null(papo, "Papo reached the lobby")
	if papo == null:
		return
	papo.settings.background_id = &"maestro"
	assert_true(await shells.begin_run(), "both in the run")
	host.island.with_creatures = false
	var papo_id: int = shells.peer_id(papo)
	var yuni: PlayerBody = host.session.body(1)
	var papo_on_host: PlayerBody = host.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return papo_on_host.background_id == &"maestro"))
	assert_eq(yuni.background_id, &"pescador", "the host kept the fresh install's background")
	# Ramón's reward as its data says it: TEACH_RECIPE to the party.
	var ramon := GameState.content.get_entry(&"npcs", &"ramon") as NpcData
	var teach: EffectData = null
	for effect: EffectData in ramon.quests[0].rewards:
		if effect.kind == EffectData.Kind.TEACH_RECIPE:
			teach = effect
	assert_not_null(teach)
	assert_eq(teach.target, EffectData.Target.PARTY)
	EffectApplier.apply(teach, papo_on_host, papo_on_host)
	assert_true(Oficio.of(papo_on_host).has_learned(&"pescado_salao"), "the Maestro learned it")
	assert_false(Oficio.of(yuni).has_learned(&"pescado_salao"), "the Pescador already knew")
	assert_not_null(yuni.crafter.recipe_for(&"pescado_salao"))
	var papo_own: PlayerBody = papo.session.body(papo_id)
	assert_true(await shells.wait(func() -> bool: return Oficio.of(papo_own).has_learned(&"pescado_salao")), "and the client's copy follows")
