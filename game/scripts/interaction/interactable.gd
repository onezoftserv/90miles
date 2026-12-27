class_name Interactable
extends Node2D
## Something a player can use with the interact button: pick up, talk, use, climb, cut a net.
## It only reports that it was used; what that does belongs to whoever listens to `interacted`.

## Emitted when a player completes the interaction (instantly or after the hold time).
signal interacted(by: Node)

## Interactables join this group so a player body can find the ones in reach.
const GROUP: StringName = &"interactables"
## Seconds the button must stay held, unless the interactable sets another time.
const DEFAULT_HOLD_TIME_S: float = 2.0
## Nothing is drawn farther than this from its own point: the raft is six tiles long and three deep, and is worked
## from a tile beside it (RaftBed, RaftPoint).
const LONGEST_PX: float = 120.0

## Seconds of holding needed; 0 means instant.
@export var hold_time_s: float = DEFAULT_HOLD_TIME_S
## The HUD prompt's verb and default label in game/resources/hud_text.tres (inventory-hud
## "Prompt verbs and targets"). Set in the scene, or in code by kinds whose prompt follows their
## state; empty shows the interact key alone.
@export var prompt_id: StringName = &""
## The prompt names only this interactable, never what it holds.
@export var hides_contents: bool = false
## Within reach the highest priority wins, then the nearest (player-movement "Interaction"):
## things keep 0; a creature that can be shooed sets 1 in its scene, so a perched gull is shooed
## before its palm is climbed.
@export var priority: int = 0
## con-quien-hablas (player-movement "Interaction"): someone to talk to, who goes before a fixed thing about as
## near (InteractionPicker.PERSON_LEAD_PX).
@export var is_person: bool = false
## tool-verbs (player-movement "The tool in hand"): the kind of target this is for the tool verb
## table (game/resources/tool_verbs.tres); empty takes no tool. A tool in the player's hand with a
## verb for this kind changes the prompt's verb and the hold, and wears when the hold completes.
@export var tool_kind: StringName = &""
## a-la-primera (player-movement "A wide thing answers along its width"): half of how wide the thing is
## drawn, in pixels, its point in the middle: whoever stands at its end stands at it. 0 for a thing on one spot.
var half_width_px: float = 0.0
## a-la-primera (player-movement "Words give way to work"): how much farther than it is this thing counts
## with a wide thing in reach, when what is nearer is told: words beside something one works at do not take the press of who stands at it.
var yields_px: float = 0.0
## Disabled interactables are skipped by the picker and cannot be used.
var enabled: bool = true
## The tool verb the use being reported was done with, or null for this interactable's own verb.
## Set only while `interacted` is emitted, so a listener can tell a dug cache from a scratched one.
var used_verb: ToolVerb = null


func _enter_tree() -> void:
	add_to_group(GROUP)


## Whether `by` may be offered this interactable (the picker asks). Some belong to one player or
## to everyone else (a swimmer's climb point, a rescue handle).
func usable_by(_by: Node) -> bool:
	return true


## Seconds `by` must hold: `hold_time_s`, unless a kind's time follows who holds it (coop-hands
## "Achicador": the crossing's plug point is quicker for a rider who has just plugged a leak). The
## host's hold and the HUD's ring both ask here.
func hold_time_for(by: Node) -> float:
	return ToolVerbs.hold_time(tool_verb_for(by), hold_time_s)


## lo-que-cuesta: the energy that doing this takes from `by` in one go, which the prompt says before they press;
## 0 for nothing worth saying. What the interactable belongs to may answer for it (`energy_for`: a palm).
func energy_for(by: Node) -> float:
	var owner_node: Node = get_parent()
	return owner_node.call(&"energy_for", by) if owner_node != null and owner_node.has_method(&"energy_for") else 0.0


## lo-que-cuesta: whether being soaked is what makes `by` hold longer here.
func slowed_by_water(_by: Node) -> bool:
	return false


## The verb the tool in `by`'s hand gives on this interactable, or null for its own verb.
func tool_verb_for(by: Node) -> ToolVerb:
	return ToolVerbs.verb_for(tool_kind, hold_time_s, by)


## Called when a player completes the interaction. A tool verb is told to the listeners
## (`used_verb`) and then wears the tool in hand (the host's interaction; a client's prediction
## changes nothing that the host's inventory does not then replace).
func use(by: Node) -> void:
	if not enabled:
		return
	var verb := tool_verb_for(by)
	used_verb = verb
	var carried: Dictionary[StringName, int] = TakeWatch.bag(by)
	interacted.emit(by)
	used_verb = null
	if is_inside_tree():
		TakeWatch.show(by, carried, spot_for((by as Node2D).global_position) if by is Node2D and by.is_inside_tree() else global_position, get_parent())
	if verb != null and is_inside_tree() and multiplayer.is_server():
		ToolVerbs.wear(verb, by)


## Called when the player lets go after `use` happened. Interactables that last as long as the
## button is held (dragging) override this.
func release(_by: Node) -> void:
	pass


## sin-apretar: whether what `by`'s press began here still goes on `held_s` seconds into it, for the
## kinds whose work lasts as long as the button is held (a paddle, a drag, a site's stage): one press can
## then hold it. Asked of the owner, this node's parent, unless the kind answers itself. A timed hold
## needs no answer: the HUD times it.
func lasts_while_held(by: Node, held_s: float) -> bool:
	var owner_node := get_parent()
	return owner_node != null and owner_node.has_method(&"lasts_while_held") and owner_node.call(&"lasts_while_held", by, held_s) == true


## sin-apretar: whether the player walks with it (a drag, a carry): walking then lets go of nothing.
func walks_while_held() -> bool:
	return false


## lo-que-se-ve (player-movement "A long thing answers along its length"): how far `from` (global) is
## from this thing: from its point, or from the nearest spot of its picture when its parent says how far
## that is (`drawn_distance`, the raft's site), so any side of it answers as it is drawn.
func distance_from(from: Vector2) -> float:
	var whole: Node = get_parent()
	var drawn_px: float = whole.call(&"drawn_distance", from) if whole != null and whole.has_method(&"drawn_distance") else INF
	return minf(width_distance(from), drawn_px)


## cada-cosa-a-mano: how near this thing is to `from` (global) when `by`'s press chooses between two within
## reach: from its own spot, however long it is, or its width (a-la-primera). primero-el-remiendo: the raft's work,
## standing in for its launch, counts the launch's spot too.
func spot_distance(from: Vector2, _by: Node) -> float:
	return width_distance(from)


## a-la-primera: how far `from` (global) is from the nearest spot of this thing's width.
func width_distance(from: Vector2) -> float:
	var off: Vector2 = from - global_position
	off.x = signf(off.x) * maxf(absf(off.x) - half_width_px, 0.0)
	return off.length()


## con-algo-en-la-mano: where on it whoever stands at `from` (global) is, for the prompt to go over that spot: its
## own, unless it is more than one figure (TalkPoint).
func spot_for(_from: Vector2) -> Vector2:
	return global_position


## telefono-humilde: whether `from` is `within_px` of it. An island has a hundred of them and more, asked in every
## step: whether it is a long thing is asked only of one that could be near.
func reaches(from: Vector2, within_px: float) -> bool:
	return from.distance_squared_to(global_position) <= (within_px + LONGEST_PX) * (within_px + LONGEST_PX) and distance_from(from) <= within_px


## The prompt id the HUD shows `by` (inventory-hud "Prompt verbs and targets"): `prompt_id`,
## unless a kind's verb follows its state for that player (the crossing's lashing: tie or untie).
func prompt_id_for(by: Node) -> StringName:
	return tool_prompt_id(by)


## `prompt_id`, or the verb's prompt id when the tool in `by`'s hand gives one here. Kinds that
## override `prompt_id_for` and take tools ask this for their plain case.
func tool_prompt_id(by: Node) -> StringName:
	var verb := tool_verb_for(by)
	return verb.prompt_id if verb != null and not verb.prompt_id.is_empty() else prompt_id


## The content name the prompt names for `by` in `locale` (the item lying there, the site's
## recipe, the creature), or "" for none. Asked of the owner, this node's parent, which names its
## own content once per kind; kinds that are Interactables themselves override it.
func prompt_target(by: Node, locale: String) -> String:
	var owner_node := get_parent()
	# la-balsa-con-nombre: an owner with several of these names each apart.
	if owner_node != null and owner_node.has_method(&"prompt_target_at"):
		return owner_node.call(&"prompt_target_at", self, locale)
	if owner_node != null and owner_node.has_method(&"prompt_target"):
		return owner_node.call(&"prompt_target", by, locale)
	return ""


## no-te-cabe (crafting-inventory "A full bag says so"): the item a use by `by` would put in their bag now,
## or &"" for none. The prompt reads it to say when the bag has no room. Asked of the owner, this node's
## parent; kinds that are Interactables themselves override it.
func bag_item(by: Node) -> StringName:
	var owner_node := get_parent()
	if owner_node != null and owner_node.has_method(&"bag_item"):
		return owner_node.call(&"bag_item", by)
	return &""


## suelta-algo: the weight of what is tied up inside that item (a sealed bundle lying on the ground).
func bag_heft() -> float:
	var owner_node := get_parent()
	return float(owner_node.call(&"bag_heft")) if owner_node != null and owner_node.has_method(&"bag_heft") else 0.0


## no-te-cabe: whether that item is water drawn here in cups, which a player with no room for the cup
## drinks on the spot (the well, the rain catcher, the still).
func pours() -> bool:
	var owner_node := get_parent()
	return owner_node != null and owner_node.has_method(&"pours") and owner_node.call(&"pours") == true


## The player this interactable stands for, whose name tag the prompt clears, or null. Kinds that
## stand for a player override it: a downed player's drag handle, the crossing's pull handle on its
## swimmer. (Typed as Node2D and never naming PlayerBody here: the player's scene holds a kind of
## Interactable, and scenes that load this script load early.)
func prompt_player() -> Node2D:
	return null
