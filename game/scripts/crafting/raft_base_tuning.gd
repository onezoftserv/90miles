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

static var _standard: RaftBaseTuning = null


## The shipped numbers.
static func standard() -> RaftBaseTuning:
	if _standard == null:
		_standard = load(PATH) as RaftBaseTuning
	return _standard
