class_name LugaresKeeper
extends Node
## este-lugar (island-generation "A place is told"): the first time ever this install's player comes near a
## place that stands on an island (the freighter's hull, the hotel, the quarry), the libreta's card shows
## the place's name over its own words. Kept in the profile as the album keeps a creature, so each is told
## once. A child of the run's IslandTravel beside the libreta keeper, and local like it: nothing is sent,
## nothing is held and nothing changes the simulation. The same with exactly 1 player, offline. Tests call
## `look` and read the card.

## A place was told for the first time ever.
signal told(poi_id: StringName)

const NODE_NAME: StringName = &"Lugares"
## Told within this many tiles of the place's cell: its drawing is well in view.
const NEAR_TILES: float = 6.0
## Seconds between two looks round.
const LOOK_S: float = 0.5

var libreta_keeper: LibretaKeeper = null

var _look_left_s: float = 0.0


## Makes the places' keeper of `keeper`'s run, beside it, reading and writing its profile.
static func attach(keeper: LibretaKeeper) -> LugaresKeeper:
	var made := LugaresKeeper.new()
	made.name = NODE_NAME
	made.libreta_keeper = keeper
	keeper.travel.add_child(made)
	return made


func _process(delta: float) -> void:
	_look_left_s -= delta
	if _look_left_s <= 0.0:
		_look_left_s = LOOK_S
		look()


## Tells the nearest place in reach that was never told, once no other page is on the card. Returns its
## id, or "".
func look() -> StringName:
	if not is_instance_valid(libreta_keeper) or libreta_keeper.perfil == null:
		return &""
	var card: LibretaCard = libreta_keeper.card
	var session: CoopSession = libreta_keeper.session
	var island: SandbarIsland = libreta_keeper.travel.island
	if not is_instance_valid(card) or card.is_showing() or not is_instance_valid(session) or not session.is_inside_tree() or not is_instance_valid(island) or island.built == null:
		return &""
	var me: int = session.multiplayer.get_unique_id()
	var body := session.body(me)
	if body == null or body.meters.dead or body.meters.downed or body.meters.last_stand or session.off_island(me):
		return &""
	var found: PoiData = null
	var nearest: float = NEAR_TILES * float(IslandLayout.TILE)
	# A place this island has broken (the dark lighthouse's well) is not as its words say: not told here.
	var broken: Array[StringName] = ChainVariants.broken_poi_ids(island.layout)
	for id: StringName in island.built.poi_cells:
		if broken.has(id) or libreta_keeper.perfil.knows_place(id):
			continue
		var away: float = body.position.distance_to(IslandLayout.cell_center(island.built.poi_cells[id]))
		var poi := GameState.content.get_entry(&"pois", id) as PoiData
		if away <= nearest and is_told(poi):
			nearest = away
			found = poi
	if found == null:
		return &""
	var worded: Callable = func() -> String: return found.get_description(CoopSession.locale_of(session))
	var headed: Callable = func() -> String: return found.get_display_name(CoopSession.locale_of(session))
	card.show_page(headed.call() as String, worded.call() as String, -1.0, false, false, worded, headed)
	libreta_keeper.perfil.keep_place(found.id)
	told.emit(found.id)
	return found.id


## Whether `poi` is a place with words of its own to tell: it stands, and has them.
static func is_told(poi: PoiData) -> bool:
	return poi != null and poi.stands and not poi.description_es.is_empty()
