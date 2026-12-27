class_name DominoBoxTable
extends Resource
## candado-de-domino (island-generation "The domino lock", "What the box holds"): every number
## and word of the locked boxes. One file, game/resources/npc_domino_boxes.tres: which
## islands of the journey hold a box, the lock, the clue's words, the noise of forcing it, and
## the table its contents are drawn from.

const PATH: String = "res://resources/npc_domino_boxes.tres"

@export_group("Where")
## The journey's island numbers (1-based) that hold a box.
@export var islands: PackedInt32Array = PackedInt32Array()
## The box stands at least this many tiles from the landing when the island has such a cell.
@export var box_min_landing_tiles: float = 6.0
## The clue lies this many tiles from the box, as (min, max).
@export var clue_tiles: Vector2 = Vector2(3.0, 8.0)

@export_group("Lock")
## Dials on the lock, each a pip value 0 to 6.
@export var dials: int = 3
## A player must stand within this many tiles to try the lock.
@export var reach_tiles: float = 2.5
## The host scores one try per player in this many seconds.
@export var try_gap_s: float = 0.5

@export_group("Forcing")
## While a player forces the lock with a tool, a noise of this many tiles is made at the box this
## often (the first when the forcing starts), on the session's WorldEvents: the patrol's own noise
## rule decides who hears it. The hold itself is the tool verb's, in tool_verbs.tres.
@export var force_noise_tiles: float = 10.0
@export var force_noise_every_s: float = 2.0

@export_group("Clue")
## The words of the pip values 0 to 6, as the clue says them.
@export var pip_words_es: PackedStringArray = PackedStringArray()
@export var pip_words_en: PackedStringArray = PackedStringArray()
## The clue's lines, each with one %s per dial; the run seed picks the first box's, and each next island of `islands`
## takes the next one (DominoKeeper.paper_of): keep at least as many as islands. Spanish first.
@export var clues_es: PackedStringArray = PackedStringArray()
@export var clues_en: PackedStringArray = PackedStringArray()

@export_group("Contents")
## What a box may hold: an item id, how many, and its weight in the draw, index by index.
@export var loot_ids: Array[StringName] = []
@export var loot_counts: PackedInt32Array = PackedInt32Array()
@export var loot_weights: PackedFloat32Array = PackedFloat32Array()
## How many different entries a box holds.
@export var loot_picks: int = 3

static var _standard: DominoBoxTable = null


## The game's table (loaded on first use).
static func standard() -> DominoBoxTable:
	if _standard == null:
		_standard = load(PATH) as DominoBoxTable
		if _standard == null:
			_standard = DominoBoxTable.new()
	return _standard


## Whether island number `index` of the journey holds a box.
func holds_box(index: int) -> bool:
	return islands.has(index)


## What the box of `seed_value` holds: `loot_picks` different entries drawn by weight, as
## [{id, count}], skipping ids `catalog` does not have. The same seed, the same contents.
func contents(seed_value: int, catalog: ContentCatalog) -> Array[Dictionary]:
	var pool: Array[int] = []
	for index: int in loot_ids.size():
		if index < loot_counts.size() and index < loot_weights.size() and loot_weights[index] > 0.0 and loot_counts[index] > 0:
			if catalog == null or catalog.get_entry(&"items", loot_ids[index]) != null:
				pool.append(index)
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(Vector2i(seed_value, 2806))
	var found: Array[Dictionary] = []
	while found.size() < loot_picks and not pool.is_empty():
		var total: float = 0.0
		for index: int in pool:
			total += loot_weights[index]
		var roll: float = dice.randf() * total
		var chosen: int = pool[pool.size() - 1]
		for index: int in pool:
			roll -= loot_weights[index]
			if roll < 0.0:
				chosen = index
				break
		pool.erase(chosen)
		found.append({"id": loot_ids[chosen], "count": loot_counts[chosen]})
	return found
