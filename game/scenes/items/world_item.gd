class_name WorldItem
extends Node2D
## An item lying on the ground (crafting-inventory "Pick-up"). Interacting applies on the host
## (the player's interaction runs there): what fits goes in the player's inventory, the rest
## stays. Set item_id and count before it enters the tree. Its Look child draws it (art-pass,
## `art_view`).
##
## An item whose `conceal_radius_tiles` is above 0 lies concealed (secret-cay "Concealment",
## "Shimmer", "Concealed pick-up hold"): every peer works out alone, from the player positions it
## already has, whether any player is within that radius. Until one is, its look draws nothing but
## a short shimmer every shimmer period, from this item's own phase. Taking it needs the tuning's
## hold. Concealment never hides it from the host's pick-up rules.

## The host took it: `by` picked up `item_id` (emitted before it leaves).
signal taken(by: PlayerBody, item_id: StringName)

const DRAWN_NORMAL: StringName = &"normal"
const DRAWN_SHIMMER: StringName = &"shimmer"
const DRAWN_NOTHING: StringName = &"nothing"
const TILE_PX: float = 16.0
## The longest harvest hold a spawn message may carry (a client receives it).
const MAX_HARVEST_HOLD_S: float = 30.0
## loot-fling (Don't Starve Together's loot that flies out of a kill): an item spawned with a
## `fly_from` is drawn flying from there to where it lies, in an arc this long and this high. A
## longer throw than FLY_MAX_PX is not drawn (a client receives it). Drawing only: the item lies
## where it lies, and can be taken, from the first frame; whoever is at this screen is offered it once it
## is drawn (PickupHandle).
const FLY_S: float = 0.35
const FLY_HOP_PX: float = 10.0
const FLY_MAX_PX: float = 128.0
## las-manos-en-la-obra D2: a weapon thrown from the hand goes flat and fast instead, as far as it reaches,
## once the arm has swung; what is set down drops from the hands with hardly a hop.
const THROW_S: float = 0.12
const LOW_HOP_PX: float = 2.0
## de-la-mano-al-sitio: from a bent body's low hand to the ground it is not far.
const LAY_S: float = 0.25
## que-se-vea-el-pescao: whoever walks on takes that hand with them, no farther than anybody runs in that time.
const HAND_GOES_PX: float = 40.0
## que-se-vea-el-pescao: where a standing figure's face ends, from its feet; the top of an icon that lies there; how far to
## a side one is clear of the other; and under every body, over the ground.
const CHIN_PX: float = -13.0
const ICON_TOP_PX: float = -11.0
const CLEAR_PX: float = 15.0
const BEHIND_Z: int = -1
const THROW_MAX_PX: float = 160.0
## el-bote (Don't Starve Together's loot that bounces once where it lands): a thrown item hops
## this high again, this long, as it lands, in whole pixels. Drawing only.
const BOUNCE_S: float = 0.14
const BOUNCE_PX: float = 3.0
## The synchronizer the session adds to each pick-up it spawns (`attach_sync`).
const SYNC_NAME: StringName = &"CountSync"

@export var item_id: StringName = &""
@export var count: int = 1
## tuning-pass-1 "Harvest holds": seconds interact is held to take it (a lobster out of its trap,
## rope cut off the empty raft); 0 is a press. Set by the session's spawn before it enters the tree.
var harvest_hold_s: float = 0.0
## Uses a tool still has; -1 means a fresh one.
var uses_left: int = -1
## los-restos, host: seconds of freshness a stack that spoils still has (what came ashore from a
## wrecked raft's cajón); -1 means a fresh one.
var spoil_left_s: float = -1.0
## suelta-algo: a player set it down: it was picked up before, so taking it again has no pick-up effects,
## and, on the host, what spoils goes on spoiling where it lies.
var set_down: bool = false
## suelta-algo, host: the stacks inside a sealed bundle lying here; every peer knows their weight.
var bundle: Array[InventorySlot] = []
var heft: float = 0.0
## suelta-algo, host: how fast food spoils tied up in it, against loose food.
var bundle_pace: float = 1.0
## The secret tuning: shimmer timing and the concealed pick-up hold.
var tuning: SecretTuning = SecretTuning.standard():
	set(value):
		tuning = value
		_apply_hold()
## Seconds added to this item's clock before its shimmer is timed; set from its name when it
## enters the tree, so pieces do not blink together. Peers need not agree on it.
var shimmer_phase_s: float = -1.0
## The item lies concealed (its reveal radius is above 0).
var concealed: bool = false
## A player is within the reveal radius now, on this peer.
var revealed: bool = false

## loot-fling: where its flight starts (session coordinates); INF: it was not thrown.
var fly_from: Vector2 = Vector2.INF
## de-la-mano-al-sitio: the low hand it goes down from instead, on the side that whoever let go of it faces on this
## peer (session coordinates; INF: nobody did). `fly_from` stays what the host said, for whoever listens.
var low_hand: Vector2 = Vector2.INF
## que-se-vea-el-pescao: whose hand that is, on this peer, and on which side of them, until it is behind them (null: nobody's).
var giver: PlayerBody = null
var giver_way: Vector2i = Vector2i.DOWN
## la-gente-tambien: how high over that spot the hands are that it leaves (0: it comes from the ground). Drawing only.
var hand_px: float = 0.0
## loot-fling: seconds of flight left (0: on the ground).
var fly_left_s: float = 0.0
## el-bote: seconds of the landing hop left (0: lying still).
var bounce_left_s: float = 0.0
## las-manos-en-la-obra: it is a weapon thrown from a hand; and seconds it still waits, unseen, for the swing
## that threw it or knocked it loose to land (-1: not asked yet).
var thrown: bool = false
var _wait_s: float = -1.0
var _streak: ThrowStreak = null
## lo-que-el-ciclon-se-lleva: on this peer the sea is still drawn over it (StormFinds): neither drawn nor offered.
var under_sea: bool = false:
	set(value):
		under_sea = value
		if is_instance_valid(look):
			look.visible = not value
# que-se-vea-el-pescao: where the hand was as it let go; and whether it goes by behind whoever that was.
var _hand_was: Vector2 = Vector2.ZERO
var _is_behind: bool = false

var _radius_tiles: float = 0.0
var _clock_s: float = 0.0

@onready var interactable: Interactable = $Interactable
## Drawing only (art_view): a run with art stripped leaves a plain node here, which ignores what is
## set on it.
@onready var look: Node2D = $Look


func _ready() -> void:
	interactable.interacted.connect(_on_interacted)
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	_radius_tiles = item.conceal_radius_tiles if item != null else 0.0
	concealed = _radius_tiles > 0.0
	if shimmer_phase_s < 0.0:
		shimmer_phase_s = float(hash(String(name)) & 0xffff) / 65536.0 * tuning.shimmer_period_s
	_apply_hold()
	set_physics_process(false)
	thrown = not set_down and fly_from.is_finite() and is_thrown_kind(item)
	_hand_was = low_hand
	if low_hand.is_finite() or (fly_from.is_finite() and fly_from.distance_to(position) <= (THROW_MAX_PX if thrown else FLY_MAX_PX) and fly_from != position):
		fly_left_s = flight_s()
		if not low_hand.is_finite():
			# cada-golpe-a-su-tiempo: after the arms that swing (SwingArc), as what is left of an animal (FallenLook): what
			# a blow lets go of leaves the one in the frame in which it is seen on its way here.
			process_priority = 1
		if thrown:
			_streak = ThrowStreak.trail(look, fly_from - position)
	step(0.0)


## Adds the synchronizer that sends the count from the host to every client: with the spawn, so a
## joiner sees what is left, and on each change, so a take that leaves some behind (a full bag), a
## crab's or a gull's theft and a piece burnt on the ground reach everyone (el-faro: the garden's
## two mangoes read 1 on the host and 2 on every client). The session does it for the pick-ups it
## spawns, so an item outside a session has none.
func attach_sync() -> void:
	if get_node_or_null(NodePath(String(SYNC_NAME))) != null:
		return
	var config := SceneReplicationConfig.new()
	var path := NodePath(".:count")
	config.add_property(path)
	config.property_set_spawn(path, true)
	config.property_set_replication_mode(path, SceneReplicationConfig.REPLICATION_MODE_ON_CHANGE)
	var sync := MultiplayerSynchronizer.new()
	sync.name = SYNC_NAME
	sync.replication_config = config
	add_child(sync)


func _process(delta: float) -> void:
	step(delta)


func _physics_process(delta: float) -> void:
	age(delta)


## suelta-algo, host: a player set down `stack` here: it lies as it was in the bag.
func hold_stack(stack: InventorySlot, from: Inventory) -> void:
	uses_left = stack.uses_left
	spoil_left_s = stack.spoil_left_s if from.spoils(stack.item_id) else -1.0
	bundle = stack.bundle
	bundle_pace = from.bundle_pace(stack.item_id)
	set_physics_process(spoil_left_s > 0.0 or not bundle.is_empty())


## Host: what this pick-up has, for whoever carries it somewhere else (`carried_in` on the new one).
func carried_out() -> Dictionary:
	return {"count": count, "uses_left": uses_left, "spoil_left_s": spoil_left_s, "set_down": set_down}


func carried_in(kept: Dictionary) -> void:
	uses_left = kept["uses_left"]
	spoil_left_s = kept["spoil_left_s"]
	set_down = kept["set_down"]
	set_physics_process(set_down and spoil_left_s > 0.0)


## suelta-algo, host: `delta` seconds of freshness pass for what was set down here, at the pace it had in
## the bag (a sealed bundle's own), so the ground is no icebox.
func age(delta: float) -> void:
	if spoil_left_s > 0.0:
		spoil_left_s = maxf(spoil_left_s - delta, 0.0)
	if bundle.is_empty():
		return
	for inner: InventorySlot in bundle:
		Spoilage.advance(GameState.content.get_entry(&"items", inner.item_id) as ItemData, inner, delta * bundle_pace)


## Advances this item's clock by `delta` and works out what it draws now.
func step(delta: float) -> void:
	_clock_s += delta
	if giver != null or _is_behind:
		_go_with_giver()
	_fly(delta)
	if not concealed:
		return
	revealed = _player_within()
	look.set(&"concealed", not revealed)
	look.set(&"shimmer", shimmering())


## Whether `item` is a thrown weapon that lands: out of a hand it goes fast and straight.
static func is_thrown_kind(item: ItemData) -> bool:
	return item != null and item.weapon_class == ItemData.WeaponClass.THROWN and item.throw_mode == ItemData.ThrowMode.LANDS


## Seconds its flight takes.
func flight_s() -> float:
	return THROW_S if thrown else LAY_S if low_hand.is_finite() else FLY_S


## loot-fling: where the look is drawn now, from where it lies: on the arc while flying, else zero.
func fly_offset() -> Vector2:
	if fly_left_s <= 0.0:
		if bounce_left_s <= 0.0:
			return Vector2.ZERO
		return Vector2(0.0, -roundf(sin(PI * (1.0 - bounce_left_s / BOUNCE_S)) * BOUNCE_PX))
	var t: float = 1.0 - fly_left_s / flight_s()
	if low_hand.is_finite():
		# que-se-vea-el-pescao: down first and then across, so that who walks over it has it by their feet by then.
		return ((low_hand - position) * Vector2(1.0 - t, (1.0 - t) * (1.0 - t)) - Vector2(0.0, hand_px * (1.0 - t))).round()
	var out_of: Vector2 = fly_from
	var low: bool = thrown or set_down
	return ((out_of - position) * (1.0 - t) + Vector2(0.0, -sin(PI * t) * (LOW_HOP_PX if low else FLY_HOP_PX) - hand_px * (1.0 - t))).round()


## bicho-que-se-ve-venir: whether this peer draws it by now: what a swing knocked loose comes with the blow, and what
## the storm leaves once the sea has run off it (StormFinds), and what the sea takes until it has gone under (TideTakes).
func is_seen() -> bool:
	return not under_sea and (fly_left_s <= 0.0 or low_hand.is_finite() or (_wait_s if _wait_s >= 0.0 else _asked_wait_s()) <= 0.0)


## la-mar-llega-primero: whether the sea has got to it on this peer: it goes down (TideTakes) or is under. What burns on
## it is out then (LightSpot.drowned).
func in_sea() -> bool:
	var sunk: Variant = look.get(&"sunk") if is_instance_valid(look) else null
	return under_sea or (sunk is int and sunk > 0)


# que-se-vea-el-pescao: the hand it leaves goes on with whoever walks on. Of one who wades little more than the head is out,
# and what floats before them would go over their face: they go by before it, until they are past it or stand still.
func _go_with_giver() -> void:
	if not is_instance_valid(giver) or not giver.is_inside_tree():
		giver = null
		_is_behind = false
		look.z_index = 0
		return
	low_hand = _hand_was + (PutFly.low_hand_of(giver, giver_way) - _hand_was).limit_length(HAND_GOES_PX)
	var figure := giver.get_node_or_null(^"Look") as PlayerLook
	var feet: Vector2 = giver.position + giver.drawn_off
	var is_before: bool = position.y >= giver.position.y and absf(position.x - feet.x) < CLEAR_PX
	var over_face: bool = is_before and figure != null and position.y + ICON_TOP_PX < feet.y + CHIN_PX + figure.hands_drop()
	_is_behind = over_face and figure.facing.moving()
	look.z_index = BEHIND_Z if _is_behind else 0
	if fly_left_s <= 0.0 and bounce_left_s <= 0.0 and not _is_behind:
		giver = null


# las-manos-en-la-obra D1: how long the swing under way still holds what it will let go of here.
func _asked_wait_s() -> float:
	var frame := get_parent() as Node2D
	var out_of: Vector2 = frame.to_global(fly_from) if frame != null else fly_from
	return SwingArc.until_thrown(self, out_of) if thrown else SwingArc.until_blow(self, out_of)


# las-manos-en-la-obra D1: whether it is still in the hand, or in the creature, that the swing under way will
# let it out of: the swing is drawn a moment after the hit, and what it frees comes with the blow.
func _held_back(delta: float) -> bool:
	# cada-golpe-a-su-tiempo: asked in each frame, as FallenLook asks: with a clock of its own it was seen later than the
	# blow after a long frame, and sooner when a friend's blow beside it held the animal up.
	if _wait_s != 0.0 and delta > 0.0:
		_wait_s = _asked_wait_s()
	look.visible = _wait_s <= 0.0
	return _wait_s > 0.0


func _fly(delta: float) -> void:
	if fly_left_s > 0.0:
		if not low_hand.is_finite() and _held_back(delta):
			return
		fly_left_s = maxf(0.0, fly_left_s - delta)
		if fly_left_s <= 0.0:
			bounce_left_s = BOUNCE_S
			if _streak != null:
				_streak.queue_free()
	elif bounce_left_s > 0.0:
		bounce_left_s = maxf(0.0, bounce_left_s - delta)
	else:
		return
	look.position = fly_offset()


## Whether the concealed item shows its shimmer now.
func shimmering() -> bool:
	if not concealed or revealed or tuning.shimmer_length_s <= 0.0 or tuning.shimmer_period_s <= 0.0:
		return false
	return fposmod(_clock_s + shimmer_phase_s, tuning.shimmer_period_s) < tuning.shimmer_length_s


## What this peer draws for it now: DRAWN_NORMAL, DRAWN_SHIMMER or DRAWN_NOTHING.
func drawn_state() -> StringName:
	if not concealed or revealed:
		return DRAWN_NORMAL
	return DRAWN_SHIMMER if shimmering() else DRAWN_NOTHING


## The interact prompt names the item lying here.
func prompt_target(_by: Node, locale: String) -> String:
	var item := GameState.content.get_entry(&"items", item_id) as ItemData
	# fruta-roja: an unknown plant is named by its run's look until its party knows it.
	return PlantLooks.shown_name(item, self, locale)


## no-te-cabe: what a pick-up puts in the bag.
func bag_item(_by: Node) -> StringName:
	return item_id if count > 0 else &""


## suelta-algo: the weight of what is tied up inside it.
func bag_heft() -> float:
	return heft


func _apply_hold() -> void:
	if interactable != null:
		interactable.hold_time_s = maxf(tuning.concealed_pickup_hold_s, harvest_hold_s) if concealed else harvest_hold_s


# Any player in play within the reveal radius, by straight-line distance in tiles: the session's
# players (host-simulated on the host, interpolated on a client), or every player without one.
func _player_within() -> bool:
	var reach_px: float = _radius_tiles * TILE_PX
	for player: PlayerBody in _players():
		if player.left_island:
			continue
		if player.global_position.distance_to(global_position) <= reach_px:
			return true
	return false


func _players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	var session := CoopSession.of(self)
	if session != null:
		for peer_id: int in session.peer_ids():
			var player := session.body(peer_id)
			if is_instance_valid(player):
				found.append(player)
		return found
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.GROUP):
		if node is PlayerBody:
			found.append(node as PlayerBody)
	return found


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null:
		return
	# suelta-algo: a sealed bundle goes back in the bag whole.
	var took: int = 0
	if not bundle.is_empty():
		took = 1 if player.inventory.add_bundle(item_id, bundle) else 0
	else:
		took = player.inventory.add(item_id, count, uses_left, spoil_left_s)
	if took <= 0:
		return
	var item := player.inventory.item_for(item_id)
	# fruta-roja: a touch that lands (the guao's burn on a bare hand) names the plant.
	var touched: bool = false
	var effects: Array[EffectData] = []
	if not set_down:
		effects = item.pickup_effects
	for effect: EffectData in effects:
		# la-luz-de-caridad: an effect of any kind lands only while its own conditions hold (the letter's
		# flag, for one nobody gave).
		if not effect.conditions.is_empty() and not ConditionCheck.all_hold(effect.conditions, player):
			continue
		touched = true
		EffectApplier.apply(effect, player, null)
	if touched and PlantLooks.is_plant(item):
		IdentifyKeeper.name_for(player, item.id)
	# la-practica: a catch harvested out of its trap (a pick-up with a hold) is Pesca practice.
	if harvest_hold_s > 0.0 and PracticaTuning.standard().trap_catches.has(item_id):
		Practica.award(player, DataEnums.Skill.FISHING, PracticaTuning.TRAP_CATCH)
		if PracticaTuning.standard().water_catches.has(item_id):
			Fechorias.tally(player, Fechorias.Deed.FISHED)
	# el-recogido: every peer draws it flying into the taker's hands.
	var session := CoopSession.of(self)
	if session != null:
		session.show_take(item_id, global_position, player)
	count -= took
	if count <= 0:
		interactable.enabled = false
		taken.emit(player, item_id)
		queue_free()
