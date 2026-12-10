class_name StirData
extends DataPart
## How a creature or a nest is stirred by what happens near it (noisy-nests "Que no se alboroten"):
## embedded in CreatureData.stir. The host keeps one meter per creature (0 to 1): a player moving
## inside `radius_tiles` fills it by the gain of how they move, scaled by how near they are; a
## crouch, a crawl, a float, a dive or standing still adds nothing, and the meter drains at
## `calm_per_s`. The meter is shown in steps (rustle, alert, swarm). At 1 the creature swarms: it
## calls `swarm_count` creatures of `swarm_creature_id` out at whoever stirred it and raises a
## noise of `swarm_noise_tiles` on the world's bus, which the patrol answers like any noise.
## sueno-acumulado: a sleeping creature wakes when its meter reaches the alert step.

@export_group("Hearing")
## A player farther than this many tiles stirs nothing.
@export var radius_tiles: float = 3.0
## Meter per second from a player walking, running or swimming right beside it (it falls to 0 at the radius).
@export var walk_gain_s: float = 0.0
@export var run_gain_s: float = 0.0
@export var swim_gain_s: float = 0.0
## Meter added by a noise on the world's bus whose radius reaches it (a horn, another bark).
@export var noise_gain: float = 0.0
## Meter lost per second, always.
@export var calm_per_s: float = 0.1

## sueno-acumulado: the meter runs only while it sleeps (the shark: awake, nothing stirs it; asleep,
## a swimmer's strokes or a noise wake it).
@export var only_asleep: bool = false

@export_group("Steps")
## The meter at which it rustles and at which it is alert; it swarms at 1.
@export_range(0.0, 1.0) var rustle_at: float = 0.25
@export_range(0.0, 1.0) var alert_at: float = 0.6
## Seconds it stays swarming before the meter starts again from 0.
@export var swarm_s: float = 12.0
## SoundBank ids every peer near it plays as it rustles and as it swarms; empty plays nothing.
@export var rustle_sound_id: StringName = &""
@export var swarm_sound_id: StringName = &""

@export_group("Swarm")
## CreatureData id it calls out when it swarms; empty calls nothing.
@export var swarm_creature_id: StringName = &""
## How many it calls.
@export var swarm_count: int = 0
## Radius in tiles of the noise it raises when it swarms (a bark, a colony screaming); 0 raises none.
@export var swarm_noise_tiles: float = 0.0


func get_reference_fields() -> Dictionary[StringName, StringName]:
	return {&"swarm_creature_id": &"creatures"}
