extends GutTest
## cada-uno-en-su-lao with exactly 1 player, offline (npcs-dialogue "Camps keep apart"; island-generation
## "Places with an aura"): the two crews of balseros camp twelve tiles or more from each other and from
## everybody else on the island, and nearer only where there is no sand that far; Yoyo waits on the
## fourth island's reef and the fifth keeps Tito, Fefa and Eusebio; and the wrecked raft of a reef is its
## empty raft, unless the coast guard marked that one as rescued.

const SESSION_SCENE: PackedScene = preload("res://scenes/net/coop_session.tscn")
const CREWS: Dictionary[StringName, StringName] = {&"los_del_motor": &"other_raft", &"otros_balseros": &"balseros_camp"}
const RAFT: StringName = &"balsa_vacia"
const WRECK: StringName = &"balsa_rota"
const APART: float = 12.0
const TILE: float = 16.0
const RUN_SEED: int = 7

var rig: PeopleRig


func before_each() -> void:
	rig = PeopleRig.new(self, "test_cada_uno_en_su_lao_solo")
	rig.before()


func after_each() -> void:
	SetPieceSites.hold_off()
	rig.after()


func _people(shell: GameShell) -> Dictionary[StringName, Vector2]:
	var found: Dictionary[StringName, Vector2] = {}
	var keeper := NpcKeeper.of(shell.session)
	for id: StringName in GameState.content.list_ids(&"npcs"):
		var body := keeper.body_of(id)
		if body != null:
			found[id] = body.position
	return found


func _apart(at: Vector2, other: Vector2) -> float:
	return at.distance_to(other) / TILE


func test_solo_the_camps_keep_to_themselves_and_the_others_to_their_places() -> void:
	var shell := rig.shell(RUN_SEED)
	# Los del motor come once a run and the others twice at most: they are kept for the reefs.
	await rig.go_to(shell, 2)
	for piece: StringName in CREWS.values():
		SetPieceSites.pin(piece, true)
	for index: int in [3, 4, 5]:
		await rig.go_to(shell, index)
		assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
		var people := _people(shell)
		for crew: StringName in CREWS:
			if not people.has(crew):
				continue
			for id: StringName in people:
				if id != crew:
					assert_gte(_apart(people[crew], people[id]), APART, "island %d: %s from %s" % [index, crew, id])
		for id: StringName in people:
			for other: StringName in people:
				if id != other:
					assert_gte(_apart(people[id], people[other]), 1.5, "island %d: %s and %s in one step" % [index, id, other])
		if index == 3:
			assert_true(people.has(&"los_del_motor") and people.has(&"otros_balseros"), "both camp on the first reef: %s" % [people.keys()])
		assert_eq(people.has(&"yoyo"), index == 4, "Yoyo waits on the fourth island alone")
		if index == 5:
			assert_true(people.has(&"tito") and people.has(&"fefa") and people.has(&"eusebio"), "the fifth has its three: %s" % [people.keys()])


func test_a_crowded_sand_still_has_room_for_a_camp() -> void:
	var island: GeneratedIsland = ReefSamples.island(1)
	var palm: Vector2i = island.built.palms[0]
	var near: Vector2i = NpcPlacement.cell_for(island.built, palm)
	var people: Array[Vector2i] = [near]
	var far: Vector2i = NpcPlacement.cell_for(island.built, palm, people, [], people, int(APART))
	assert_gte(Vector2(far).distance_to(Vector2(near)), APART, "it moves over")
	var everywhere: Array[Vector2i] = []
	for y: int in range(0, island.built.size.y, 8):
		for x: int in range(0, island.built.size.x, 8):
			everywhere.append(Vector2i(x, y))
	assert_eq(NpcPlacement.cell_for(island.built, palm, [], [], everywhere, int(APART)), near, "with nowhere to go it camps where it would have")


# The reef `built` furnished with the first island number at which its places' dice stand the wreck.
func _wrecked(layout: IslandLayoutData, built: IslandLayout) -> AnimoPlaces:
	for index: int in range(2, 60):
		var rng := RandomNumberGenerator.new()
		rng.seed = AnimoPlaces.layout_seed(layout, index)
		var session := SESSION_SCENE.instantiate() as CoopSession
		add_child_autofree(session)
		session.start()
		var places := AnimoPlaces.furnish(session, built, layout, index)
		if places.place != null and places.place.piece_id == WRECK:
			return places
	return null


func test_solo_a_reef_has_one_raft_with_nobody() -> void:
	var seen: Dictionary[bool, bool] = {}
	for run_seed: int in range(1, 9):
		var island: GeneratedIsland = ReefSamples.island(run_seed)
		var cell: Vector2i = island.built.poi_cells[RAFT]
		var marked: bool = PoiLooks.decor_id(RAFT, cell) != RAFT
		if seen.has(marked):
			continue
		var places := _wrecked(island.layout, island.built)
		assert_not_null(places, "run %d: the wreck comes at some island number" % run_seed)
		if places == null:
			continue
		seen[marked] = true
		var poi := GameState.content.get_entry(&"pois", RAFT) as PoiData
		var at: Vector2 = IslandLayout.cell_center(cell)
		assert_eq(places.place.position == at, not marked, "run %d: the wreck is the empty raft unless it was rescued" % run_seed)
		assert_eq(places.place.drawn_by_poi, not marked, "and is not drawn over it")
		assert_eq(places.place.line_es == poi.description_es, not marked, "it reads as the raft it is")
		assert_eq(places.points[-1].memorial, places.place, "the rite is held beside it")
		assert_true(_walkable_beside(island.built, places.points[-1].position), "where a player can stand")
	assert_eq(seen.size(), 2, "one reef with the raft as it is and one with it marked")


func _walkable_beside(built: IslandLayout, at: Vector2) -> bool:
	var reached: Dictionary[Vector2i, bool] = built.reachable_from(built.landing_cells()[0])
	var cell := Vector2i((at / TILE).floor())
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if reached.has(cell + Vector2i(dx, dy)):
				return true
	return false
