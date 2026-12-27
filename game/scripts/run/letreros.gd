class_name Letreros
extends RefCounted
## letra-fresca (island-generation "What a sign says next time"): the ways the words found on an island have.
## A board, a wall, a camp's note, a POI's plate, a shrine: each may hold more texts beside the plain one, and
## whoever reads it gets, on their own screen, the one they never read, in this run or an earlier one, or the one
## read longest ago (RecuerdosKeeper). The same sign says the same for the whole run.
## Nothing of this is in the island, whose text and hash stay what they were: a sign is known by the words it
## stands with, and two signs with the same words are one sign. What is painted there never changes, only what
## is read. Nothing is sent. Works the same with exactly 1 player offline.

const ISLANDS: StringName = &"islands"
const POIS: StringName = &"pois"
const SET_PIECES: StringName = &"set_pieces"
## What a camp's note, a POI's sign and a set piece's words are remembered by; an island's own sign says (`text_id`).
const CAMP_ID: String = "cartel_%s"
const POI_ID: String = "letrero_%s"
const PIECE_ID: String = "lugar_%s"


## The ways of one sign: what they are remembered by, and the texts, Spanish then English, the plain one first.
class Ways extends RefCounted:
	var id: String = ""
	var texts: PackedStringArray = PackedStringArray()

	func _init(of_id: String, es: String, en: String, more: PackedStringArray) -> void:
		id = of_id
		texts = PackedStringArray([es, en]) + more

	func count() -> int:
		return LineWays.count(texts)

	func es(at: int) -> String:
		return texts[at * 2]

	func en(at: int) -> String:
		return texts[at * 2 + 1]

	## The place of the Spanish text `line`, or -1.
	func find(line: String) -> int:
		for at: int in count():
			if es(at) == line:
				return at
		return -1


## This peer's player opens the note of `at`: it gets the way that is theirs.
static func read(at: IslandSign, session: CoopSession) -> void:
	var keeper := RecuerdosKeeper.of(session) if is_instance_valid(session) else null
	var ways: Ways = of(at)
	if keeper == null or ways == null:
		return
	var here: IslandHistory = LibretaKeeper.of(session).travel.history
	var key: String = "%s_%d_%s_%s" % [here.current_id(), here.current_index(), ways.id, Vector2i(at.position)]
	var way: int = keeper.sign_way(key, ways.id, ways.count(), ways.find(at.line_es))
	at.line_es = ways.es(way)
	at.line_en = ways.en(way)


## The ways of the sign `at`, or null for one with a single text.
static func of(at: IslandSign) -> Ways:
	if not is_instance_valid(at) or at.line_es.is_empty() or GameState.content == null:
		return null
	var place := at as AnimoPlace
	if place != null:
		return _with(of_piece(GameState.content.get_entry(SET_PIECES, place.piece_id) as SetPieceData), at.line_es) if not place.piece_id.is_empty() else null
	if not at.poi_id.is_empty():
		return _with(of_poi(GameState.content.get_entry(POIS, at.poi_id) as PoiData), at.line_es)
	for id: StringName in GameState.content.list_ids(ISLANDS):
		var layout := GameState.content.get_entry(ISLANDS, id) as IslandLayoutData
		var found: Ways = _in_layout(layout, at.line_es)
		if found != null:
			return found
	for id: StringName in GameState.content.list_ids(ParajeDresser.CATALOG_TYPE):
		var found: Ways = _with(of_paraje(GameState.content.get_entry(ParajeDresser.CATALOG_TYPE, id) as ParajeData), at.line_es)
		if found != null:
			return found
	return null


static func of_piece(piece: SetPieceData) -> Ways:
	return Ways.new(PIECE_ID % piece.id, piece.description_es, piece.description_en, piece.more_descriptions) if piece != null and not piece.more_descriptions.is_empty() else null


static func of_poi(poi: PoiData) -> Ways:
	return Ways.new(POI_ID % poi.id, poi.sign_es, poi.sign_en, poi.more_signs) if poi != null and not poi.more_signs.is_empty() else null


static func of_sign(data: IslandSignData) -> Ways:
	return Ways.new(String(data.text_id), data.text_es, data.text_en, data.more_texts) if data != null and not data.more_texts.is_empty() else null


static func of_paraje(paraje: ParajeData) -> Ways:
	if paraje == null or paraje.more_signs_es.is_empty():
		return null
	var more := PackedStringArray()
	for at: int in paraje.more_signs_es.size():
		more.append_array([paraje.more_signs_es[at], paraje.more_signs_en[at] if at < paraje.more_signs_en.size() else ""])
	return Ways.new(CAMP_ID % paraje.id, paraje.sign_es, paraje.sign_en, more)


# The ways of the sign of `layout`, or of a variant of it drawn whole, that says `line`.
static func _in_layout(layout: IslandLayoutData, line: String) -> Ways:
	if layout == null:
		return null
	for data: IslandSignData in layout.signs:
		var found: Ways = _with(of_sign(data), line)
		if found != null:
			return found
	for variant: ChainVariantData in layout.variants:
		var found: Ways = _in_layout(variant.layout, line) if variant != null else null
		if found != null:
			return found
	return null


static func _with(ways: Ways, line: String) -> Ways:
	return ways if ways != null and ways.find(line) >= 0 else null
