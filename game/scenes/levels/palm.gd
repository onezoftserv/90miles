class_name Palm
extends Node2D
## A palm with coconuts (island-generation "Palm climbing"). Holding interact climbs it: the
## host's interaction puts 1 coconut in the climber's inventory and applies the climb cost
## (energy). Nothing happens, and nothing is paid, when the palm is bare or the coconut does not
## fit. The level sets coconuts, climb_effects and hold_s before the palm enters the tree.

## `coconuts` changed (the host's climb, or a client applying the host's count).
signal coconuts_changed(count: int)

const COCONUT_ID: StringName = &"coco"
## las-manos-en-la-obra: where in its picture the coconuts hang, from its foot.
const CROWN_PX: Vector2 = Vector2(0.0, -34.0)
## bajo-techo: every palm of the island, for who stands by one (MeterVoices).
const GROUP: StringName = &"palms"

## Changed by the host's climbs. The island's PalmSync sends it to every client, a joiner included
## (coop-networking "Structure state on every peer"), where it changes only to the host's count.
@export var coconuts: int = 0:
	set(value):
		if value == coconuts:
			return
		coconuts = value
		coconuts_changed.emit(value)
@export var climb_effects: Array[EffectData] = []
## Seconds the interact button is held.
@export var hold_s: float = Interactable.DEFAULT_HOLD_TIME_S

@onready var interactable: Interactable = $Interactable


func _ready() -> void:
	add_to_group(GROUP)
	interactable.hold_time_s = hold_s
	interactable.interacted.connect(_on_interacted)


## no-te-cabe: a coconut, while it has any.
func bag_item(_by: Node) -> StringName:
	return COCONUT_ID if coconuts > 0 else &""


## lo-que-cuesta: what climbing it takes from `by`, as far as they have it; nothing for whoever knocks the coconut
## down from the ground.
func energy_for(by: Node) -> float:
	if coconuts <= 0 or interactable.tool_verb_for(by) != null:
		return 0.0
	var energy: float = 0.0
	for effect: EffectData in climb_effects:
		if effect.kind == EffectData.Kind.METER_ADD and effect.meter == DataEnums.Meter.ENERGY:
			energy -= effect.amount
	var climber := by as PlayerBody
	return clampf(energy, 0.0, climber.meters.energy if climber != null else INF)


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null or coconuts <= 0 or player.inventory.add(COCONUT_ID, 1) <= 0:
		return
	coconuts -= 1
	# las-manos-en-la-obra: the coconut comes down from the crown into the hands, on every peer.
	var session := CoopSession.of(player)
	if session != null:
		session.show_take(COCONUT_ID, global_position + CROWN_PX, player)
	Fechorias.tally(player, Fechorias.Deed.CLIMBED)
	# tool-verbs: a machete in hand knocks the coconut down from the ground, so nobody climbs
	# and nobody pays the climb.
	if interactable.used_verb != null:
		return
	for effect: EffectData in climb_effects:
		EffectApplier.apply(effect, player, null)
