extends GutTest
## el-menu-en-la-lancha with exactly 1 player, offline (crafting-inventory "A page among the roots"): the
## sunk tour boat lies among the mangrove's roots, and its menu was laid on the nearest dry sand, up to
## 46 tiles from it. The lone player now finds it by the boat; every other page lies where it did.

const CHAIN: StringName = &"mangrove_maze"
const MENU: StringName = &"menu_lancha"
const BOAT: StringName = &"lancha_turistica"
const LAND_S: float = 20.0

var rig: PeopleRig = PeopleRig.new(self, "test_el_menu_en_la_lancha_solo")


func before_each() -> void:
	rig.before()


func after_each() -> void:
	ChainVariants.unpin_all()
	Journey.use(null)
	rig.after()


func test_solo_reads_the_menu_by_the_boat() -> void:
	ChainVariants.pin(CHAIN, &"")
	var journey := (load(Journey.PATH) as JourneyData).duplicate() as JourneyData
	journey.islands = [&"sandbar", CHAIN, &"reef_traps"] as Array[StringName]
	journey.island_miles = PackedInt32Array([0, 35, 50])
	journey.act_starts = PackedInt32Array([1])
	journey.stops = [] as Array[JourneyStopData]
	Journey.use(journey)
	var shell := rig.shell(3)
	shell.travel.travel(CHAIN)
	await wait_until(func() -> bool: return shell.travel.history.current_id() == CHAIN and is_instance_valid(shell.island) and shell.island.layout.id == StringName("%s_2" % CHAIN), LAND_S)
	await wait_process_frames(2)
	var found: WorldItem = null
	for node: Node in shell.session.pickups.get_children():
		var item := node as WorldItem
		if item != null and item.item_id == MENU:
			found = item
	assert_not_null(found, "the menu lies on the cay")
	if found == null:
		return
	var off: Vector2i = (CreatureNav.cell_of(found.position) - shell.island.built.poi_cells[BOAT]).abs()
	assert_lte(maxi(off.x, off.y), FoundPages.NEAR_TILES, "by the boat it was on")
	var body := shell.session.body(1)
	body.player_input.enabled = false
	body.global_position = found.global_position
	found.interactable.use(body)
	assert_eq(body.inventory.count_id(MENU), 1, "and it is picked up there")


func test_a_page_with_dry_ground_beside_its_point_lies_where_it_did() -> void:
	var catalog: ContentCatalog = GameState.content
	for id: StringName in [CHAIN, &"reef_traps", &"lighthouse_caridad"]:
		var chain := catalog.get_entry(&"chains", id) as ChainData
		for run_seed: int in range(1, 6):
			var island := IslandSource.reef_island(chain, 4, run_seed, catalog)
			var built := IslandLayout.build(island.layout)
			for page: FoundPage in FoundPageTable.standard().pages:
				var anchor: Vector2i = NpcPlacement.anchor_of(island.pois, page.poi_id)
				if anchor == NpcPlacement.NO_CELL or page.poi_id == BOAT:
					continue
				assert_eq(FoundPages.page_cell(built, anchor), NpcPlacement.cell_for(built, anchor), "%s seed %d: %s" % [id, run_seed, page.item_id])
			if island.pois.any(func(poi: Dictionary) -> bool: return poi["id"] == BOAT):
				var boat: Vector2i = NpcPlacement.anchor_of(island.pois, BOAT)
				var off: Vector2i = (FoundPages.page_cell(built, boat) - boat).abs()
				assert_lte(maxi(off.x, off.y), FoundPages.NEAR_TILES, "seed %d: the menu by the boat" % run_seed)
