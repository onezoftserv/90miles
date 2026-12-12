class_name RaftBaseTuning
extends Resource
## el-cajon: the numbers and ids of the raft as a base, in game/resources/raft_base_tuning.tres. The
## locker's size is the cajón fitting's own data (its VESSEL_LOCKER_SLOTS modifier); what the
## locker refuses and how the tin stove is lit and burns live here.

const PATH: String = "res://resources/raft_base_tuning.tres"

## An item with one of these tags never goes in the locker (a keepsake or the secret's item: what
## a player keeps on their person).
@export var refused_tags: Array[DataEnums.ItemTag] = []
## Seconds between the host's checks for a locker or stove change to send to the clients (food
## turning inside, a stove burning out).
@export var push_every_s: float = 0.5
## Lighting the stove takes one of this item and one unit tagged `stove_tinder_tag`.
@export var stove_fuel_item_id: StringName = &"driftwood"
@export var stove_tinder_tag: DataEnums.ItemTag = DataEnums.ItemTag.TINDER
## Seconds interact is held to light it.
@export var stove_light_hold_s: float = 1.0
## Seconds one lighting burns.
@export var stove_burn_s: float = 240.0

@export_group("At sea")
## fogon-a-bordo: a stove lit when the raft launches keeps burning on the crossing's deck, where its
## point stands this far from the deck's centre (the stern's port side, across from the stern line).
@export var sea_point_offset_tiles: Vector2 = Vector2(-1.0, 0.9)
## Its point's priority among the jobs in reach: above a paddle, the lashing, the stern line and the
## mast (0), level with a leak (1), which it yields to while one is open within reach.
@export var sea_point_priority: int = 1
## Seconds interact is held to eat a portion from the pot (the first one cooks it).
@export var sea_eat_hold_s: float = 1.0
## Morale a hot portion eaten at sea gives on top of the dish's own food.
@export var sea_meal_morale: float = 4.0
## How long the stove's lines show.
@export var sea_line_s: float = 3.0
## Spanish then English: the squall put the stove out; a portion eaten.
@export var sea_doused: PackedStringArray = PackedStringArray()
@export var sea_eaten: PackedStringArray = PackedStringArray()

static var _standard: RaftBaseTuning = null


## The shipped numbers.
static func standard() -> RaftBaseTuning:
	if _standard == null:
		_standard = load(PATH) as RaftBaseTuning
	return _standard
