class_name BalserosData
extends Resource
## los-otros-balseros (npcs-dialogue "The other balseros' camp"): what makes a standing NPC a group of
## other balseros. One file per NPC, game/resources/npc_balseros_<npc id>.tres, beside its NpcData; an
## NPC with no such file is no group. What the group has is its trader file's goods: the pile beside it
## shows them, the party buys them, the mates' finds add to them and a robbery takes them all.

const PATH: String = "res://resources/npc_balseros_%s.tres"

## The set piece whose dice say where the group camps (SetPieceSites.rolled).
@export var piece_id: StringName = &""
## The island variants where the group always camps, whatever the dice (the fishing village).
@export var always_variants: Array[StringName] = []
## How many they are with the one who talks, as (min, max).
@export var crew_size: Vector2i = Vector2i(2, 3)
## The looks the mates are drawn from (res://scenes/npc/looks/<id>.tres), no two alike in a group.
@export var mate_looks: Array[StringName] = []
## How far from the one who talks the mates and the pile may stand, in tiles.
@export var camp_tiles: float = 4.0
## They call to a visible player within this many tiles, once an island.
@export var sight_tiles: float = 8.0

## la-balsa-del-motor: whether they trade. A group that does not still has its trader file's goods in its
## pile: what a robbery takes.
@export var trades: bool = true
## Their favour pays with the pile: once done, it is gone.
@export var favour_empties: bool = false
## Their raft lies beside them, broken until their favour is done.
@export var with_raft: bool = false

@export_group("Arguing")
## la-balsa-del-motor: the dialogue state whose lines they call out one after another, each its next
## speaker, while a player they see is within `argue_tiles` and their favour is not done. Empty: none.
@export var argue_state: StringName = &""
## Seconds from an answer to what is said next; a question is answered as soon as it can have been read.
@export var argue_every_s: float = 7.0
## la-ultima-lectura: and from the last word of a round (an entry of that state) to the next round.
@export var argue_rest_s: float = 50.0
## cuento-completo: and once every round was told on the island, before they start over.
@export var argue_again_s: float = 300.0
@export var argue_tiles: float = 7.0

@export_group("Competing")
## The items the mates walk out for: a palm's coconuts and the pick-ups the island laid. Each must be
## one of the trader's goods. Empty: they stay at camp.
@export var gather_items: Array[StringName] = []
## The day phases they walk out in.
@export var gather_phases: Array[DataEnums.DayPhase] = [DataEnums.DayPhase.DAY]
## Seconds between one trip's end and the next one's start.
@export var gather_every_s: float = 45.0
## Units of each item they take a stay, at most.
@export var gather_most: int = 3
## How far from the camp they go, in tiles.
@export var gather_tiles: float = 24.0
## Nothing within this many tiles of a living player is taken, and no mate sets out with one this near their place.
@export var player_gap_tiles: float = 3.0
## Coconuts always left on a palm.
@export var palm_keeps: int = 1
## Units of an item always left lying on the island for each player of the party: they take only from
## what there is plenty of.
@export var ground_keeps_each: int = 3
@export var walk_tiles_s: float = 2.5

@export_group("Robbing")
## Seconds the pile is held to rob it.
@export var rob_hold_s: float = 2.0
## Ánimo every living player on the island gains or loses by the robbery.
@export var rob_morale: float = -20.0
## The run flag the robbery sets: they remember it on every island after.
@export var robbed_flag: StringName = &""
## la-gente-distingue: what the robber's friends read, a line of HudText with the robber's name in it.
@export var robbed_by_line: StringName = &"camp_robbed_by"

static var _cache: Dictionary[StringName, BalserosData] = {}


## The balseros file of NPC `id`, or null: that NPC is no group.
static func of(id: StringName) -> BalserosData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as BalserosData if ResourceLoader.exists(path) else null
	return _cache[id]


## The mates of NPC `id`'s group in the run of `run_seed`: look ids, the same people on every island
## they camp on.
func mates(run_seed: int, id: StringName) -> Array[StringName]:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([run_seed, String(id), "crew"])
	var left: Array[StringName] = mate_looks.duplicate()
	var wanted: int = mini(dice.randi_range(crew_size.x, crew_size.y) - 1, left.size())
	var found: Array[StringName] = []
	while found.size() < wanted:
		var at: int = dice.randi_range(0, left.size() - 1)
		found.append(left[at])
		left.remove_at(at)
	return found
