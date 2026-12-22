class_name ItemUseData
extends DataPart
## One action an item offers, embedded in ItemData.uses (game/resources/items/*.tres).
## Every requirement (a tool capability, items carried, fire nearby, players nearby, phase,
## band) is a ConditionData. No references of its own. Sources: ITEMS.md, crafting-inventory spec.

## Verb and animation of the action.
enum UseAction {
	EAT,
	DRINK,
	APPLY,
	SMOKE,
	READ,
	PLAY,
	THROW,
	PLACE,
	SIGNAL,
	LISTEN,
	CALL,
	## el-cofre-del-capitan: laid in the sun, by day and under a clear sky (the solar charger). Runs
	## through the effects like any use; its refusal says it wants the sun.
	CHARGE,
	ACTIVATE,
	## desbaratar: a carried kit is taken apart into what it was made of (the packed rain catcher).
	TAKE_APART,
	## jaba-amarra: a sealed bundle is opened and what was tied up in it comes out.
	OPEN,
	## equipment: puts the item on, or takes it off when it is worn (only an item with an equip slot;
	## Equipo). Spends nothing; time_s is the donning.
	WEAR,
	## equipment: rigs something new from the item and what the conditions ask for (the nylon spool
	## wound on a stick makes a hand line). Runs through the item's effects like any other use.
	RIG,
	## los-prismaticos: the binoculars are held to the eyes to look out over the sea.
	LOOK_OUT,
	## la-leccion: something is held up to the night sky to find Polaris (Caridad's charts): on the
	## host the use opens her lesson's sky for its user (LeccionRole) and does nothing else.
	LOOK_UP,
	## el-milordo: the item is stirred into something its conditions ask for and its effects make the
	## result (the sugar stirred into a rain cup is a milordo). Runs through the effects like any use.
	MIX,
	## el-domino: the dominoes are washed by the fire at night and dealt round: on the host the use asks
	## the island's game (DominoNight, through CoopSession.dealt) to seat a table round its user and does
	## nothing else.
	DEAL,
	## cada-cosa-sirve: swallowed, no meal and no drink (the expired pills). Runs through the effects.
	SWALLOW,
}

## Verb and animation. EAT also triggers the global +10 energy meal rule.
@export var action: UseAction = UseAction.EAT
## Seconds the action takes.
@export var time_s: float = 0.0
## Day phases the action uses up. Nothing reads it yet (el-domino: the dominoes' game ends at dawn).
@export var time_phases: int = 0
## Spends 1 durability; false for repeatable uses.
@export var spends_use: bool = true
## Usable on an adjacent teammate (revive with water, feed, aloe); USE_TARGET effects hit them.
@export var can_target_others: bool = false
## All must hold (HAS_CAPABILITY OPEN_COCONUT, LIT_FIRE_NEARBY, PLAYERS_NEARBY_AT_LEAST 2...).
@export var conditions: Array[ConditionData] = []
## Applied in order when the action completes.
@export var effects: Array[EffectData] = []
