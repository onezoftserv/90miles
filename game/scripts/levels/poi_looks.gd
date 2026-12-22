class_name PoiLooks
extends RefCounted
## la-balsa-encalla (island-generation "The rafts run aground are drawn"): which decor id a placed POI is
## drawn under. Most draw their own id; one that names an `other_look` draws that on about half its
## islands. Drawing only: read from the anchor cell alone, which every peer has in the island's text, so
## all of them draw the same with nothing sent, and an island loading anew keeps its look.

## Mixed into the cell's hash so the look follows no other roll.
const SALT: String = "poi_look"


## The decor id `poi_id` standing at `cell` is drawn under.
static func decor_id(poi_id: StringName, cell: Vector2i, catalog: ContentCatalog = null) -> StringName:
	var content: ContentCatalog = catalog if catalog != null else GameState.content
	if content == null or not content.has_entry(&"pois", poi_id):
		return poi_id
	var poi := content.get_entry(&"pois", poi_id) as PoiData
	if poi == null or poi.other_look.is_empty() or not other(poi_id, cell):
		return poi_id
	return poi.other_look


## Whether the POI at `cell` wears its other look: a coin of its id and cell.
static func other(poi_id: StringName, cell: Vector2i) -> bool:
	return ("%s|%s|%d|%d" % [SALT, poi_id, cell.x, cell.y]).sha256_text().substr(0, 8).hex_to_int() % 2 == 1
