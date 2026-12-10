class_name TraderData
extends Resource
## trade (npcs-dialogue "Traders"): what makes a standing NPC a trader. One file per trader,
## game/resources/npc_trader_<npc id>.tres, beside the NPC's own NpcData; an NPC with no such file
## does not trade. Every number of the trade is here.

const PATH: String = "res://resources/npc_trader_%s.tres"

@export var offers: Array[TradeOfferData] = []
## How wary the trader is of the party when the run starts, 0 (not at all) to 1.
@export_range(0.0, 1.0) var wary_start: float = 0.0
## Prices are multiplied by 1 + wary_markup x wariness, rounded up.
@export var wary_markup: float = 0.5
## Wariness lost for each point of trade value given as a gift.
@export var calm_per_value: float = 0.1
## Wariness lost when the party does this NPC's favour (its quest).
@export var favour_calms: float = 1.0
## The player must stand within this many tiles to trade.
@export var reach_tiles: float = 3.0
## The host answers one ask per player in this many seconds.
@export var ask_gap_s: float = 0.25

static var _cache: Dictionary[StringName, TraderData] = {}


## The trader file of NPC `id`, or null: that NPC does not trade.
static func of(id: StringName) -> TraderData:
	if not _cache.has(id):
		var path: String = PATH % id
		_cache[id] = load(path) as TraderData if ResourceLoader.exists(path) else null
	return _cache[id]
