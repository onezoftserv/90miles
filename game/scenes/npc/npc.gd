class_name NpcBody
extends Node2D
## A standing NPC in the world (first-voices "Ramón on the first reef"): a figure that never leaves its
## feet position, with a talk point, which answers before a fixed thing about as near (con-quien-hablas:
## `Interactable.is_person`). It has no meters, no body in the players' group and no
## collision, so it cannot be hurt and nothing that hunts players (CreatureWorld.players, the
## patrols, the capture rules) ever sees it. The NpcKeeper puts one in the session at the same
## path on every peer; the host's interaction reports the talk and the keeper answers it.

const GROUP: StringName = &"npcs"

## Set by `setup` before the node enters the tree.
var data: NpcData
var keeper: NpcKeeper

## la-gente-tambien: what its body does with itself (drawing only; null with the art stripped).
var life: PersonLife = null

@onready var interactable: Interactable = $Interactable
## The figure; drawing only (`art_view`), so the NPC works the same with the art stripped.
@onready var sprite: Sprite2D = get_node_or_null(^"Sprite") as Sprite2D


## con-algo-en-la-mano: how far `from` (global) is from whoever stands at `speaker`: from the nearest of a group's
## people, else from `speaker` itself.
static func gap(speaker: Node2D, from: Vector2) -> float:
	var npc := speaker as NpcBody
	return npc.interactable.distance_from(from) if npc != null else from.distance_to(speaker.global_position)


## con-algo-en-la-mano: where the one of them nearest `player` stands, in the session's coordinates: what does not
## fit in the bag is left there, by whoever they are talking to.
func hands_over_at(player: Node2D) -> Vector2:
	return transform * to_local(interactable.spot_for(player.global_position))


## The figure NPC `npc` is drawn as in the world and in the talk panel: its own portrait when its
## data has one, else its look's standing frame.
static func portrait_of(npc: NpcData) -> Texture2D:
	if npc == null:
		return null
	return npc.portrait if npc.portrait != null else NpcLookData.frame_of(npc.id)


func setup(npc: NpcData, npc_keeper: NpcKeeper) -> void:
	data = npc
	keeper = npc_keeper


func _ready() -> void:
	add_to_group(GROUP)
	if sprite != null and data != null:
		# el-escondite: drawn as it waits to be met (El Chino crouched); its portrait stands.
		sprite.texture = NpcLookData.waiting_frame_of(data.id)
		# la-tablilla: a companion stands showing the statuses it joins with (Dayana, found
		# splinting her own broken ankle).
		if data.companion != null:
			StatusOverlays.draw(sprite, data.companion.statuses, PackedStringArray(data.companion.initial_status_ids))
		_come_alive()


# la-gente-tambien: the figure breathes, blinks, turns to who comes near and moves its hands as it talks. One
# that waits hidden (El Chino) keeps its crouch and its place, and gives nobody away.
func _come_alive() -> void:
	var frames: SpriteFrames = NpcLookData.frames_of(data.id)
	if frames == null:
		return
	life = PersonLife.new(hash(data.id), frames)
	var look := NpcLookData.of(data.id)
	if look != null and not look.waits_in.is_empty():
		life.rest_in(look.waits_in)
		life.notices = false
	# la-tablilla: who tends their own ankle keeps to it, and it stays in sight for whoever comes, from any side.
	if StatusOverlays.any(sprite):
		life.notices = false
	PersonVoice.hear_calls(self, life.speak)


func _process(delta: float) -> void:
	step(delta)


## la-gente-tambien: one frame of its body.
func step(delta: float) -> void:
	if life == null or sprite == null or not is_visible_in_tree():
		return
	life.step(delta, global_position, self, BodyGesture.TALK if PersonVoice.talks(self, data.id, keeper) else &"")
	life.draw_on(sprite)
	StatusOverlays.turn(sprite, life.fronts())


## The prompt's words for `by` (Interactable.prompt_target asks its parent): "Hablar con Ramón",
## or the favour's hand-over while `by` holds what it asks.
func prompt_target(by: Node, locale: String) -> String:
	if data == null:
		return ""
	if keeper == null:
		return data.get_display_name(locale)
	return keeper.prompt_for(data.id, by as PlayerBody, locale)


## lo-que-dice-la-tarjeta: the tool `by` is missing to open the food in their hand for one that joins by a
## meal (Yunior), or NONE (InteractPrompt.tool_lines asks an interactable's parent).
func missing_tool(by: Node) -> DataEnums.Capability:
	if keeper == null or keeper.companions == null or data == null or data.companion == null or data.companion.follow_mode != CompanionData.FollowMode.FIRST_FEEDER:
		return DataEnums.Capability.NONE
	return CompanionKeeper.missing_tool(data.companion, by as PlayerBody)
