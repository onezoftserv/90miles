class_name IslandSign
extends Interactable
## A flavour sign (island-generation "Flavour signs"): a wall slogan, a dead radio, two crossed
## sticks. Using it changes nothing: the reader's HUD opens a sign note with its line on the local
## press (`SignNote`), so no peer but the reader sees it. The level places it in the session at the
## same path on every peer.
## el-fallo (island-generation "A POI's sign rewards its reading"): a POI's sign knows its POI
## (`poi_id`). When this peer's note opens at one whose POI names read effects (the piling's board),
## the sign tells the host (`read`), which checks its own copy of the reader and lands the effects on
## them, each under its own limit (+5 Ánimo once a run to each reader). Any other sign sends nothing.

## pies-secos, host: `reader` read this sign, its POI's effects landed (SignTalkKeeper hears it).
signal was_read(reader: PlayerBody)

## Its prompt reads "[E] Mirar": a radio and crossed sticks are looked at as much as read.
const PROMPT_ID: StringName = &"look_sign"
const POIS: StringName = &"pois"

## a-la-primera: words count this much farther than they are when the press chooses (Interactable.yields_px).
const YIELDS_PX: float = 12.0

## The two lines, set before it enters the tree.
var line_es: String = ""
var line_en: String = ""
## Its look (IslandSignData.look): what StructureLook draws, the board when empty. Drawing only.
var look: StringName = &""
## el-fallo: the POI whose sign this is (IslandSignData.poi_id); empty for any other sign.
var poi_id: StringName = &""
## a-la-vista: whether its words are on a thing that has a picture of its own, so none is drawn for the sign.
var on_thing: bool = false


# The level makes signs with new(), so the sign post's look is added here (drawing only).
func _init() -> void:
	add_child(StructureLook.create())
	# los-trastos-del-monte: it shows through a tall picture before it (SeeThrough.PLAIN_SIGHT).
	add_to_group(&"in_plain_sight")


func _ready() -> void:
	hold_time_s = 0.0
	prompt_id = PROMPT_ID
	yields_px = YIELDS_PX


## a-la-vista (art-pass "Words written on a thing"): its words are on the thing that stands at `spot`
## (the island's coordinates), and it is read there. The thing's picture is the sign's: nothing more is drawn,
## and nothing before it opens for a board that is not there.
func write_on_thing(spot: Vector2) -> void:
	on_thing = true
	position = spot
	remove_from_group(&"in_plain_sight")


## The line in `locale`.
func line(locale: String = Habla.locale) -> String:
	if locale.begins_with("en") and not line_en.is_empty():
		return line_en
	return line_es


## el-fallo: what reading this sign lands on its reader: its POI's read effects, or none.
func read_effects() -> Array[EffectData]:
	var effects: Array[EffectData] = []
	if poi_id.is_empty() or GameState.content == null:
		return effects
	var poi := GameState.content.get_entry(POIS, poi_id) as PoiData
	if poi == null:
		return effects
	for effect: EffectData in poi.sign_read_effects:
		if effect != null:
			effects.append(effect)
	return effects


## el-fallo: this peer's sign note opened here (SignNote.open). A sign whose POI names read effects
## tells the host; the host's own player (and solo) runs it at once.
func note_opened() -> void:
	if read_effects().is_empty() or not is_inside_tree():
		return
	read.rpc_id(CoopSession.HOST_ID)


## el-fallo, host, from any peer: the sender's player read this sign. Checked on the host's own copy
## (alive, standing, on the island, within the reach every interaction is held to); then each read
## effect lands on them under its own limit, claimed in the run record (EffectApplier.apply).
@rpc("any_peer", "call_local", "reliable")
func read() -> void:
	if not multiplayer.is_server():
		return
	var sender: int = multiplayer.get_remote_sender_id()
	var peer: int = sender if sender != 0 else multiplayer.get_unique_id()
	var session := CoopSession.of(self)
	var reader: PlayerBody = session.body(peer) if session != null else null
	if not may_read(reader):
		return
	for effect: EffectData in read_effects():
		EffectApplier.apply(effect, reader, null)
	was_read.emit(reader)


## el-fallo: whether `reader` may read this sign now on the host: alive, standing, on the island and
## within `PlayerBody.HOLD_REACH_PX` of it.
func may_read(reader: PlayerBody) -> bool:
	if not is_instance_valid(reader) or not CoopSession.is_alive(reader) or reader.downed or reader.left_island:
		return false
	return reader.global_position.distance_to(global_position) <= PlayerBody.HOLD_REACH_PX
