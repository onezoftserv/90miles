class_name ModifierData
extends DataPart
## The single passive stat modifier: from an equipped item (or a carried one with no equip slot),
## a background (always), a companion in the party, or a keepsake. Embedded in items, backgrounds
## and NpcData.companion; holds no references. Sources: ITEMS, CHARACTERS 'Skill:', GAME_DESIGN 10.

enum Stat {
	HEAT_GAIN,
	WALK_SPEED,
	SWIM_SPEED,
	SWIM_THIRST_FACTOR,
	CORAL_DAMAGE,
	INVENTORY_SLOTS,
	MORALE_DRAIN,
	BUILD_SPEED,
	REPAIR_SPEED,
	LINE_FISH_RATE,
	FISH_CATCH_INTERVAL_S,
	VESSEL_MAX_INTEGRITY,
	VESSEL_SQUALL_DAMAGE,
	VESSEL_LEAK_RATE,
	PATROL_SPOT_TIME,
	NOISE_RADIUS,
	MELEE_DAMAGE,
	THROWN_DAMAGE,
	HEAL_RATE,
	HEAL_PER_NIGHT,
	TEXT_FIND_RATE,
	NPC_TRUST_GAIN,
	SONG_MORALE,
	## A raft fitting (island-stop): multiplies the integrity a rock or a debris takes.
	VESSEL_HAZARD_DAMAGE,
	## A raft fitting (island-stop): SET 1 makes the deck shade for riders aboard.
	VESSEL_DECK_SHADE,
	## A raft fitting (vela-de-lona): multiplies how fast the crossing's clock runs while the sail is
	## set and no squall is warned or blowing (1.25: a quarter faster, hazards included).
	VESSEL_CROSSING_PACE,
	## A raft fitting (el-cajon): SET N gives the beached raft a shared locker of N stacks whose
	## contents cross with the raft.
	VESSEL_LOCKER_SLOTS,
	## A raft fitting (el-cajon): SET 1 gives the beached raft a tin stove the pot cooks on.
	VESSEL_STOVE,
	## A raft fitting (el-hoyo-azul): SET a share (0.35) of the next crossing's length that an outboard
	## crosses under power on its one jug of fuel; the fitting is spent as that crossing starts
	## (MotorPush).
	VESSEL_MOTOR_SHARE,
}

enum Op {
	MULTIPLY,
	ADD,
	SET,
}

enum Context {
	ALWAYS,
	ON_LAND,
	IN_WATER,
	ABOARD_VESSEL,
}

enum Scope {
	HOLDER,
	PARTY,
	VESSEL,
}

## Stat modified. HEAT_GAIN is the rate toward sunstroke, whichever way the meter runs.
@export var stat: Stat = Stat.HEAT_GAIN
## How value applies: MULTIPLY, ADD or SET.
@export var op: Op = Op.MULTIPLY
## Operand (straw hat x0.7, belt +2, wetsuit thirst SET 2.0).
@export var value: float = 1.0
## When it counts: always, on land, in water or aboard a vessel.
@export var context: Context = Context.ALWAYS
## HOLDER (the carrier, player or companion), PARTY (everyone with them) or VESSEL (raft or boat).
@export var scope: Scope = Scope.HOLDER
