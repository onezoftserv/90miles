extends GutTest
## con-quien-hablas with exactly 1 player, offline (npcs-dialogue "Whoever talks is seen", player-movement
## "Interaction"): the lone player walks four runs, through every kind of island, and finds everybody in
## plain sight, with the button theirs from every side; and what the seed lays lies where it lay.
## To measure more of them, and what is hidden and crowded, on this code or on any other:
##   CON_QUIEN_RUNS=0,32 CON_QUIEN_OUT=/tmp/people.txt (then run this script alone)

const TILE: float = 16.0
const CAMP: StringName = &"otros_balseros"
const COAST_CAMP: StringName = &"balseros_camp"
const RAMON: StringName = &"ramon"
const YOYO: StringName = &"yoyo"

var rig: PeopleRig
var figures: int = 0
var hidden: int = 0
var crowded: int = 0
var stepped: int = 0
# The slogans and the pages compared with their dice, and those that would lie elsewhere had they followed.
var slogans: int = 0
var pages: int = 0
var would_follow: Dictionary[String, int] = {"slogans": 0, "pages": 0}
var farthest: float = 0.0
var rows: PackedStringArray = PackedStringArray()


func before_each() -> void:
	rig = PeopleRig.new(self, "test_con_quien_hablas_solo")
	rig.before()


func after_each() -> void:
	Journey.use(null)
	SetPieceSites.hold_off()
	NpcPlacement.hold_off()
	rig.after()


func test_solo_everybody_is_seen_on_every_kind_of_island() -> void:
	var runs: PackedStringArray = OS.get_environment("CON_QUIEN_RUNS").split(",", false)
	var measuring: bool = runs.size() == 2
	for run_seed: int in range(runs[0].to_int(), runs[1].to_int()) if measuring else range(PeopleSpots.WALKS.size()):
		await PeopleSpots.walk(rig, run_seed, _look.bind(run_seed, measuring))
	rows.append("%d people and piles: %d hidden, %d beside something; %d stepped aside, %.1f tiles at most" % [figures, hidden, crowded, stepped, farthest])
	gut.p(rows[-1])
	if measuring:
		var out := FileAccess.open(OS.get_environment("CON_QUIEN_OUT"), FileAccess.WRITE)
		out.store_string("\n".join(rows) + "\n")
	assert_gt(figures, 50, "four runs meet a crowd")
	assert_gt(stepped, 0, "somebody had to step aside")
	if not measuring:
		gut.p("%d slogans and %d pages where their dice put them; on some islands they would follow: %s" % [slogans, pages, would_follow])
		assert_gt(would_follow["slogans"], 0, "these runs tell slogans that follow the people from slogans that do not")
		assert_gt(would_follow["pages"], 0, "and pages")


func _look(shell: GameShell, index: int, run_seed: int, measuring: bool) -> void:
	var keeper := NpcKeeper.of(shell.session)
	var tag: String = "seed %d island %d %s" % [run_seed, index, shell.travel.history.current_id()]
	for spot: PeopleSpots.Spot in PeopleSpots.of(shell):
		figures += 1
		hidden += int(spot.hidden())
		crowded += int(not spot.beside.is_empty())
		if spot.hidden() or not spot.beside.is_empty():
			rows.append("%s: %s" % [tag, spot])
		if not measuring:
			assert_false(spot.hidden(), "%s: %s behind a palm" % [tag, spot])
			assert_eq(spot.beside.size(), 0, "%s: %s has company" % [tag, spot])
	for id: StringName in keeper.cells_placed():
		var step: float = Vector2(CreatureNav.cell_of(keeper.body_of(id).position) - keeper.cell_drawn(id)).length()
		stepped += int(step > 0.0)
		farthest = maxf(farthest, step)
		if step > NpcPlacement.SIDESTEP_TILES:
			rows.append("%s: %s stepped %.1f tiles, from %s" % [tag, id, step, keeper.cell_drawn(id)])
	if not measuring:
		_the_dice_are_the_same(shell, keeper, tag)


# The locked box and its clue, the slogans with their note and their cache, and the found pages are drawn by the
# people's places and only step off somebody's feet.
func _the_dice_are_the_same(shell: GameShell, keeper: NpcKeeper, tag: String) -> void:
	var built: IslandLayout = shell.travel.island.built
	var index: int = shell.travel.history.current_index()
	var seed_value: int = hash(Vector2i(shell.travel.run_seed(), index))
	if keeper.locks.box() != null:
		_stay(DominoKeeper.spots(built, keeper.locks.table, seed_value, keeper.cells_drawn() + keeper.ways_take()), keeper.locks.cells_stood(), keeper, "%s: the box and its clue" % tag)
	var signs: Array[Vector2i] = keeper.consignas.cells_stood()
	if not signs.is_empty():
		var held: Array[Vector2i] = keeper.locks.cells_stood() + keeper.ways_take()
		var drawn: Array[Vector2i] = _slogans(built, keeper, seed_value, keeper.cells_drawn() + held)
		_stay(drawn, signs, keeper, "%s: the slogans" % tag)
		slogans += signs.size()
		would_follow["slogans"] += int(_slogans(built, keeper, seed_value, keeper.cells_taken() + held) != drawn)
	var layer := FoundPages.of(shell.session)
	var pois: Array[Dictionary] = layer._pois(IslandSource.source_id(shell.travel.island.layout), index)
	var variant: StringName = ChainVariants.variant_id(shell.travel.island.layout)
	var meant: Array[Vector2i] = FoundPages.cells_by(built, pois, keeper.cells_drawn(), shell.travel.run_seed(), index, variant)
	assert_eq(keeper.pages_here(), meant, "%s: whoever steps aside knows where the pages go" % tag)
	would_follow["pages"] += int(FoundPages.cells_by(built, pois, keeper.cells_taken(), shell.travel.run_seed(), index, variant) != meant)
	for thing: Interactable in _things(shell):
		if PeopleSpots.is_page(thing):
			pages += 1
			var cell: Vector2i = CreatureNav.cell_of(thing.global_position)
			assert_true(meant.has(cell), "%s: %s on %s, of %s" % [tag, (thing.get_parent() as WorldItem).item_id, cell, meant])


func _slogans(built: IslandLayout, keeper: NpcKeeper, seed_value: int, occupied: Array[Vector2i]) -> Array[Vector2i]:
	var picked: Dictionary = ConsignaKeeper.spots(built, keeper.consignas.table, seed_value, occupied)
	var cells: Array[Vector2i] = []
	cells.assign(picked["cells"] + [picked["hint"], picked["cache"]])
	return cells


func _stay(drawn: Array[Vector2i], stood: Array[Vector2i], keeper: NpcKeeper, told: String) -> void:
	assert_eq(stood.size(), drawn.size(), told)
	for at: int in drawn.size():
		if not keeper.cells_taken().has(drawn[at]):
			assert_eq(stood[at], drawn[at], "%s stay" % told)
		assert_false(keeper.cells_taken().has(stood[at]), "%s are under nobody" % told)


# The box, which none of the walks' seeds happens to tell; and what the host lays round one person: the boatman's
# parts as he is stood, a favour's things once it is asked.
func test_solo_what_is_laid_does_not_follow_who_steps_aside() -> void:
	var shell: GameShell = rig.shell()
	await rig.go_to(shell, 3)
	var keeper := NpcKeeper.of(shell.session)
	var built: IslandLayout = shell.travel.island.built
	var run_seed: int = shell.travel.run_seed()
	var place: Vector2i = keeper.cell_drawn(RAMON)
	assert_ne(place, NpcPlacement.NO_CELL, "Ramón is on the first reef")
	# The box is of islands 4 and 6: here for once.
	keeper.locks.table = keeper.locks.table.duplicate() as DominoBoxTable
	keeper.locks.table.islands = PackedInt32Array([3])
	# Somewhere to step to that would move the box, had its dice asked for it.
	var rest: Array[Vector2i] = keeper.ways_take() + keeper.cells_drawn()
	rest = rest.filter(func(cell: Vector2i) -> bool: return cell != place)
	var spots := func(who: Vector2i) -> Array[Vector2i]:
		return DominoKeeper.spots(built, keeper.locks.table, hash(Vector2i(run_seed, 3)), rest + ([who] as Array[Vector2i]))
	var boxed: Array[Vector2i] = spots.call(place)
	var asides: Array[Vector2i] = NpcPlacement.free_cells(built, boxed).filter(func(cell: Vector2i) -> bool:
		return absf(Vector2(cell - place).length() - 12.0) < 2.0 and spots.call(cell) != boxed)
	assert_false(asides.is_empty())
	var aside: Vector2i = asides[0]
	# Each is laid with him aside, then as if he had never moved, then as if that were his place.
	var laid: Array[Dictionary] = []
	for stands: Array[Vector2i] in [[place, aside] as Array[Vector2i], [place, place] as Array[Vector2i], [aside, aside] as Array[Vector2i]]:
		for id: StringName in [RAMON, YOYO]:
			keeper._drawn[id] = stands[0]
			keeper._cells[id] = stands[1]
		laid.append(_laid_now(shell, keeper, stands[1]))
	for what: String in laid[0]:
		assert_false((laid[0][what] as Array).is_empty(), what)
		assert_eq(laid[0][what], laid[1][what], "%s: where they would lie had he not stepped aside" % what)
		assert_ne(laid[0][what], laid[2][what], "%s: or this tells nothing" % what)


# Lays the box and its clue, the boatman's parts and Ramón's traps again, each of the two on `cell`, and says where.
func _laid_now(shell: GameShell, keeper: NpcKeeper, cell: Vector2i) -> Dictionary[String, Array]:
	var found: Dictionary[String, Array] = {}
	for stood: Node in [keeper.locks.box(), keeper.locks.clue()]:
		if stood != null:
			stood.free()
	keeper.locks._place()
	found["the box and its clue"] = keeper.locks.cells_stood()
	var before: int = _lying(shell).size()
	keeper.boatmen.npc_placed(YOYO, 3, cell)
	found["the boatman's parts"] = _lying(shell).slice(before)
	keeper.favour_lays._laid.clear()
	keeper.favour_lays.npc_placed(RAMON, 3, cell)
	var traps: int = _lying(shell).size()
	keeper.favour_lays.lay(RAMON)
	found["the traps"] = _lying(shell).slice(traps)
	for node: Node in shell.session.pickups.get_children().slice(before):
		node.free()
	return found


# The cells of the pick-ups on the ground, in the order they were laid.
func _lying(shell: GameShell) -> Array[Vector2i]:
	return RouteFinds.lying_cells(shell.session)


# A camp in the trees pitched its pile on the songbook, which then lay under the heap.
func test_solo_a_camp_keeps_off_a_page() -> void:
	SetPieceSites.pin(COAST_CAMP, true)
	var shell: GameShell = rig.shell()
	await rig.go_to(shell, 2)
	var keeper := NpcKeeper.of(shell.session)
	var camp := keeper.balseros.camp_of(CAMP)
	for under: Vector2 in [camp.pile, camp.spots[0]]:
		var page: Vector2i = CreatureNav.cell_of(under)
		keeper._pages = [page]
		keeper.balseros.island_ready()
		var again := keeper.balseros.camp_of(CAMP)
		assert_eq(again.spots.size(), camp.spots.size(), "there is room for everybody all the same")
		for spot: Vector2 in Array(again.spots) + [again.pile]:
			assert_ne(CreatureNav.cell_of(spot), page, "nobody and nothing of a camp is on it")


# Everything a hand reaches for now, as the player's own press lists it.
func _things(shell: GameShell) -> Array[Interactable]:
	var found: Array[Interactable] = []
	for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
		if shell.is_ancestor_of(node) and not node.is_queued_for_deletion():
			found.append(node as Interactable)
	return found


# F17: they shout "¡Eh, familia! ¡Pa'cá!", and E beside them was the bench, the palm, the post.
func test_solo_the_camp_that_calls_you_talks_to_you() -> void:
	SetPieceSites.pin(COAST_CAMP, true)
	var shell: GameShell = rig.shell()
	var lone: PlayerBody = shell.session.body(1)
	await rig.go_to(shell, 2)
	assert_eq(shell.session.peer_ids().size(), 1, "exactly one player")
	var camp := NpcKeeper.of(shell.session).body_of(CAMP)
	assert_not_null(camp)
	var built: IslandLayout = shell.travel.island.built
	var asked: int = 0
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var at: Vector2 = camp.global_position + Vector2(dx, dy) * TILE
			if (dx == 0 and dy == 0) or not IslandLayout.WALKABLE.has(built.terrain.terrain_at(CreatureNav.cell_of(at))):
				continue
			asked += 1
			lone.global_position = at
			assert_same(InteractionPicker.pick(at, _things(shell), lone), camp.interactable, "from %s of them" % Vector2i(dx, dy))
	assert_gt(asked, 4)


# F6: the first person of the game stood right behind a palm's trunk.
func test_solo_the_first_person_of_the_game_is_seen() -> void:
	NpcPlacement.pin(&"senora_del_cayo", true)
	for run_seed: int in [7101, 1]:
		var shell: GameShell = rig.shell(run_seed)
		await wait_process_frames(2)
		var met: Array[PeopleSpots.Spot] = PeopleSpots.of(shell).filter(func(spot: PeopleSpots.Spot) -> bool: return spot.who == "senora_del_cayo")
		assert_eq(met.size(), 1)
		for spot: PeopleSpots.Spot in met:
			assert_eq(spot.under_palms, 0.0, "%s" % spot)
			assert_eq(spot.beside.size(), 0, "%s" % spot)
			var palms: Array[Vector2i] = shell.travel.island.built.palms
			assert_lte(Vector2(spot.cell - palms[1]).length(), 5.0, "and still by her palm")


func test_solo_the_island_loaded_again_keeps_them_there() -> void:
	SetPieceSites.pin(COAST_CAMP, true)
	var shell: GameShell = rig.shell()
	await rig.go_to(shell, 2)
	var keeper := NpcKeeper.of(shell.session)
	var before: Array[Vector2i] = keeper.cells_taken()
	var camp := keeper.balseros.camp_of(CAMP)
	keeper._on_island_loaded(shell.travel.island)
	assert_eq(keeper.cells_taken(), before)
	assert_eq(keeper.balseros.camp_of(CAMP).pile, camp.pile)
	assert_eq(keeper.balseros.camp_of(CAMP).spots, camp.spots)
