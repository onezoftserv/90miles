extends GutTest
## los-mosquitos-del-manglar (creatures-ai "Mosquitoes over the mangrove's hammock"): the mosquitoes'
## second spawn rule raises one cloud at dusk over the mangrove key's hardwood hammock, on the hammock
## cell nearest the hammock POI's anchor, rolled from the mosquitoes' own dice, one cloud whatever the
## party and none while a fire burns. The first rule, over the brush of the sandbar, the coast cay and
## the reef, is as it was, and each rule matches only its own islands. The spot is checked on generated
## mangrove keys of both looks (the maze and the river mouth). The 1-player cases through the shell are
## in test_los_mosquitos_del_manglar_solo.gd.

const T := DataEnums.Terrain
const F := DataEnums.ChainFamily
const P := DataEnums.DayPhase
const CHAIN: StringName = &"mangrove_maze"
const HAMMOCK: StringName = &"hamaca_dura"
## The mangrove key's looks: the standard maze and the river mouth.
const LOOKS: Array[StringName] = [&"", &"rio"]
const INDEX: int = 3
const SEEDS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]

var catalog: ContentCatalog
var data: CreatureData
var chain: ChainData


func before_all() -> void:
	catalog = GameState.content
	data = catalog.get_entry(&"creatures", &"mosquitos") as CreatureData
	chain = catalog.get_entry(&"chains", CHAIN) as ChainData


func after_each() -> void:
	ChainVariants.unpin(CHAIN)


# A spawner reading `island`'s ground and POIs, with no session.
func _spawner_on(island: GeneratedIsland) -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	autofree(spawner)
	spawner.built = island.built
	spawner.pois.assign(island.pois)
	spawner._pois_read = true
	return spawner


# A spawner on an island of `family`, with nothing else.
func _spawner_of(family: DataEnums.ChainFamily) -> CreatureSpawner:
	var spawner := CreatureSpawner.new()
	autofree(spawner)
	spawner.layout = IslandLayoutData.new()
	spawner.layout.chain_family = family
	return spawner


static func _anchor_of(island: GeneratedIsland, poi_id: StringName) -> Vector2i:
	for poi: Dictionary in island.pois:
		if poi.get("id", &"") == poi_id:
			return poi["anchor"]
	return Vector2i(-1, -1)


func test_a_second_rule_raises_one_cloud_over_the_hammock_at_dusk() -> void:
	assert_eq(data.spawn_rules.size(), 2, "the brush rule and the hammock's")
	var rule: CreatureSpawnRuleData = data.spawn_rules[1]
	assert_eq(rule.context, DataEnums.SceneContext.ISLAND)
	assert_eq(rule.chain_families, [F.MANGROVE] as Array[DataEnums.ChainFamily], "the mangrove key only")
	assert_eq(rule.phases, [P.DUSK] as Array[DataEnums.DayPhase], "at dusk")
	assert_eq(rule.terrain, [T.HAMMOCK] as Array[DataEnums.Terrain], "on the hardwood hammock")
	assert_eq(rule.poi_ids, [HAMMOCK] as Array[StringName], "by the hammock POI")
	assert_eq(rule.count, Vector2i(1, 1), "one cloud")
	assert_eq(rule.chance, 1.0, "every dusk")
	assert_false(rule.hostile)
	assert_true(rule.own_dice, "rolled from the mosquitoes' own dice")
	assert_true(rule.island_indices.is_empty() and rule.chain_ids.is_empty(), "at any index, either look")
	assert_eq(rule.anchor, CreatureSpawnRuleData.Anchor.NONE)


func test_the_brush_rule_is_as_it_was() -> void:
	var rule: CreatureSpawnRuleData = data.spawn_rules[0]
	assert_eq(rule.chain_families, [F.SANDBAR, F.COAST, F.REEF] as Array[DataEnums.ChainFamily])
	assert_eq(rule.phases, [P.DUSK] as Array[DataEnums.DayPhase])
	assert_eq(rule.terrain, [T.SCRUB] as Array[DataEnums.Terrain], "over the brush")
	assert_true(rule.poi_ids.is_empty())
	assert_eq(rule.count, Vector2i(1, 2))
	assert_eq(rule.chance, 1.0)
	assert_false(rule.hostile)
	assert_false(rule.own_dice, "the island's shared dice, as before")
	assert_eq(data.area_radius_tiles, 3.0, "the same cloud: radius")
	assert_eq(data.aura_effects.size(), 2, "energy and Ánimo")
	assert_eq(data.despawn_phases, [P.NIGHT] as Array[DataEnums.DayPhase], "gone at night")


func test_each_rule_matches_only_its_own_islands() -> void:
	var brush: CreatureSpawnRuleData = data.spawn_rules[0]
	var hammock: CreatureSpawnRuleData = data.spawn_rules[1]
	for family: int in F.values():
		var spawner := _spawner_of(family as DataEnums.ChainFamily)
		var name: String = F.keys()[family]
		assert_eq(spawner._matches(hammock, P.DUSK), family == F.MANGROVE, "%s: the hammock's cloud" % name)
		assert_eq(spawner._matches(brush, P.DUSK), family in [F.SANDBAR, F.COAST, F.REEF], "%s: the brush's cloud" % name)
		for phase: int in [P.DAWN, P.DAY, P.NIGHT]:
			assert_false(spawner._matches(hammock, phase), "%s: the hammock's cloud only at dusk" % name)


func test_one_cloud_for_any_party_and_none_while_a_fire_burns() -> void:
	var rule: CreatureSpawnRuleData = data.spawn_rules[1]
	var spawner := _spawner_of(F.MANGROVE)
	for party: int in [1, 2, 3, 4]:
		spawner.party_size = party
		assert_eq(spawner._count(data, rule, 1), 1, "one cloud for a party of %d" % party)
	var rig := CreatureRig.make(self)
	rig.fire(Vector2i(2, 2))
	for party: int in [1, 4]:
		spawner.party_size = party
		assert_eq(spawner._count(data, rule, 1), 0, "a fire burning at dusk: no cloud for a party of %d" % party)


func test_the_cloud_stands_on_the_hammock_by_its_anchor_on_both_looks() -> void:
	var rule: CreatureSpawnRuleData = data.spawn_rules[1]
	var radius: float = data.area_radius_tiles
	for look: StringName in LOOKS:
		ChainVariants.pin(CHAIN, look)
		var shares: PackedStringArray = []
		for seed_value: int in SEEDS:
			var island: GeneratedIsland = IslandSource.generated_island(chain, INDEX, seed_value, catalog)
			var tag: String = "%s seed %d" % ["river mouth" if look == &"rio" else "maze", seed_value]
			assert_eq(ChainVariants.variant_id(island.layout), look, "%s: the look pinned" % tag)
			var anchor: Vector2i = _anchor_of(island, HAMMOCK)
			assert_ne(anchor, Vector2i(-1, -1), "%s: the hammock stands" % tag)
			if anchor.x < 0:
				continue
			var spots: Array[Vector2] = _spawner_on(island).poi_spots(rule, 1)
			assert_eq(spots.size(), 1, "%s: one spot" % tag)
			if spots.is_empty():
				continue
			var cell: Vector2i = CreatureNav.cell_of(spots[0])
			assert_eq(cell, anchor, "%s: on the hammock's anchor" % tag)
			assert_eq(island.built.terrain.terrain_at(cell), T.HAMMOCK, "%s: on hardwood ground" % tag)
			# How much of the hammock the cloud covers.
			var hammock: int = 0
			var under: int = 0
			for y: int in island.built.size.y:
				for x: int in island.built.size.x:
					var at := Vector2i(x, y)
					if island.built.terrain.terrain_at(at) != T.HAMMOCK:
						continue
					hammock += 1
					if Vector2(at - anchor).length() <= radius:
						under += 1
			shares.append("%d/%d" % [under, hammock])
		gut.p("%s: hammock cells under the cloud %s" % ["river mouth" if look == &"rio" else "maze", ", ".join(shares)])
