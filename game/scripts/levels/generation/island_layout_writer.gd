class_name IslandLayoutWriter
extends RefCounted
## island-generator design §2: turns a generated grid and its placements into an in-memory
## IslandLayoutData, writes any such layout as one canonical text (its SHA-256 is the island
## hash) and parses that text back, refusing anything the writer would not have written.
## parajes-del-arrecife: a generated island dressed with parajes (ParajeDresser.generated) also
## writes what the dressing stood (tide pools, decor, signs, creatures and the shelter's shade) in
## lines of its own after the rest; an island as generated has none, so its text stays as it was.
## el-faro: a placed POI whose data says it stands keeps its anchor in a `poi` line (none on an island
## without one, so every reef keeps its hash).
## el-faro-apagado: a chain variant's island names it in a `variant` line after `chain` (ChainVariants);
## a standard island has none, so its text and hash stay as they were.

const T := DataEnums.Terrain
const LEGEND: String = "legend"
const TERRAIN_GLYPHS: Dictionary[int, String] = {
	T.DEEP: "~", T.SHALLOWS: "-", T.BEACH: ".", T.ROCK: "^", T.SCRUB: ",",
}
## el-manglar: ground only some chains paint, listed in an island's text only when the island has it,
## so every reef keeps its text and hash. la-piedra: the cliff tops. el-ciclon: the storm key's dune
## (a reef's dressing paints dune with a glyph of its own, DRESSED_TERRAIN). la-boya: the buoy's deck.
## la-desembocadura: the river mouth's brackish river (a dressed reef, whose dresser may write "(", never
## has brackish water). el-casco-por-dentro: the freighter's sound deck, rotten plates and bulkheads (the
## dresser never touches her island).
const EXTRA_TERRAIN_GLYPHS: Dictionary[int, String] = {T.MANGROVE: ";", T.HAMMOCK: ":", T.CLIFF: "|", T.DUNE: ")", T.STEEL_DECK: "_", T.BRACKISH: "(", T.WRECK_INTERIOR: "[", T.ROTTEN_DECK: "<", T.BULKHEAD: "]"}
const LANDING_GLYPHS: String = "1234"
const RAFT_GLYPH: String = "B"
const PALM_GLYPH: String = "P"
## la-tabla: the island's workbench (a starter POI with the WORKBENCH feature: the rental shack's bench).
const BENCH_GLYPH: String = "="
## One glyph per distinct (terrain, shaded, item, units, respawn, group, scaling), in this order.
const POOL: String = "abcdefghijklmnopqrstuvwxyzACDEFGHIJKLMNOQRSTUVWXYZ056789!#$%&*+?@"
const MAX_CELLS: int = 128
## Metadata the layout carries for the text: its chain and the POI whose palms these are.
const CHAIN_META: StringName = &"chain_id"
const CLIMB_META: StringName = &"climb_poi"
const CLIMB_HOLD_S: float = 2.0
## parajes-del-arrecife: ground a dressing may paint that the generator never does.
const DRESSED_TERRAIN: Array[int] = [T.DUNE]


## The full alphabet: every glyph the writer may put in a row (parajes-del-arrecife: the glyphs a
## dressing adds included).
static func alphabet() -> String:
	var glyphs: String = ""
	for glyph: String in TERRAIN_GLYPHS.values():
		glyphs += glyph
	for glyph: String in EXTRA_TERRAIN_GLYPHS.values():
		if not ParajeDresser.ALPHABET.contains(glyph):
			glyphs += glyph
	return glyphs + LANDING_GLYPHS + RAFT_GLYPH + PALM_GLYPH + BENCH_GLYPH + POOL + ParajeDresser.ALPHABET


## The layout of a placed island: id `<chain id>_<index>`, names from the chain, no next island.
static func emit(chain: ChainData, index: int, placer: PoiPlacer, catalog: ContentCatalog) -> IslandLayoutData:
	var grid: IslandGrid = placer.grid
	var marks: Dictionary[int, String] = {}
	for k: int in placer.landing.size():
		marks[grid.index_of(placer.landing[k])] = LANDING_GLYPHS[k]
	if placer.raft_site.x >= 0:
		marks[grid.index_of(placer.raft_site)] = RAFT_GLYPH
	for cell: Vector2i in placer.palms:
		marks[grid.index_of(cell)] = PALM_GLYPH
	# la-tabla: the bench of a starter POI with a workbench (the rental shack), on its anchor.
	var bench: Vector2i = placer.workbench()
	if bench.x >= 0:
		marks[grid.index_of(bench)] = BENCH_GLYPH
	var shade: Dictionary[int, bool] = {}
	for cell: Vector2i in placer.shaded:
		shade[grid.index_of(cell)] = true
	var items: Dictionary[int, Dictionary] = {}
	for pickup: Dictionary in placer.pickups:
		items[grid.index_of(pickup["cell"])] = pickup
	var layout := IslandLayoutData.new()
	var glyph_of: Dictionary[String, String] = {}
	var glyph_terrain: Dictionary[String, DataEnums.Terrain] = {}
	for terrain_id: int in TERRAIN_GLYPHS:
		glyph_terrain[TERRAIN_GLYPHS[terrain_id]] = terrain_id as DataEnums.Terrain
	# la-boya: the landing and the raft's site stand on the chain's landing ground (beach on every island
	# but the buoy, whose text alone changes); palms stand on sand everywhere.
	for glyph: String in LANDING_GLYPHS + RAFT_GLYPH:
		glyph_terrain[glyph] = chain.landing_terrain
	glyph_terrain[PALM_GLYPH] = T.BEACH
	# The bench glyph stands for its one cell, so it carries that cell's ground.
	if bench.x >= 0:
		glyph_terrain[BENCH_GLYPH] = placer.terrain[grid.index_of(bench)] as DataEnums.Terrain
	# las-noventa-millas: a placed POI with a sign (the piling's board) puts it on its anchor: a glyph
	# of its own from the pool, taken before the rows so no other glyph moves, standing for the
	# anchor's ground. None on an island without one, whose text (and hash) stays as it was.
	var signs: Array[IslandSignData] = []
	for placed: Dictionary in placer.pois:
		var signed := catalog.get_entry(&"pois", placed["id"]) as PoiData
		var at: int = grid.index_of(placed["anchor"])
		if signed == null or signed.sign_es.is_empty() or marks.has(at):
			continue
		var sign_glyph: String = POOL[glyph_of.size()]
		glyph_of["sign|%s" % placed["id"]] = sign_glyph
		glyph_terrain[sign_glyph] = placer.terrain[at] as DataEnums.Terrain
		marks[at] = sign_glyph
		var sign_data := IslandSignData.new()
		sign_data.glyph = sign_glyph
		sign_data.text_es = signed.sign_es
		sign_data.text_en = signed.sign_en
		sign_data.look = signed.sign_look
		# el-fallo: the sign knows its POI, so the host can land the POI's read effects on its reader.
		sign_data.poi_id = signed.id
		signs.append(sign_data)
	# el-casco-por-dentro: what is written on the island's ship, a glyph each, after the POIs' signs.
	for written: Dictionary in placer.hull_signs:
		var at: int = grid.index_of(written["cell"])
		if marks.has(at):
			continue
		var glyph: String = POOL[glyph_of.size()]
		glyph_of["scrawl|%d" % at] = glyph
		glyph_terrain[glyph] = placer.terrain[at] as DataEnums.Terrain
		marks[at] = glyph
		var scrawl := (written["sign"] as IslandSignData).duplicate() as IslandSignData
		scrawl.glyph = glyph
		signs.append(scrawl)
	var shade_glyphs: String = ""
	var pickups: Array[IslandGlyphData] = []
	var rows := PackedStringArray()
	for y: int in grid.height:
		var row: String = ""
		for x: int in grid.width:
			var i: int = y * grid.width + x
			if marks.has(i):
				row += marks[i]
				continue
			if not shade.has(i) and not items.has(i):
				var plain: String = TERRAIN_GLYPHS.get(placer.terrain[i], "")
				if plain.is_empty():
					plain = EXTRA_TERRAIN_GLYPHS[placer.terrain[i]]
					glyph_terrain[plain] = placer.terrain[i] as DataEnums.Terrain
				row += plain
				continue
			var pickup: Dictionary = items.get(i, {})
			var key: String = "%d|%d|%s|%d|%d|%s|%.4f" % [
				placer.terrain[i], 1 if shade.has(i) else 0, pickup.get("item_id", &""), pickup.get("count", 0),
				pickup.get("respawn", 0), pickup.get("group", &""), pickup.get("scaling", 1.0),
			]
			if not glyph_of.has(key):
				var glyph: String = POOL[glyph_of.size()]
				glyph_of[key] = glyph
				glyph_terrain[glyph] = placer.terrain[i] as DataEnums.Terrain
				if shade.has(i):
					shade_glyphs += glyph
				if not pickup.is_empty():
					var entry := IslandGlyphData.new()
					entry.glyph = glyph
					entry.item_id = pickup["item_id"]
					entry.count = pickup["count"]
					entry.respawn = pickup["respawn"]
					entry.group = pickup["group"]
					entry.party_scaling_per_extra_player = pickup["scaling"]
					pickups.append(entry)
			row += glyph_of[key]
		rows.append(row)
	# la-tabla: the bench stands in its shack's shade, so its glyph is a shade glyph too.
	if bench.x >= 0 and shade.has(grid.index_of(bench)):
		shade_glyphs += BENCH_GLYPH
	layout.id = StringName("%s_%d" % [chain.id, index])
	layout.rows = rows
	layout.terrain_glyphs = glyph_terrain
	layout.shade_glyphs = shade_glyphs
	layout.palm_glyph = PALM_GLYPH if not placer.palms.is_empty() else ""
	layout.coconut_total = placer.coconuts
	layout.solo_spawn_glyph = LANDING_GLYPHS[0]
	layout.coop_spawn_glyphs = LANDING_GLYPHS.substr(0, placer.landing.size())
	layout.raft_site_glyph = RAFT_GLYPH if placer.raft_site.x >= 0 else ""
	layout.workbench_glyph = BENCH_GLYPH if bench.x >= 0 else ""
	layout.route_ids = placer.routes.duplicate()
	# la-red-fantasma: where each rolled route's starter POI went.
	for route_id: StringName in placer.starters:
		layout.route_starts[route_id] = placer.starters[route_id]["anchor"]
		layout.route_start_pois[route_id] = placer.starters[route_id]["id"]
	# el-faro: where each placed POI that stands is (the keeper's house, the lighthouse, the well);
	# la-balsa-encalla: or is drawn (the rafts run aground).
	for placed: Dictionary in placer.pois:
		var poi := catalog.get_entry(&"pois", placed["id"]) as PoiData
		if poi != null and (poi.stands or poi.drawn):
			layout.poi_cells[placed["id"]] = placed["anchor"]
	layout.pickups = pickups
	layout.signs = signs
	layout.chain_family = chain.family
	layout.set_meta(CHAIN_META, chain.id)
	layout.set_meta(CLIMB_META, placer.climb_poi)
	dress(layout, catalog)
	return layout


## Names, lore and the climb, all read from the chain and the palms' POI; el-faro-apagado: a variant's
## own names and lore where it has them. False when the chain, the variant or the climb's POI is not
## in `catalog` (a text naming them does not read).
static func dress(layout: IslandLayoutData, catalog: ContentCatalog) -> bool:
	var chain := catalog.get_entry(&"chains", layout.get_meta(CHAIN_META, &"")) as ChainData
	if chain == null:
		return false
	layout.name_es = chain.name_es
	layout.name_en = chain.name_en
	layout.description_es = chain.description_es
	layout.description_en = chain.description_en
	var variant_id: StringName = ChainVariants.variant_id(layout)
	if not variant_id.is_empty():
		var chosen: ChainVariantData = chain.variant(variant_id)
		if chosen == null:
			return false
		if not chosen.name_es.is_empty():
			layout.name_es = chosen.name_es
		if not chosen.name_en.is_empty():
			layout.name_en = chosen.name_en
		if not chosen.description_es.is_empty():
			layout.description_es = chosen.description_es
		if not chosen.description_en.is_empty():
			layout.description_en = chosen.description_en
	# el-cofre-del-capitan: a ship's set pieces stand at the plan's spots, so where her POI lies says
	# where they are and the island's text needs no line for them.
	layout.set_piece_cells = {}
	if chain.hull != null and layout.poi_cells.has(chain.signature_poi_id):
		layout.set_piece_cells = chain.hull.set_piece_cells(layout.poi_cells[chain.signature_poi_id])
	layout.next_island = &""
	layout.climb_hold_s = CLIMB_HOLD_S
	var climb_id: StringName = layout.get_meta(CLIMB_META, &"")
	if not climb_id.is_empty():
		var poi := catalog.get_entry(&"pois", climb_id) as PoiData
		if poi == null:
			return false
		layout.climb_effects = poi.harvest_effects
	return true


## The canonical text: the rows, then the legend and every marker field in a fixed order.
static func write(layout: IslandLayoutData) -> String:
	var lines := PackedStringArray(layout.rows)
	lines.append(LEGEND)
	var glyphs: Array[String] = []
	glyphs.assign(layout.terrain_glyphs.keys())
	glyphs.sort()
	for glyph: String in glyphs:
		lines.append("terrain %s %d" % [glyph, layout.terrain_glyphs[glyph]])
	lines.append("shade %s" % layout.shade_glyphs)
	lines.append("palm %s" % layout.palm_glyph)
	lines.append("coconuts %d" % layout.coconut_total)
	lines.append("climb %s" % layout.get_meta(CLIMB_META, &""))
	lines.append("solo %s" % layout.solo_spawn_glyph)
	lines.append("coop %s" % layout.coop_spawn_glyphs)
	lines.append("raft %s" % layout.raft_site_glyph)
	# la-tabla: written only when the island has a bench, so every island without one keeps its hash.
	if not layout.workbench_glyph.is_empty():
		lines.append("bench %s" % layout.workbench_glyph)
	var entries: Array[IslandGlyphData] = layout.pickups.duplicate()
	entries.sort_custom(func(a: IslandGlyphData, b: IslandGlyphData) -> bool: return a.glyph < b.glyph)
	for entry: IslandGlyphData in entries:
		lines.append("pickup %s %s %d %d %s %.4f" % [entry.glyph, entry.item_id, entry.count, entry.respawn, entry.group, entry.party_scaling_per_extra_player])
	lines.append("routes %s" % ",".join(PackedStringArray(layout.route_ids)))
	lines.append_array(_start_lines(layout))
	lines.append_array(_poi_lines(layout))
	lines.append("family %d" % layout.chain_family)
	lines.append("chain %s" % layout.get_meta(CHAIN_META, &""))
	# el-faro-apagado: only a variant's island has the line, so every standard island keeps its hash.
	var variant_id: StringName = ChainVariants.variant_id(layout)
	if not variant_id.is_empty():
		lines.append("variant %s" % variant_id)
	lines.append("id %s" % layout.id)
	lines.append_array(_dressing_lines(layout))
	return "\n".join(lines)


# parajes-del-arrecife: what a dressing stood, sorted by glyph: `tidepool <glyph>`, one `decor <glyph>
# <look>`, `sign <glyph> <look> <es> <en>` (ParajeText's words; el-fallo: a POI's sign adds its POI id as a
# fifth word) and `creature <glyph> <id>` each, and `shelter <glyphs>`. None for an island as generated,
# whose text (and hash) stays as it was.
static func _dressing_lines(layout: IslandLayoutData) -> PackedStringArray:
	var lines := PackedStringArray()
	if not layout.tide_pool_glyph.is_empty():
		lines.append("tidepool %s" % layout.tide_pool_glyph)
	var decor: Array[String] = []
	decor.assign(layout.decor_glyphs.keys())
	decor.sort()
	for glyph: String in decor:
		lines.append("decor %s %s" % [glyph, layout.decor_glyphs[glyph]])
	var signs: Array[IslandSignData] = layout.signs.duplicate()
	signs.sort_custom(func(a: IslandSignData, b: IslandSignData) -> bool: return a.glyph < b.glyph)
	for sign_data: IslandSignData in signs:
		var sign_line: String = "sign %s %s %s %s" % [sign_data.glyph, ParajeText.word(String(sign_data.look)), ParajeText.word(sign_data.text_es), ParajeText.word(sign_data.text_en)]
		# el-fallo: a POI's sign names its POI as a fifth word; a layout's own and a dressing's keep four.
		if not sign_data.poi_id.is_empty():
			sign_line += " %s" % sign_data.poi_id
		lines.append(sign_line)
	var creatures: Array[String] = []
	creatures.assign(layout.creature_glyphs.keys())
	creatures.sort()
	for glyph: String in creatures:
		lines.append("creature %s %s" % [glyph, layout.creature_glyphs[glyph]])
	if layout.has_meta(IslandLayout.SHELTER_META):
		lines.append("shelter %s" % ParajeText.sorted_chars(String(layout.get_meta(IslandLayout.SHELTER_META))))
	return lines


# la-red-fantasma: one `start <route> <poi> <x> <y>` line a route with a starter POI, by route id as
# text; none on an island without one, whose text (and hash) stays as it was.
static func _start_lines(layout: IslandLayoutData) -> PackedStringArray:
	var ids: Array[String] = []
	for route_id: StringName in layout.route_starts:
		ids.append(String(route_id))
	ids.sort()
	var lines := PackedStringArray()
	for id: String in ids:
		var cell: Vector2i = layout.route_starts[StringName(id)]
		lines.append("start %s %s %d %d" % [id, layout.route_start_pois.get(StringName(id), &""), cell.x, cell.y])
	return lines


# el-faro: one `poi <id> <x> <y>` line a standing POI, by POI id as text; none on an island without
# one, whose text (and hash) stays as it was.
static func _poi_lines(layout: IslandLayoutData) -> PackedStringArray:
	var ids: Array[String] = []
	for poi_id: StringName in layout.poi_cells:
		ids.append(String(poi_id))
	ids.sort()
	var lines := PackedStringArray()
	for id: String in ids:
		var cell: Vector2i = layout.poi_cells[StringName(id)]
		lines.append("poi %s %d %d" % [id, cell.x, cell.y])
	return lines


## The island hash: the SHA-256 of the canonical text, 64 lowercase hex characters.
static func digest(layout: IslandLayoutData) -> String:
	return write(layout).sha256_text()


## The layout a canonical text describes, or null when the text is over 128×128 cells, uses a
## glyph outside the writer's alphabet, is malformed, or its legend reads with problems.
static func parse(text: String, catalog: ContentCatalog) -> IslandLayoutData:
	var lines: PackedStringArray = text.split("\n")
	var legend: int = lines.find(LEGEND)
	if legend <= 0 or legend > MAX_CELLS:
		return null
	var allowed: String = alphabet()
	var rows := PackedStringArray()
	for y: int in legend:
		var row: String = lines[y]
		if row.is_empty() or row.length() > MAX_CELLS:
			return null
		for k: int in row.length():
			if not allowed.contains(row[k]):
				return null
		rows.append(row)
	var layout := IslandLayoutData.new()
	layout.rows = rows
	var glyph_terrain: Dictionary[String, DataEnums.Terrain] = {}
	var pickups: Array[IslandGlyphData] = []
	var routes: Array[StringName] = []
	var decor: Dictionary[String, StringName] = {}
	var signs: Array[IslandSignData] = []
	var creatures: Dictionary[String, StringName] = {}
	var starts: Dictionary[StringName, Vector2i] = {}
	var start_pois: Dictionary[StringName, StringName] = {}
	var poi_cells: Dictionary[StringName, Vector2i] = {}
	var seen: Dictionary[String, bool] = {}
	for k: int in range(legend + 1, lines.size()):
		var line: String = lines[k]
		var key: String = line.get_slice(" ", 0)
		var value: String = line.substr(key.length() + 1) if line.length() > key.length() else ""
		var parts: PackedStringArray = value.split(" ")
		match key:
			"terrain":
				if parts.size() != 2 or parts[0].length() != 1 or not allowed.contains(parts[0]) or not parts[1].is_valid_int():
					return null
				var terrain_id: int = parts[1].to_int()
				if not TERRAIN_GLYPHS.has(terrain_id) and not DRESSED_TERRAIN.has(terrain_id) \
						and not EXTRA_TERRAIN_GLYPHS.has(terrain_id):
					return null
				glyph_terrain[parts[0]] = terrain_id as DataEnums.Terrain
			"shade":
				layout.shade_glyphs = value
			"palm":
				layout.palm_glyph = value
			"coconuts":
				if not value.is_valid_int():
					return null
				layout.coconut_total = value.to_int()
			"climb":
				layout.set_meta(CLIMB_META, StringName(value))
			"solo":
				layout.solo_spawn_glyph = value
			"coop":
				layout.coop_spawn_glyphs = value
			"raft":
				layout.raft_site_glyph = value
			"bench":
				layout.workbench_glyph = value
			"pickup":
				if parts.size() != 6 or not parts[2].is_valid_int() or not parts[3].is_valid_int() or not parts[5].is_valid_float():
					return null
				var entry := IslandGlyphData.new()
				entry.glyph = parts[0]
				entry.item_id = StringName(parts[1])
				entry.count = parts[2].to_int()
				entry.respawn = parts[3].to_int() as DataEnums.RespawnTrigger
				entry.group = StringName(parts[4])
				entry.party_scaling_per_extra_player = parts[5].to_float()
				pickups.append(entry)
			"routes":
				for route_id: String in value.split(",", false):
					routes.append(StringName(route_id))
			"start":
				# la-red-fantasma: a route's starter POI and its anchor; one line a route, naming a POI.
				if parts.size() != 4 or parts[0].is_empty() or not parts[2].is_valid_int() or not parts[3].is_valid_int():
					return null
				var route_id := StringName(parts[0])
				if starts.has(route_id) or catalog.get_entry(&"pois", StringName(parts[1])) == null:
					return null
				starts[route_id] = Vector2i(parts[2].to_int(), parts[3].to_int())
				start_pois[route_id] = StringName(parts[1])
			"poi":
				# el-faro: a standing POI and its anchor; one line a POI, naming one the catalog has.
				if parts.size() != 3 or parts[0].is_empty() or not parts[1].is_valid_int() or not parts[2].is_valid_int():
					return null
				var poi_id := StringName(parts[0])
				if poi_cells.has(poi_id) or catalog.get_entry(&"pois", poi_id) == null:
					return null
				poi_cells[poi_id] = Vector2i(parts[1].to_int(), parts[2].to_int())
			"family":
				if not value.is_valid_int():
					return null
				layout.chain_family = value.to_int() as DataEnums.ChainFamily
			"chain":
				layout.set_meta(CHAIN_META, StringName(value))
			"variant":
				# el-faro-apagado: one word, a variant the chain lists (dress refuses any other).
				if value.is_empty() or value.contains(" "):
					return null
				layout.set_meta(ChainVariants.META, StringName(value))
			"id":
				layout.id = StringName(value)
			"tidepool":
				# parajes-del-arrecife: the lines a dressing writes after the rest.
				if value.length() != 1 or not allowed.contains(value):
					return null
				layout.tide_pool_glyph = value
			"decor":
				if parts.size() != 2 or parts[0].length() != 1 or not allowed.contains(parts[0]) or parts[1].is_empty() or decor.has(parts[0]):
					return null
				decor[parts[0]] = StringName(parts[1])
				continue
			"sign":
				if (parts.size() != 4 and parts.size() != 5) or parts[0].length() != 1 or not allowed.contains(parts[0]):
					return null
				var sign_data := IslandSignData.new()
				sign_data.glyph = parts[0]
				sign_data.look = StringName(ParajeText.unword(parts[1]))
				sign_data.text_es = ParajeText.unword(parts[2])
				sign_data.text_en = ParajeText.unword(parts[3])
				# el-fallo: a fifth word names the sign's POI, which the catalog must have.
				if parts.size() == 5:
					if catalog.get_entry(&"pois", StringName(parts[4])) == null:
						return null
					sign_data.poi_id = StringName(parts[4])
				signs.append(sign_data)
				continue
			"creature":
				if parts.size() != 2 or parts[0].length() != 1 or not allowed.contains(parts[0]) or creatures.has(parts[0]):
					return null
				if catalog.get_entry(&"creatures", StringName(parts[1])) == null:
					return null
				creatures[parts[0]] = StringName(parts[1])
				continue
			"shelter":
				for c: int in value.length():
					if not allowed.contains(value[c]):
						return null
				layout.set_meta(IslandLayout.SHELTER_META, value)
			_:
				return null
		if key != "terrain" and key != "pickup" and key != "start" and key != "poi":
			if seen.has(key):
				return null
			seen[key] = true
	layout.terrain_glyphs = glyph_terrain
	layout.pickups = pickups
	layout.route_ids = routes
	layout.decor_glyphs = decor
	layout.signs = signs
	layout.creature_glyphs = creatures
	layout.route_starts = starts
	layout.route_start_pois = start_pois
	layout.poi_cells = poi_cells
	if not dress(layout, catalog):
		return null
	if not IslandLayout.build(layout, catalog).problems().is_empty():
		return null
	return layout
