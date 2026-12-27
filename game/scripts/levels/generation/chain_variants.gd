class_name ChainVariants
extends RefCounted
## el-faro-apagado (island-generation "Chain variants", "Every peer reads the same variant"): which
## variant of its chain a generated island is. The draw is made once the island is generated and
## dressed (IslandSource.reef_island), from the run seed, the island's index and the chain id, on dice
## of its own (stage `variant`): a raffle that weighs the chain's `variant_weight` (the standard)
## against each variant's weight, walked in list order (Brogue's machine raffle). Run seed 0 always
## gives the standard. The variant goes on the layout's `variant_id` meta and in the island text's
## `variant` line (IslandLayoutWriter), so every peer reads the same one; the island keeps its chain
## id, so everything that reads the chain (the journey, the history, creature posts, spawn rules,
## the shelter art, found pages, route finds) sees the same island. Only these read the variant: the
## island's names (IslandLayoutWriter.dress), the NPCs who stay away (NpcKeeper), the fittings that
## start broken (PoiFittings), the landing line (VariantWatch) and the run bot.
## la-cantera (island-generation "A chain variant's own generation"): a variant may name its own
## signature POI; IslandSource.reef_island then draws the variant first and hands it to the generator,
## which places it in place of the chain's (`generating`, after the ramp stage and the shape). The draw
## reads nothing the generator makes, so it is the same draw either way; a standard island, and a
## variant with no signature, are generated exactly as before. el-hotel (island-generation "A chain
## variant's own POIs and routes"): a variant may also add POIs and route rows of its own and name its
## islands' route count (the resort's pool, generator shed, almendrón and board); the route hints and
## the finds an island lays itself read the variant's rows too (`route_rows`).

## The layout meta holding the variant's id; absent on a standard island.
const META: StringName = &"variant_id"
## The dice stage of the draw (IslandSeeds.rng_for).
const STAGE: StringName = &"variant"
## Where the session keeps its island keeper, and what the keeper and its island call the island and
## its layout (read by name, so the HUD that asks loads none of the run's scripts).
const TRAVEL_PATH: NodePath = ^"Travel"
const ISLAND_PROPERTY: StringName = &"island"
const LAYOUT_PROPERTY: StringName = &"layout"

## Tests: chain id (el-caserio: or handmade island id) -> the variant id every draw of it gives (&""
## the standard).
static var _pins: Dictionary[StringName, StringName] = {}
## el-caserio: the drawn-whole layouts made so far, by island, variant layout and variant (layout_as).
static var _drawn: Dictionary[String, IslandLayoutData] = {}


## The variant `chain`'s island draws at `index` for `run_seed`, or null for the standard. A weight
## of 0 or less is never drawn; with no weight at all the island is the standard. una-vez-por-viaje: a
## `once_per_run` variant an earlier stop of the run offers is not drawn again (the standard stands).
static func pick(chain: ChainData, index: int, run_seed: int) -> ChainVariantData:
	if chain == null:
		return null
	var drawn: ChainVariantData = _raffle(chain.id, chain.variants, chain.variant_weight, index, run_seed)
	if drawn == null or not drawn.once_per_run or _pins.has(chain.id):
		return drawn
	return null if _offered_before(chain, drawn, index, run_seed) else drawn


# una-vez-por-viaje: whether a stop of the run before `index` offers `chain` and its draw gives `variant`.
# The first such stop keeps it, so only the draws are read, never which way the party went.
static func _offered_before(chain: ChainData, variant: ChainVariantData, index: int, run_seed: int) -> bool:
	for at: int in range(1, mini(index, Journey.island_count() + 1)):
		if Journey.offers(at, run_seed).has(chain.id) and _raffle(chain.id, chain.variants, chain.variant_weight, at, run_seed) == variant:
			return true
	return false


## el-caserio (island-generation "A handmade island's variants"): the variant the handmade island
## `layout` draws at `index` for `run_seed`, or null for the standard: the chains' raffle on the same
## dice, seeded by the island's id (los-gemelos: by the island its variants belong to, so a copy of
## the sandbar under another id draws, and is pinned, as the sandbar).
static func pick_layout(layout: IslandLayoutData, index: int, run_seed: int) -> ChainVariantData:
	if layout == null:
		return null
	return _raffle(layout.variants_owner(), layout.variants, layout.variant_weight, index, run_seed)


## el-caserio: the layout the handmade island `layout` stands as at `index` for `run_seed`: itself for
## the standard and for a variant that is not drawn whole, else the variant's own layout drawn in its
## place (`layout_as`).
static func drawn_layout(layout: IslandLayoutData, index: int, run_seed: int) -> IslandLayoutData:
	return layout_as(layout, pick_layout(layout, index, run_seed))


## el-caserio: the variant `variant`'s layout standing as the handmade island `layout`: a copy of it
## with the island's id and the variant on its meta, made once per island and variant and kept (the
## dressing cache keys a layout by instance, and a worker thread dresses the copy it is handed), or
## `layout` itself when the variant is not drawn whole. The copy takes the island's place in the run
## as well as its id: its next island, family, off-graph and secret flags are the island's, and it
## lists no variants of its own. Main thread only.
static func layout_as(layout: IslandLayoutData, variant: ChainVariantData) -> IslandLayoutData:
	if layout == null or variant == null or variant.layout == null:
		return layout
	var key: String = "%d|%d|%s" % [layout.get_instance_id(), variant.layout.get_instance_id(), variant.id]
	var made: IslandLayoutData = _drawn.get(key) as IslandLayoutData
	if made == null:
		made = variant.layout.duplicate(false) as IslandLayoutData
		made.id = layout.id
		made.next_island = layout.next_island
		made.chain_family = layout.chain_family
		made.off_graph = layout.off_graph
		made.secret = layout.secret
		made.variants = [] as Array[ChainVariantData]
		made.set_meta(META, variant.id)
		_drawn[key] = made
	return made


# The raffle: `variants` against the standard's `standard_weight`, for the island or chain `owner_id`.
static func _raffle(owner_id: StringName, variants: Array[ChainVariantData], standard_weight: float, index: int, run_seed: int) -> ChainVariantData:
	if variants.is_empty():
		return null
	if _pins.has(owner_id):
		return _listed(variants, _pins[owner_id])
	if run_seed == 0:
		return null
	# Whole tickets, a weight's thousandths, drawn with an integer roll as the POI picks are: the
	# generation draws no float (IslandSeeds: the same numbers on every peer).
	var standard: int = tickets(standard_weight)
	var total: int = standard
	for listed: ChainVariantData in variants:
		if _drawable(listed):
			total += tickets(listed.weight)
	if total <= 0:
		return null
	var roll: int = IslandSeeds.rng_for(run_seed, index, owner_id, 0, STAGE).randi_range(0, total - 1)
	if roll < standard:
		return null
	roll -= standard
	for listed: ChainVariantData in variants:
		if not _drawable(listed):
			continue
		if roll < tickets(listed.weight):
			return listed
		roll -= tickets(listed.weight)
	return null


static func _listed(variants: Array[ChainVariantData], variant_id: StringName) -> ChainVariantData:
	if variant_id.is_empty():
		return null
	for listed: ChainVariantData in variants:
		if listed != null and listed.id == variant_id:
			return listed
	return null


## The raffle's tickets for `weight`: its thousandths, none for 0 or less.
static func tickets(weight: float) -> int:
	return maxi(0, roundi(weight * 1000.0))


## la-cantera: `chain` (already grown to its stage, before its shape family) as `variant`'s island is
## generated: a copy with the variant's signature POI and its walk bands over the chain's, or `chain`
## itself for the standard and for a variant that changes no generation. The copy keeps the chain's
## id, so seeds and names do not move (as IslandGrowth and IslandShapes copy it). el-hotel: the
## variant's own POIs join the guaranteed ones (once each, never the signature again), placed right
## after the signature and before the chain's, and raise both ends of the POI count by their number;
## its route rows follow the chain's in the table; its route count, when it names one, replaces the
## chain's. el-bote-amarrado: the chain's rows the variant names as absent are left out of the table
## (the family's boat on the hotel); nothing else is taken away. (The generator keeps each POI its own distance from the ones placed
## before it, and the check after keeps each the distance of the one placed first, so a variant's POI
## spaced no wider than the chain's first POIs goes before them and the two agree.) la-boya: the
## variant's generation overrides are set on the copy last, field by field (the buoy's painter, size,
## landing and bands).
static func generating(chain: ChainData, variant: ChainVariantData) -> ChainData:
	if chain == null or variant == null or not variant.changes_generation():
		return chain
	var made := chain.duplicate() as ChainData
	if not variant.signature_poi_id.is_empty():
		made.signature_poi_id = variant.signature_poi_id
	var bands: Dictionary[StringName, Vector2] = chain.poi_walk_s.duplicate()
	for poi: StringName in variant.poi_walk_s:
		bands[poi] = variant.poi_walk_s[poi]
	made.poi_walk_s = bands
	var guaranteed: Array[StringName] = []
	var added: int = 0
	for poi: StringName in variant.poi_ids:
		if poi.is_empty() or poi == made.signature_poi_id or guaranteed.has(poi) or chain.guaranteed_poi_ids.has(poi):
			continue
		guaranteed.append(poi)
		added += 1
	guaranteed.append_array(chain.guaranteed_poi_ids)
	made.guaranteed_poi_ids = guaranteed
	made.poi_count = chain.poi_count + Vector2i(added, added)
	# el-bote-amarrado: the chain's rows the variant leaves out go first (the family's boat on the hotel).
	var rows: Array[ChainRouteEntryData] = []
	for row: ChainRouteEntryData in chain.routes:
		if row == null or not variant.absent_route_ids.has(row.route_id):
			rows.append(row)
	for row: ChainRouteEntryData in variant.routes:
		if row != null:
			rows.append(row)
	made.routes = rows
	if variant.route_count.y > 0:
		made.route_count = variant.route_count
	# la-boya: the variant's overrides last, so they have the last word (the buoy's POI count). A value
	# that did not take (a typed array or dictionary of other element types) is reported, never kept
	# half-set; ContentValidator reports bad keys and types before a run gets here.
	for key: StringName in variant.generation_overrides:
		if ChainVariantData.KEPT_FIELDS.has(key):
			push_error("chain-variants: %s's variant %s may not override %s" % [chain.id, variant.id, key])
			continue
		var value: Variant = variant.generation_overrides[key]
		made.set(key, value)
		if made.get(key) != value:
			push_error("chain-variants: %s's variant %s could not set %s" % [chain.id, variant.id, key])
	return made


## `island`, as `chain`'s island `index` of `run_seed`, made the variant the draw gives: its layout
## takes the variant's meta and names, and its hash (also its art key) is taken again from its text.
## A standard island comes back untouched, its text and hash as they were.
static func apply(island: GeneratedIsland, chain: ChainData, index: int, run_seed: int, catalog: ContentCatalog) -> GeneratedIsland:
	if island == null or island.layout == null:
		return island
	var chosen: ChainVariantData = pick(chain, index, run_seed)
	if chosen == null:
		return island
	island.layout.set_meta(META, chosen.id)
	IslandLayoutWriter.dress(island.layout, catalog)
	island.island_hash = IslandLayoutWriter.digest(island.layout)
	island.layout.set_meta(IslandSource.ART_KEY_META, StringName(island.island_hash))
	island.report["variant"] = chosen.id
	return island


## The id of `layout`'s variant, or &"" on a standard island (el-caserio: a handmade island's too).
static func variant_id(layout: IslandLayoutData) -> StringName:
	if layout == null:
		return &""
	return StringName(layout.get_meta(META, &""))


## The variant `layout` is, from its chain in `catalog` (the game's by default), or null. el-caserio:
## a handmade island's variant from the island's own entry.
static func variant_of(layout: IslandLayoutData, catalog: ContentCatalog = null) -> ChainVariantData:
	var id: StringName = variant_id(layout)
	if id.is_empty():
		return null
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null:
		return null
	var source: StringName = IslandSource.source_id(layout)
	var chain := content.get_entry(&"chains", source) as ChainData
	if chain != null:
		return chain.variant(id)
	var handmade := content.get_entry(&"islands", source) as IslandLayoutData
	return handmade.variant(id) if handmade != null else null


## What each player says once on landing on `layout`'s island, in `locale`: its variant's line, or on a
## standard island its chain's (un-barco-a-la-vista) or its shape family's (cada-cayo-su-nombre); "" for none. A variant with no line says nothing,
## never the standard's: what that one speaks of may not be there.
static func landing_line(layout: IslandLayoutData, locale: String, catalog: ContentCatalog = null) -> String:
	if layout == null:
		return ""
	if not variant_id(layout).is_empty():
		var chosen: ChainVariantData = variant_of(layout, catalog)
		return chosen.landing_line(locale) if chosen != null else ""
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null:
		return ""
	var chain := content.get_entry(&"chains", IslandSource.source_id(layout)) as ChainData
	var line: String = chain.landing_line(locale) if chain != null else ""
	if not line.is_empty():
		return line
	var family: IslandShapeRow = IslandShapes.family_of(layout)
	return family.landing_line(locale) if family != null else ""


## a-su-hora: whether the landing line of `layout`'s island tells of a far place by a way written in its words.
static func landing_far(layout: IslandLayoutData, catalog: ContentCatalog = null) -> bool:
	if layout == null:
		return false
	if not variant_id(layout).is_empty():
		var chosen: ChainVariantData = variant_of(layout, catalog)
		return chosen != null and chosen.landing_line_far
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var chain := content.get_entry(&"chains", IslandSource.source_id(layout)) as ChainData if content != null else null
	return chain != null and chain.landing_line_far


## con-otros-ojos: the name the landing line of `layout`'s island goes by where its other ways are written
## (OtrosOjos): its island and variant, its island, or its shape family.
static func landing_key(layout: IslandLayoutData, catalog: ContentCatalog = null) -> StringName:
	var source: StringName = IslandSource.source_id(layout)
	if not variant_id(layout).is_empty():
		return StringName("llegada_%s_%s" % [source, variant_id(layout)])
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var chain := content.get_entry(&"chains", source) as ChainData if content != null else null
	var family: IslandShapeRow = IslandShapes.family_of(layout)
	if family != null and (chain == null or chain.landing_line("es").is_empty()):
		return StringName("llegada_%s" % family.id)
	return StringName("llegada_%s" % source)


## cada-cayo-su-nombre: the POI the landing line of `layout`'s island points at: its shape family's when
## the line is the family's and names one, else the island's signature POI.
static func landing_poi(layout: IslandLayoutData, catalog: ContentCatalog = null) -> StringName:
	var family: IslandShapeRow = IslandShapes.family_of(layout)
	if family != null and not family.landing_poi_id.is_empty() and landing_line(layout, "es", catalog) == family.landing_line("es"):
		return family.landing_poi_id
	return signature_poi(layout, catalog)


## el-parte-del-ciclon: the signature POI of `layout`'s island: its variant's own when it names one, else
## its chain's; &"" for a handmade island.
static func signature_poi(layout: IslandLayoutData, catalog: ContentCatalog = null) -> StringName:
	if layout == null:
		return &""
	var chosen: ChainVariantData = variant_of(layout, catalog)
	if chosen != null and not chosen.signature_poi_id.is_empty():
		return chosen.signature_poi_id
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var chain := content.get_entry(&"chains", IslandSource.source_id(layout)) as ChainData if content != null else null
	return chain.signature_poi_id if chain != null else &""


## The NPC ids that do not stand on `layout`'s island (none on a standard island).
static func absent_npc_ids(layout: IslandLayoutData, catalog: ContentCatalog = null) -> Array[StringName]:
	var ids: Array[StringName] = []
	var chosen: ChainVariantData = variant_of(layout, catalog)
	if chosen != null:
		ids.assign(chosen.absent_npc_ids)
	return ids


## The standing POI ids whose fitting starts broken on `layout`'s island (none on a standard island).
static func broken_poi_ids(layout: IslandLayoutData, catalog: ContentCatalog = null) -> Array[StringName]:
	var ids: Array[StringName] = []
	var chosen: ChainVariantData = variant_of(layout, catalog)
	if chosen != null:
		ids.assign(chosen.broken_poi_ids)
	return ids


## el-hotel: the route rows `layout`'s variant adds to its chain's table (none on a standard island).
static func route_rows(layout: IslandLayoutData, catalog: ContentCatalog = null) -> Array[ChainRouteEntryData]:
	var rows: Array[ChainRouteEntryData] = []
	var chosen: ChainVariantData = variant_of(layout, catalog)
	if chosen != null:
		for row: ChainRouteEntryData in chosen.routes:
			if row != null:
				rows.append(row)
	return rows


## The layout of the island `session` stands on, or null (read by name, as the map does).
static func layout_on(session: Node) -> IslandLayoutData:
	if session == null or not is_instance_valid(session):
		return null
	var travel: Node = session.get_node_or_null(TRAVEL_PATH)
	if travel == null:
		return null
	var island: Variant = travel.get(ISLAND_PROPERTY)
	if not is_instance_valid(island):
		return null
	return (island as Object).get(LAYOUT_PROPERTY) as IslandLayoutData


## Tests: every draw of chain `chain_id` (el-caserio: or of the handmade island of that id) gives
## variant `id` from now on (&"" the standard), whatever the seed; the island cache is cleared so no
## island drawn before is read again.
static func pin(chain_id: StringName, id: StringName) -> void:
	# los-gemelos: the test hook pins the crescent after every test; a pin that changes nothing keeps
	# the island cache (what was drawn under it is still what the pin gives).
	if _pins.has(chain_id) and _pins[chain_id] == id:
		return
	_pins[chain_id] = id
	IslandSource.clear_cache()


## Tests (el-hoyo-azul): `chain_id`'s draws are the run seed's again, every other pin held (a test of
## the reef's natural draws keeps the test hook's crescent on the sandbar).
static func unpin(chain_id: StringName) -> void:
	if not _pins.has(chain_id):
		return
	_pins.erase(chain_id)
	IslandSource.clear_cache()


## Tests: the draws are the run seed's again, and the island cache is cleared.
static func unpin_all() -> void:
	if _pins.is_empty():
		return
	_pins.clear()
	IslandSource.clear_cache()


## Tests: whether any chain is pinned.
static func pinned() -> bool:
	return not _pins.is_empty()


static func _drawable(listed: ChainVariantData) -> bool:
	return listed != null and not listed.id.is_empty() and tickets(listed.weight) > 0
