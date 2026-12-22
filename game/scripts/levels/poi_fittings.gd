class_name PoiFittings
extends RefCounted
## el-faro (island-generation "POI fittings"): the services an island's standing POIs offer, stood on
## their cells when the island is furnished, on every peer, in the order of the POI ids and under the
## same names, so a host's message finds the same node on a client. What a POI gets is read from its
## data, never its id: a POI whose water is drawn (PoiData.is_drawn_water: seconds per cup, or la-cantera
## a capacity on a standing POI, or el-hotel any standing POI with water: the resort's pool) gets a Well;
## a POI with a vantage gets a Lookout; el-hoyo-azul: a POI that asks for dives with a prize (the blue
## hole) gets a HoleDive; el-apagon: a POI that names a generator (the resort's generator shed) gets a
## Generator; la-cama: a POI that names a bed (the family's house) gets a Bed; los-que-se-quedan: a POI that names a stay (the same house)
## gets a StayChair beside it; la-onda-corta: a POI that
## names a radio (the radio cave) gets a RadioSet; la-trocha-y-el-alicate: a POI that names what a tool pries
## out of it (the freighter's hull) gets a PrySpot. A standing POI that names none of these stands only as
## scenery (its decor look). Adding a well, a lookout, a dive, a generator, a bed or a radio to another
## chain is a data change.


## Stands the fittings of `built`'s standing POIs in `session`; the nodes added, in order.
## el-faro-apagado: a well whose POI id is in `broken_ids` (the island's chain variant lists it:
## ChainVariants.broken_poi_ids) starts broken. el-apagon: a generator rolls its apagón for the island
## number `journey_index` (1-based, SandbarIsland's) of the run. la-luz-de-caridad: a generator whose data
## names a chain variant stands only when the island is it (`variant_id`, ChainVariants.variant_id).
static func furnish(session: CoopSession, built: IslandLayout, catalog: ContentCatalog = null, broken_ids: Array[StringName] = [], journey_index: int = 1, variant_id: StringName = &"") -> Array[Node]:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	var placed: Array[Node] = []
	var ids: Array[String] = []
	for poi_id: StringName in built.poi_cells:
		ids.append(String(poi_id))
	ids.sort()
	for id: String in ids:
		var poi := content.get_entry(&"pois", StringName(id)) as PoiData
		if poi == null:
			continue
		var at: Vector2 = IslandLayout.cell_center(built.poi_cells[StringName(id)])
		# cada-cayo-suena: what the place sounds like by itself. No fitting: it offers nothing.
		if poi.stands and poi.voice != null:
			var speaker := PlaceSpeaker.make(poi.voice)
			speaker.name = PlaceSpeaker.NODE_NAME + id
			speaker.position = at
			session.add_child(speaker)
		if is_well(poi):
			var well := Well.new()
			well.name = Well.NAME_PREFIX + id
			well.position = at
			session.add_child(well)
			well.setup(session, poi, broken_ids.has(StringName(id)))
			placed.append(well)
		if poi.vantage != PoiData.Vantage.NONE:
			var lookout := Lookout.new()
			lookout.name = Lookout.NAME_PREFIX + id
			lookout.position = at
			session.add_child(lookout)
			lookout.setup(session, poi)
			placed.append(lookout)
		if HoleDive.is_dive(poi):
			var dive := HoleDive.new()
			dive.name = HoleDive.NAME_PREFIX + id
			dive.position = at
			session.add_child(dive)
			# la-sala-de-maquinas: aboard a ship, at the spot the POI names (her engine room).
			var under: Vector2i = _spot_cell(content, built, StringName(id), poi.dive_spot) if not poi.dive_spot.is_empty() else HoleDive.NO_CELL
			dive.setup(session, poi, built, built.poi_cells[StringName(id)], under)
			placed.append(dive)
		if poi.generator != null and (poi.generator.variant_id.is_empty() or poi.generator.variant_id == variant_id):
			var generator := Generator.new()
			generator.name = Generator.NAME_PREFIX + id
			# el-farol-del-carguero: aboard a ship, on the spot its data names (the captain's cabin).
			generator.position = IslandLayout.cell_center(_spot_cell(content, built, StringName(id), poi.generator.spot))
			session.add_child(generator)
			generator.setup(session, poi, built, journey_index)
			placed.append(generator)
		# la-cama (island-generation "A bed in a house"): a POI that names a bed (the family's house).
		if poi.bed != null:
			var bed := Bed.new()
			bed.name = Bed.NAME_PREFIX + id
			bed.position = at
			session.add_child(bed)
			bed.setup(session, poi)
			placed.append(bed)
		# los-que-se-quedan (island-generation "The chair on the family's porch"): a POI that names a stay.
		if poi.stay != null:
			var chair := StayChair.new()
			chair.name = StayChair.NAME_PREFIX + id
			chair.position = IslandLayout.cell_center(StayChair.cell_for(poi.stay, built, built.poi_cells[StringName(id)]))
			session.add_child(chair)
			chair.setup(session, poi)
			placed.append(chair)
		# la-onda-corta (island-generation "El Loco's radio"): a POI that names a radio (the radio cave).
		if poi.radio != null:
			var radio := RadioSet.new()
			radio.name = RadioSet.NAME_PREFIX + id
			radio.position = at
			session.add_child(radio)
			radio.setup(session, poi)
			placed.append(radio)
		# la-trocha-y-el-alicate (island-generation "Nails pried from the freighter"): a POI that names
		# what a tool pries out of it (the freighter hull's nailed plates).
		if poi.pry != null:
			var pry := PrySpot.new()
			pry.name = PrySpot.NAME_PREFIX + id
			pry.position = IslandLayout.cell_center(_spot_cell(content, built, StringName(id), poi.pry.spot))
			session.add_child(pry)
			pry.setup(session, poi)
			placed.append(pry)
	return placed


## Whether `poi` stands a well: its water is drawn at it (the lighthouse well, endless; la-cantera: the
## quarry's pit, its capacity), not laid as a pick-up.
static func is_well(poi: PoiData) -> bool:
	return poi != null and poi.is_drawn_water()


# el-casco-por-dentro: the cell of the spot `spot` on the ship of `built`'s chain, whose POI is `poi_id`;
# the POI's own cell with no spot named, no ship, or no such spot.
static func _spot_cell(content: ContentCatalog, built: IslandLayout, poi_id: StringName, spot: StringName) -> Vector2i:
	var anchor: Vector2i = built.poi_cells[poi_id]
	if spot.is_empty() or not content.has_entry(&"chains", built.chain_id()):
		return anchor
	var chain := content.get_entry(&"chains", built.chain_id()) as ChainData
	if chain == null or chain.hull == null or chain.signature_poi_id != poi_id:
		return anchor
	var cell: Vector2i = chain.hull.spot_on(spot, anchor)
	return cell if cell != HullPlanData.NO_CELL else anchor
