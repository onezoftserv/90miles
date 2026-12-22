class_name ParajeText
extends RefCounted
## los-parajes: one canonical text for a dressed handmade island (ParajeDresser), the way
## IslandLayoutWriter writes a generated one: its SHA-256 is the island hash every peer compares,
## and a client whose own dressing differs from the host's (another version of the game) builds the
## host's island from it. The text names its base layout; everything the dressing may change (the
## rows, the legend, the shade, the tide pools, the pick-ups, the decor, the signs and the creatures)
## is written out in full, in a fixed order, so the text alone says what the island is.
## el-caserio: a handmade island's variant drawn whole (the coast cay's fishing village) adds a
## `variant <id>` line after `base`; the client builds it from that variant's layout.

const LEGEND: String = "legend"
## el-caserio: the line after `base` that names a handmade island's variant drawn whole.
const VARIANT: String = "variant"
const MAX_CELLS: int = IslandLayoutWriter.MAX_CELLS


## Whether `text` is a dressed island's text (rather than a generated one's).
static func is_dressed_text(text: String) -> bool:
	var at: int = text.find("\n" + LEGEND + "\nbase ")
	return at > 0


## The canonical text of the dressed layout `layout`.
static func write(layout: IslandLayoutData) -> String:
	var lines := PackedStringArray(layout.rows)
	lines.append(LEGEND)
	lines.append("base %s" % layout.get_meta(ParajeDresser.BASE_META, layout.id))
	# el-caserio: a variant drawn whole names itself after its base; the standard writes no line, so
	# its text and hash are what they were.
	var variant: StringName = ChainVariants.variant_id(layout)
	if not variant.is_empty():
		lines.append("%s %s" % [VARIANT, variant])
	var glyphs: Array[String] = []
	glyphs.assign(layout.terrain_glyphs.keys())
	glyphs.sort()
	for glyph: String in glyphs:
		lines.append("terrain %s %d" % [glyph, layout.terrain_glyphs[glyph]])
	lines.append("shade %s" % sorted_chars(layout.shade_glyphs))
	lines.append("tidepool %s" % layout.tide_pool_glyph)
	var entries: Array[IslandGlyphData] = layout.pickups.duplicate()
	entries.sort_custom(func(a: IslandGlyphData, b: IslandGlyphData) -> bool: return a.glyph < b.glyph or a.glyph == b.glyph and String(a.item_id) < String(b.item_id))
	for entry: IslandGlyphData in entries:
		lines.append("pickup %s %s %d %d %s %.4f" % [entry.glyph, entry.item_id, entry.count, entry.respawn, entry.group, entry.party_scaling_per_extra_player])
	var decor: Array[String] = []
	decor.assign(layout.decor_glyphs.keys())
	decor.sort()
	for glyph: String in decor:
		lines.append("decor %s %s" % [glyph, layout.decor_glyphs[glyph]])
	var signs: Array[IslandSignData] = layout.signs.duplicate()
	signs.sort_custom(func(a: IslandSignData, b: IslandSignData) -> bool: return a.glyph < b.glyph)
	for sign_data: IslandSignData in signs:
		lines.append("sign %s %s %s %s" % [sign_data.glyph, word(String(sign_data.look)), word(sign_data.text_es), word(sign_data.text_en)])
	var creatures: Array[String] = []
	creatures.assign(layout.creature_glyphs.keys())
	creatures.sort()
	for glyph: String in creatures:
		lines.append("creature %s %s" % [glyph, layout.creature_glyphs[glyph]])
	return "\n".join(lines)


## The island hash of a dressed layout: the SHA-256 of its canonical text.
static func digest(layout: IslandLayoutData) -> String:
	return write(layout).sha256_text()


## The dressed layout a canonical text describes, or null when its base is not a dressable layout of
## `catalog`, it is over 128×128 cells, a row or glyph is malformed, or the island reads with problems.
static func parse(text: String, catalog: ContentCatalog) -> IslandLayoutData:
	var lines: PackedStringArray = text.split("\n")
	var legend: int = lines.find(LEGEND)
	if legend <= 0 or legend > MAX_CELLS or legend + 1 >= lines.size():
		return null
	var rows := PackedStringArray()
	for y: int in legend:
		var row: String = lines[y]
		if row.is_empty() or row.length() > MAX_CELLS or (not rows.is_empty() and row.length() != rows[0].length()):
			return null
		for k: int in row.length():
			if not _is_glyph(row[k]):
				return null
		rows.append(row)
	if not lines[legend + 1].begins_with("base "):
		return null
	var base := catalog.get_entry(&"islands", StringName(lines[legend + 1].substr(5))) as IslandLayoutData
	if base == null:
		return null
	# el-caserio: a `variant` line builds the island from that variant's own layout, drawn whole in
	# the base's place (ChainVariants.layout_as); a variant the base does not list, or one not drawn
	# whole, does not read.
	var first: int = legend + 2
	var variant: ChainVariantData = null
	if first < lines.size() and lines[first].begins_with(VARIANT + " "):
		variant = base.variant(StringName(lines[first].substr(VARIANT.length() + 1)))
		if variant == null or variant.layout == null:
			return null
		base = ChainVariants.layout_as(base, variant)
		first += 1
	if base.parajes == null:
		return null
	var terrain_glyphs: Dictionary[String, DataEnums.Terrain] = {}
	var pickups: Array[IslandGlyphData] = []
	var signs: Array[IslandSignData] = []
	var decor: Dictionary[String, StringName] = {}
	var creatures: Dictionary[String, StringName] = {}
	var shade: String = ""
	var tidepool: String = ""
	for k: int in range(first, lines.size()):
		var line: String = lines[k]
		var key: String = line.get_slice(" ", 0)
		var value: String = line.substr(key.length() + 1) if line.length() > key.length() else ""
		var parts: PackedStringArray = value.split(" ")
		match key:
			"terrain":
				if parts.size() != 2 or not _is_glyph(parts[0]) or not parts[1].is_valid_int():
					return null
				var terrain_id: int = parts[1].to_int()
				if terrain_id < 0 or terrain_id >= DataEnums.Terrain.size():
					return null
				terrain_glyphs[parts[0]] = terrain_id as DataEnums.Terrain
			"shade":
				for c: int in value.length():
					if not _is_glyph(value[c]):
						return null
				shade = value
			"tidepool":
				if not value.is_empty() and not _is_glyph(value):
					return null
				tidepool = value
			"pickup":
				if parts.size() != 6 or not _is_glyph(parts[0]) or not parts[2].is_valid_int() or not parts[3].is_valid_int() or not parts[5].is_valid_float():
					return null
				var entry := IslandGlyphData.new()
				entry.glyph = parts[0]
				entry.item_id = StringName(parts[1])
				entry.count = parts[2].to_int()
				entry.respawn = parts[3].to_int() as DataEnums.RespawnTrigger
				entry.group = StringName(parts[4])
				entry.party_scaling_per_extra_player = parts[5].to_float()
				pickups.append(entry)
			"decor":
				if parts.size() != 2 or not _is_glyph(parts[0]):
					return null
				decor[parts[0]] = StringName(parts[1])
			"sign":
				if parts.size() != 4 or not _is_glyph(parts[0]):
					return null
				var sign_data := IslandSignData.new()
				sign_data.glyph = parts[0]
				sign_data.look = StringName(unword(parts[1]))
				sign_data.text_es = unword(parts[2])
				sign_data.text_en = unword(parts[3])
				signs.append(sign_data)
			"creature":
				if parts.size() != 2 or not _is_glyph(parts[0]):
					return null
				creatures[parts[0]] = StringName(parts[1])
			_:
				return null
	var layout: IslandLayoutData = base.duplicate(false) as IslandLayoutData
	layout.rows = rows
	layout.terrain_glyphs = terrain_glyphs
	layout.shade_glyphs = shade
	layout.tide_pool_glyph = tidepool
	layout.pickups = pickups
	layout.signs = signs
	layout.decor_glyphs = decor
	layout.creature_glyphs = creatures
	layout.set_meta(ParajeDresser.BASE_META, base.id)
	layout.set_meta(IslandLayout.SHELTER_META, base.get_meta(IslandLayout.SHELTER_META, base.shade_glyphs))
	if variant != null:
		layout.set_meta(ChainVariants.META, variant.id)
	if not IslandLayout.build(layout, catalog).problems().is_empty():
		return null
	return layout


## A field with no spaces, as the island texts write one: percent-encoded, "-" for empty.
static func word(text: String) -> String:
	return "-" if text.is_empty() else text.uri_encode()


## The text a `word` field stands for.
static func unword(field: String) -> String:
	return "" if field == "-" else field.uri_decode()


static func _is_glyph(glyph: String) -> bool:
	if glyph.length() != 1:
		return false
	var code: int = glyph.unicode_at(0)
	return code > 32 and code < 127 and glyph != "\"" and glyph != "\\"


## The distinct characters of `text`, sorted.
static func sorted_chars(text: String) -> String:
	var chars: Array[String] = []
	for k: int in text.length():
		if not chars.has(text[k]):
			chars.append(text[k])
	chars.sort()
	return "".join(PackedStringArray(chars))
