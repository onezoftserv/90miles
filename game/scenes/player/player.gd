class_name PlayerBody
extends CharacterBody2D
## A player's body. It applies the MovementModel to the current MoveIntent with 16 px tiles
## and spends the energy the model asks for. It never reads Input: PlayerInput (local) or
## coop-networking (remote) sets `intent`. On the host it also ticks its SurvivalMeters and
## follows their downed state.

## la-piedra: the body fell off a cliff (on the host as it steps the body; on every other peer when
## the host tells it).
signal fell
## dicho-a-tiempo: the creature `thief` took one `item_id` out of the bag (on the host as it happens; on
## the robbed player's own peer when the host tells it).
signal robbed(item_id: StringName, thief: StringName)
## lo-que-pico: what a finished try at fishing by hand came to when no fish went in the bag, as the key
## of its line (HandWork.CATCH_LINES); on the host as it happens, on the fisher's own peer when told.
signal fished(line_key: StringName)
## primero-el-remiendo: what this player's press put in a build site or a raft's job, by item id, or nothing when
## they had nothing it needs; on the host as it happens, on their own peer when told.
signal fed_site(units: Dictionary[StringName, int])
## los-recuerdos-hablan: a keepsake this player carries did its work for the first time this run, where nothing
## else would show it; on the host as it happens, on the player's own peer when told.
signal keepsake_acted(id: StringName)

## Every player body, for teammate checks.
const GROUP: StringName = &"players"
## Lit fires (Node2D) join this group; one within the company radius keeps a player company at
## night. crafting-inventory's Fire joins it while lit.
const FIRE_GROUP: StringName = &"lit_fires"
## Finished structures that routes and conditions look up by their `recipe_id` meta.
const STRUCTURE_GROUP: StringName = &"built_structures"
const TILE_SIZE: float = 16.0
## la-cama: `rest_state` of a player asleep in a bed (RestKeeper.State.BED, named here by value so the
## player's script never loads the world's keeper; a test holds the two equal).
const REST_BED: int = 3
## el-domino: `rest_state` of a player at the dominoes table (RestKeeper.State.DOMINO, by value too).
const REST_TABLE: int = 4
## la-gente-se-mueve: `rest_state` of a player asleep where they sat down: a siesta, the night, the wait in
## the shade (RestKeeper.State.SIESTA, SLEEP and WAIT, by value too).
const REST_SIESTA: int = 1
const REST_SLEEP: int = 2
const REST_WAIT: int = 5
## en-la-cosa: the ones with the eyes closed: every rest but the dominoes table (`is_asleep`).
const ASLEEP: Array[int] = [REST_SIESTA, REST_SLEEP, REST_BED, REST_WAIT]
## la-piedra: no step of the body's own this frame (down, captive or dragged).
const NO_STEP: Vector2i = Vector2i(-(1 << 20), -(1 << 20))
## el-bote: a remainder laid at the feet is drawn dropping from the hands, this far up.
const HANDS_PX: Vector2 = Vector2(0.0, -10.0)
## Leeway beyond the picker's reach before a timed press is dropped.
const REACH_SLACK_PX: float = 2.0
## How far a held press, a use on a teammate or a request at a bench or a site reaches: the
## picker's reach and the slack. The host and the HUD read this one number.
const HOLD_REACH_PX: float = InteractionPicker.REACH_PX + REACH_SLACK_PX

## What this player wants to do now. Set by PlayerInput, tests or the network.
var intent: MoveIntent = MoveIntent.new()
## Ground and current under the body. Replaced by the island once it exists.
var terrain: TerrainQuery = TerrainQuery.new()
## Clock and weather for the meters. Replaced by weather-daynight once it exists.
var climate: ClimateState = ClimateState.new()
var model: MovementModel = MovementModel.new()
var movement_state: MovementStep.Move = MovementStep.Move.WALK
var stealth_state: MovementStep.Stealth = MovementStep.Stealth.VISIBLE
## Host (guardacostas-stealth): the spot meter, stepped once per physics tick by the island's
## PatrolWatch across every boat. The network group sends `spot_fraction()` as net_spot.
var spot_meter: SpotMeter = SpotMeter.new()
## Every peer: the spot meter's fraction as this peer shows it (0 to 1), the open eye's fill. The host
## writes it from `spot_fraction()` each tick, a client takes it from the host's net_spot.
var spot_shown: float = 0.0
## True when this body belongs to the local peer: it gets the camera and local input.
## Set before the body enters the tree.
@export var local_player: bool = true
## Downed players cannot act; a teammate can drag them (DragHandle). Follows the meters'
## downed state; a dead player stays down and cannot be dragged.
var downed: bool = false
## The player left the island by a route (escape-routes): hidden, not simulated, not ticked.
var left_island: bool = false
## te-llevan-preso: out of play (left_island) and still drawn: the coast guard is taking them to its launch. Only what
## draws them, and the step their soldier leads them by, asks it. IslandArrival sets it, on every peer.
var led_away: bool = false
## la-orilla-del-mapa (player-movement "The edge of the map"): where this body's own steps may take it, in
## world pixels: the island's or the crossing's ground less half a tile, so it never leaves the picture.
## No size (a scene that sets none) holds nobody.
var room: Rect2 = Rect2()
## la-piedra (player-movement "Falling off a cliff"): the falls off a cliff this body has taken. The
## host counts them as it steps the body; every other peer hears of each from the host (a client's
## replayed steps never count one twice). The HUD's notice reads the local body's.
var falls: int = 0
## A tied-down rider (crossing) cannot move but still interacts.
var pinned: bool = false
## el-cocodrilo: a creature holds this body (the boa, the crocodile): it cannot move but may mash to get
## free. The host sets it (`set_gripped`), clients take it from the host's capture code, so a held
## client predicts no step of its own and its HUD shows the mash.
var gripped: bool = false
## Host (guardacostas-capture "Captives"): a captured player cannot move, use, craft or pick up; they
## keep quick chat and their meters run. Their soldier leads them by the drag handle's dragger at drag
## speed, or they sit in the dinghy, or ride aboard the boat that hauled them (`captive_aboard`, never
## freed). CaptureRules sets it.
var captive: bool = false
var captive_aboard: bool = false
## Host (guardacostas-capture "Taken captives"): a captive the squad took while a teammate was free. Out
## of play like a rider on the next shore (left_island) until the party next lands.
var taken: bool = false
## A HUD panel holds the interact button (inventory-hud's crafting list, until interact is let go
## after it closes): the local intent carries no interact press meanwhile.
## la-mano-ocupada: true while any window holds it (`hold_interact`), so one window letting go never
## frees a press another still needs; a window freed while holding it no longer counts. Read only.
var hud_holds_interact: bool:
	get:
		return _interact_holders.keys().any(func(id: int) -> bool: return is_instance_id_valid(id))
var _interact_holders: Dictionary[int, bool] = {}
## sin-apretar: this peer's HUD says so while what the local interact press began still goes on (a hold
## that fills, a site being built, a drag), so one press of it can stay down (PlayerInput.one_press).
var hud_keeps_press: bool = false
## suelta-al-caer: and that it is work that lasts as long as the button (a paddle, a drag, a fish on the
## line), not a hold that fills and is done.
var hud_press_lasts: bool = false
## The run menu is open on this peer in co-op (coop-networking "Pause", run-menu design D2): the
## local intent moves, runs and interacts with nothing, and keeps the last intent's crouch.
var menu_holds_input: bool = false
## Scales the energy swimming spends: 0 where the crossing pays its own pace drain instead.
var swim_energy_factor: float = 1.0
## The look slot (0-3) the host gave this body in its spawn payload (art-pass "Player look slots"):
## its clothing colour and look. A plain field, never replicated; set before the body enters the
## tree. Solo is slot 0.
var look_slot: int = 0
## camina-parejo: how far from its place this peer draws the body, in pixels. Only the host's copy of a
## friend from another house has any (PlayerNet): their steps come unevenly over the line, the body takes
## them as they come, and the figure walks evenly. Drawing only; every rule reads the body's own place.
var drawn_off: Vector2 = Vector2.ZERO
## la-pinta: the look this player picked (Pinta, "" for the slot's own), from the spawn data on
## every peer. Drawing only.
var pinta: String = ""
## The background this player plays (a BackgroundData id), read by the persuasion check
## (guardacostas-capture, ConditionData BACKGROUND_PRESENT). Empty until the backgrounds change ships
## a way to pick one; host state, never sent.
var background_id: StringName = &""
## los-recuerdos: the keepsakes this player brought into the run (host state, set once by
## Recuerdos.equip).
var keepsake_ids: Array[StringName] = []
## los-recuerdos-hablan: the keepsakes that have said so this run (`hear_keepsake`).
var keepsakes_heard: Array[StringName] = []
## te-conozco: NPC id -> the runs before this one in which this player met them (host state, set once
## from their profile, Conocidos), read by a RETURNING condition.
var known_by: Dictionary[StringName, int] = {}
## en-la-cosa: NPC id -> the runs before this one that landed with them aboard (host state, set once from this
## player's profile beside `known_by`, Conocidos), read by a LANDED_WITH condition.
var landed_with: Dictionary[StringName, int] = {}
## nadie-empieza-de-cero: what people told this player in the runs before, each line's number -> its place, 1 for the
## one heard longest ago (host state, set once from their profile, YaDicho), read by NpcTalk.
var heard_before: Dictionary[int, int] = {}
## los-puntos: the profile's boosts are on this player this run (host state, set once).
var boosts_applied: bool = false
## los-puntos: the downed seconds the boosts add (Experiencia.apply_to adds them to the level's).
var boost_downed_s: float = 0.0
var interaction_hold: InteractionHold = InteractionHold.new()
## faena-ajena: this player's timed hold as the host last sent it (PlayerNet.net_work), on a client.
## Drawing only; the host and a solo player read `interaction_hold` itself.
var work_shown: WorkShown = WorkShown.new()
## tool-verbs (player-movement "The tool in hand"): the inventory slot whose item is in hand, the
## one selected on this player's strip; -1 for none (a body with no HUD). The host's copy comes from
## `CoopSession.request_hold`; it decides the verb, the hold and the wear of an interaction.
var held_slot: int = -1
## lo-pesao (player-movement "Heavy loads"): both hands are on a heavy find. The island's HeavyLoads
## keeper sets both on every peer from who carries what: with heavy hands a player never runs and
## uses no item, and moves at `heavy_factor` of their own speed (a lone carrier's slow share).
var heavy_hands: bool = false
var heavy_factor: float = 1.0
## False once coop-networking drives the body: PlayerNet then steps it per intent (host),
## predicts it (owning client) or draws it from host states (other clients).
var auto_advance: bool = true
## rest-and-sleep: 0 on their feet, 1 in a siesta, 2 asleep at night (RestKeeper's states); la-cama: 3
## asleep in a bed (REST_BED); el-domino: 4 at the dominoes table (REST_TABLE). The island's RestKeeper
## writes it on every peer; a resting body lies still like a tied-down rider.
var rest_state: int = 0
var _interact_was_held: bool = false
## la-orilla: out of energy in the water: floats, strokes ignored, until it has its breath back.
var winded: bool = false
## quien-cae-suelta: the last step they took of themselves (px/s). What carries them is in `velocity` too and never here:
## the weather's push, the current under one with no strength to swim, a friend who drags them. The side a body faces
## for what it lets go of (LightKeeper), and whether it stands still (ApuntesKeeper), are asked of this one.
var own_step: Vector2 = Vector2.ZERO

@onready var meters: SurvivalMeters = $SurvivalMeters
@onready var camera: Camera2D = $Camera
@onready var player_input: PlayerInput = $PlayerInput
@onready var drag_handle: DragHandle = $DragHandle
@onready var net: PlayerNet = $PlayerNet
@onready var inventory: Inventory = $Inventory
@onready var crafter: Crafter = $Crafter
@onready var free_handle: FreeHandle = $FreeHandle


## la-mano-ocupada: window `by` holds the interact press until it calls `release_interact`.
func hold_interact(by: Node) -> void:
	_interact_holders[by.get_instance_id()] = true


func release_interact(by: Node) -> void:
	_interact_holders.erase(by.get_instance_id())


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	refresh_local()
	add_to_group(GROUP)
	meters.at_sea_source = _departed
	inventory.overflowed.connect(_on_inventory_overflowed)
	meters.downed_changed.connect(set_downed)
	meters.last_stand_changed.connect(_on_last_stand_changed)
	meters.died.connect(_on_died)
	meters.effect_due.connect(_on_effect_due)
	free_handle.interacted.connect(_on_free_handle_used)
	ScreenShake.attach(self)


func _physics_process(delta: float) -> void:
	if auto_advance:
		advance(delta)
	# Once per host frame, after this frame's movement: PlayerNet may have advanced the body once
	# per queued intent, or not at all while a client's intents stall.
	_tick_meters(delta)


# Meters are host state: only the host ticks them, and clients show what it replicates. The
# energy a client's movement spends in advance() is local prediction that PlayerNet reconciles.
func _tick_meters(delta: float) -> void:
	# salpreso: carried food spoils on the host wherever the body is, at sea too.
	if is_inside_tree() and multiplayer.is_server():
		inventory.spoil(delta)
	if left_island or not is_inside_tree() or not multiplayer.is_server():
		return
	# Solo: nobody else alive in the run (a one-player run or the last one alive), so health 0
	# kills instead of waiting for a revive nobody can give.
	meters.solo = not _has_living_teammate(INF)
	crafter.advance(delta)
	# equipment: a squall takes a worn yarey hat (into the sea; one in the bag stays).
	Equipo.blow_off(inventory, climate.weather_id)
	meters.tick(delta, _meter_context())


## mijo-y-mija: this player's look is a woman's, so what is said to, by and about her is too.
func is_woman() -> bool:
	return Pinta.is_woman(pinta, look_slot)


## One simulation step from the current intent. Interactions run only where the world is
## authoritative (the host, or offline); a client predicting its own player passes false.
func advance(delta: float, with_interaction: bool = true) -> void:
	# te-llevan-preso: whoever is caught while the scene plays goes on behind their soldier.
	if left_island and not (led_away and captive):
		return
	var result: MovementStep
	# la-piedra: the cell a step of its own starts from; none while down, captive or dragged.
	var stepped_from := NO_STEP
	# el-ciclon D5: the weather's push on a body standing out in it, in tiles a second.
	var wind := Vector2.ZERO
	if captive:
		free_handle.refresh()
	if downed or captive:
		if with_interaction:
			_interact_was_held = false
			interaction_hold.update(false, delta, self, null)
		result = _dragged_step(delta)
	else:
		if with_interaction and rest_state != 0:
			# primero-lo-que-pasa: who rests holds nothing, and a press that is down as they get up is spent. (What goes on by
			# itself after a tap, at a bench or on a fire, goes on beside them: RestForecast counts it.)
			_interact_was_held = true
			interaction_hold.update(false, delta, self, null)
		elif with_interaction:
			_update_interaction(delta)
		var cell := cell()
		stepped_from = cell
		_update_winded(cell)
		var step_intent: MoveIntent = MoveIntent.create(Vector2.ZERO, false, false, intent.interact_held) if pinned or gripped or rest_state != 0 or winded else intent
		if heavy_hands:
			step_intent = MoveIntent.create(step_intent.direction, false, step_intent.crouch, step_intent.interact_held)
		result = model.step(terrain.terrain_at(cell), terrain.current_at(cell), meters.energy, step_intent, delta, meters.speed_factor() * (heavy_factor if heavy_hands else 1.0) * _float_factor(cell) * _worn_speed_factor(cell) * _trail_factor(cell), terrain.is_shaded(cell))
		var swimming: bool = result.movement == MovementStep.Move.SWIM or result.movement == MovementStep.Move.DIVE
		meters.spend_energy(result.energy_spent * (swim_energy_factor if swimming else 1.0))
		wind = StormExposure.push(climate, terrain, cell, storm_out_in_it())
	movement_state = result.movement
	stealth_state = result.stealth
	var carried: bool = downed or captive or (result.movement == MovementStep.Move.FLOAT and not TerrainQuery.stands_in(terrain.terrain_at(stepped_from)))
	own_step = Vector2.ZERO if carried else result.velocity * TILE_SIZE
	velocity = (result.velocity + wind) * TILE_SIZE
	_move(velocity * delta)
	_keep_in_room()
	if stepped_from != NO_STEP:
		_check_fall(stepped_from)


## en-la-cosa: whether this player lies with their eyes closed, on every peer.
func is_asleep() -> bool:
	return ASLEEP.has(rest_state)


## faena-ajena: how far along this player's timed hold is, 0 to 1, or -1 when none is under way. Where
## the world is authoritative (solo, the host) it is the hold itself; on a client, what the host sent. A
## craft at the bench is no hold and has no ring: the thing filling on the bench says it (MakingLook).
func work_fraction() -> float:
	var live: float = WorkShown.hold_fraction(interaction_hold, self)
	if live >= 0.0:
		return live
	return work_shown.fraction() if work_shown.prompt_id not in [BodyTask.BENCH, BodyTask.SITE] else -1.0


## The spot meter as a fraction of this player's spot time, 0 to 1 (the HUD's open eye).
func spot_fraction() -> float:
	return spot_meter.fraction(SpotMeter.stealth_bonus_s(SpotMeter.stealth_level_of(self), CompanionSkill.modifiers_near(self, ModifierData.Stat.PATROL_SPOT_TIME)))


## The camera and keyboard follow this body only on its own player's peer.
func refresh_local() -> void:
	var is_local: bool = local_player and is_multiplayer_authority()
	camera.enabled = is_local
	player_input.enabled = is_local


## coop-reconnect: this body now belongs to `peer_id`, a rejoined player's new peer.
func rebind(peer_id: int, net_role: PlayerNet.Role, send: Callable) -> void:
	net.rebind(peer_id, net_role, send)
	refresh_local()


## los-recuerdos-hablan: keepsake `id`, which this player carries, did its work: said once a run, and only by one
## that has words for it.
func hear_keepsake(id: StringName) -> void:
	if keepsakes_heard.has(id) or Recuerdos.acted_text(id).is_empty():
		return
	keepsakes_heard.append(id)
	keepsake_acted.emit(id)


## Host (CaptureRules): makes the body a captive led by `by` (a soldier), or one aboard the boat that
## hauled them (`aboard`), or frees it where it stands. Any press under way is dropped.
func set_captive(value: bool, by: Node2D = null, aboard: bool = false) -> void:
	captive = value
	captive_aboard = value and aboard
	model.reset()
	interaction_hold.cancel(self)
	_interact_was_held = false
	velocity = Vector2.ZERO
	if not downed:
		drag_handle.dragger = by if value and not aboard else null
	free_handle.refresh()


## Host: the captive sits in the dinghy at `at` (nobody leads them now).
func seat_captive(at: Vector2) -> void:
	if not downed:
		drag_handle.dragger = null
	global_position = at
	velocity = Vector2.ZERO
	model.reset()


## Host (el-cocodrilo): a creature takes hold of this body, or lets go of it.
func set_gripped(value: bool) -> void:
	pinned = value
	gripped = value


## The capture state PlayerNet sends: 0 none, 1 a captive, 2 a captive aboard the boat, 3 taken, 4 held
## by a creature.
func capture_code() -> int:
	if taken:
		return 3
	if captive:
		return 2 if captive_aboard else 1
	return 4 if gripped else 0


## Client: the host's capture state (the flags only: a taken player leaves play by the host's
## CaptureScene.take_out_of_play call, ordered with the travel that lands them again, so a late sync
## never holds a player who has landed).
func apply_capture_code(code: int) -> void:
	captive = code == 1 or code == 2
	captive_aboard = code == 2
	taken = code == 3
	gripped = code == 4


## Whether this body is a captive a teammate may free: led to the dinghy or sitting in it, never one
## aboard the boat or out of play.
func can_be_freed() -> bool:
	return captive and not captive_aboard and not left_island


# Host: a teammate's hold on the "Soltar" handle completed. The host checks the rule again (no soldier
# within the guard radius) and frees the captive where they stand.
func _on_free_handle_used(by: Node) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	if not can_be_freed() or not free_handle.usable_by(by) or free_handle.guard_near():
		return
	CaptureRules.release(self)


func set_downed(value: bool) -> void:
	downed = value
	model.reset()
	if value:
		# suelta-al-caer: whoever goes down lets go at once. A dropped player's body steps no more, so
		# nothing else would take its press off the teammate it dragged.
		interaction_hold.cancel(self)
		_interact_was_held = false
	# A captive (dropped while led or sitting in the dinghy) is nobody's to drag away.
	drag_handle.enabled = value and not captive
	if not value and not captive:
		drag_handle.dragger = null


# relleno-de-goma: a float worn on the body (the tube in hand) slows the body's own speed in water.
func _float_factor(at: Vector2i) -> float:
	return Flotador.swim_speed_factor(self) if TerrainQuery.is_water(terrain.terrain_at(at)) else 1.0


# equipment: what the body wears changes its own speed: fins in the water and on land, the life vest
# in the water (Equipo.speed_factor; a client predicts with the worn flags the host sent).
func _worn_speed_factor(at: Vector2i) -> float:
	return Equipo.speed_factor(self, TerrainQuery.is_water(terrain.terrain_at(at)))


# la-trocha-y-el-alicate: the machete's trail through the mangrove (TrochaKeeper.speed_factor; a client
# predicts with its copy of the trail and the tool in its own hand).
func _trail_factor(at: Vector2i) -> float:
	return TrochaKeeper.speed_factor(self, at, terrain.terrain_at(at))


# la-orilla (first-time player review, 2026-12-12): a swimmer who ran dry floated with the arrows held
# and never got a breather (a stroke is not "still"), so a newcomer could sit adrift for minutes. Now
# running dry in the water winds the body: it floats on the current, its strokes ignored, and gets its
# breath back (SurvivalTuning.winded_energy_per_s) up to the breather's cap, then swims again. Land
# ends it at once, and so do the shallows, where they stand and wade (donde-da-pie). Not on a crossing, which runs its own swim.
func _update_winded(at: Vector2i) -> void:
	var ground: DataEnums.Terrain = terrain.terrain_at(at)
	if not TerrainQuery.is_water(ground) or TerrainQuery.stands_in(ground) or _departed() or meters.tuning == null:
		winded = false
		return
	if meters.energy <= MovementModel.EXHAUSTED_EPSILON:
		winded = true
	elif winded and meters.energy >= minf(meters.tuning.breather_energy_cap, meters.energy_cap()) - 0.001:
		winded = false


## The terrain cell under the body.
func cell() -> Vector2i:
	return Vector2i(floori(position.x / TILE_SIZE), floori(position.y / TILE_SIZE))


## por-que-se-mueve: the same, for whoever says why a meter moves (MeterWhy), on every peer.
func meter_context() -> MeterContext:
	return _meter_context()


## lo-que-cuesta: whether crouching now would do nothing because this body, in an island's water, is too tired to
## go under, or ran dry and is still getting its breath back (`winded`).
func dive_refused() -> bool:
	if downed or terrain == null or _departed() or movement_state == MovementStep.Move.DIVE:
		return false
	return winded or MovementModel.too_tired_to_dive(terrain.terrain_at(cell()), meters.energy)


## What the meters need to know about this body right now.
func _meter_context() -> MeterContext:
	var here := cell()
	var context := MeterContext.new()
	context.phase = climate.phase
	context.midday = climate.midday
	context.sun_out = climate.direct_sun
	context.heat_factor = climate.heat_factor
	context.thirst_factor = climate.thirst_factor
	context.shaded = terrain.is_shaded(here)
	context.open_to_rain = context.shaded and not terrain.is_indoors(here)
	context.in_water = TerrainQuery.is_water(terrain.terrain_at(here))
	context.swimming = movement_state == MovementStep.Move.SWIM or movement_state == MovementStep.Move.DIVE
	# animo-auras: company, a lit fire and every place that lifts or sinks Ánimo are aura data.
	AnimoAuras.fill(context, self)
	context.crafting = crafter.is_crafting()
	context.lone = _is_lone()
	context.at_sea = _departed()
	# equipment: a worn hat takes a share off the sun's heat, the wetsuit adds some on land; the
	# wetsuit's swim thirst replaces the tuning's in the water.
	var where: ModifierData.Context = Equipo.ground(context.in_water)
	if context.at_sea and not context.in_water:
		where = ModifierData.Context.ABOARD_VESSEL
	context.heat_factor *= Equipo.factor(self, ModifierData.Stat.HEAT_GAIN, where)
	context.swim_thirst_factor = Equipo.set_value(self, ModifierData.Stat.SWIM_THIRST_FACTOR, ModifierData.Context.IN_WATER, -1.0)
	# empapao: rain overhead, and a fire to dry by once wet.
	context.raining = climate.rain
	context.drying_fire = meters.wetness > 0.0 and meters.soak != null and _near_lit_fire(meters.soak.fire_dry_tiles * TILE_SIZE)
	# el-respiro: a breather needs hands off the controls (a float on the current still counts).
	# float-breather: a dive is a swim under their own power even with no direction.
	context.winded = winded
	context.still = (intent.direction == Vector2.ZERO or winded) and not intent.interact_held and not downed and not captive and rest_state == 0 and movement_state != MovementStep.Move.DIVE
	context.downed_morale_drain_per_s = _downed_teammates() * PartyTuning.standard().downed_teammate_morale_per_s
	# el-ciclon D7: out in the hurricane, under no roof and in no dry pit.
	context.storm_harm_per_s = StormExposure.harm_per_s(climate, terrain, here, storm_out_in_it())
	# la-cama D3: asleep in a bed, the house looks after them: thirst and hunger hold.
	context.cared_for = rest_state == REST_BED
	return context


## el-ciclon D5-D7: whether this body stands out in the weather: on the island, on its feet, nobody's
## captive and not taken (the shelter of its cell is StormExposure's to read).
func storm_out_in_it() -> bool:
	return not (downed or captive or taken or left_island or meters.dead or _departed())


## coop-hands "The downed cost": how many of this player's teammates lie downed (not dead, not out
## of play) while this player stands. 0 for a player who is down themself, in a last stand, or in
## no session; solo there is nobody to count.
func _downed_teammates() -> int:
	if meters.downed or meters.last_stand or meters.dead:
		return 0
	var session := CoopSession.of(self)
	if session == null:
		return 0
	var count: int = 0
	for peer_id: int in session.peer_ids():
		var other := session.body(peer_id)
		if other != null and other != self and other.meters.downed and not other.meters.dead and not other.left_island and not other.taken:
			count += 1
	return count


## This player rides a crossing: they left the island by a route (the session's departures, the rule
## UsePlan refuses item use at sea by), or they walk on a crossing's sea under way in the session. Read
## by duck typing: naming the crossing's class here would preload its scene from the player's script.
# remainder-drop: host. What has no room in the bag is laid where the player stands. On a crossing
# there is no ground to lay it on: it goes over the side and floats beside the deck a while
# (lo-que-dice-la-mar; asked by name, as `_departed` reads the crossing).
func _on_inventory_overflowed(item_id: StringName, count: int, uses: int, spoil_left_s: float) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var session := CoopSession.of(self)
	if left_island or _departed():
		for child: Node in session.get_children() if session != null else []:
			if child.has_method(&"lay_afloat") and child.call(&"lay_afloat", self, item_id, count, uses, spoil_left_s):
				return
		return
	if session != null:
		var laid: WorldItem = session.spawn_pickup(item_id, count, position, 0.0, position + HANDS_PX, self)
		if laid != null:
			laid.uses_left = uses
			laid.spoil_left_s = spoil_left_s


## bota-algo: the crossing on whose deck this player rides now, by what it can do (naming its class here would
## preload its scene), or null: ashore, in the water, with no deck, or once it is over.
func aboard_of() -> Node:
	var session := CoopSession.of(self)
	for child: Node in session.get_children() if session != null else []:
		if child.has_method(&"has_on_deck") and child.call(&"has_on_deck", self):
			return child
	return null


func _departed() -> bool:
	var session := CoopSession.of(self)
	if session == null:
		return false
	if session.has_left(session.peer_of(self)):
		return true
	for child: Node in session.get_children():
		if child.has_method(&"body_of") and child.get(&"sea") == terrain and not child.get(&"finished"):
			return true
	return false


## Another player who is not dead (downed counts) and not waiting out of play, within `within_px`.
func _has_living_teammate(within_px: float) -> bool:
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		var other := node as PlayerBody
		# A rider waiting out of play on the next island is no company and no one to revive you.
		if other == null or other == self or other.meters.dead or other.left_island:
			continue
		if global_position.distance_to(other.global_position) <= within_px:
			return true
	return false


## a-solas: nobody else is in the run, nor was (el-que-quedo). A friend who is dead, has sailed ahead, has left the
## game or has not come back yet to a run kept for another day still counts, so nothing changes for a party while it
## thins out.
func _is_lone() -> bool:
	var session := CoopSession.of(self)
	if session != null and session.had_company:
		return false
	for node: Node in get_tree().get_nodes_in_group(GROUP):
		if node != self and node is PlayerBody and not node.is_queued_for_deletion():
			return false
	return true


## A lit fire within `within_px`.
func _near_lit_fire(within_px: float) -> bool:
	for node: Node in get_tree().get_nodes_in_group(FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and global_position.distance_to(fire.global_position) <= within_px:
			return true
	return false


## A solo last stand: lie where you fell like a downed player, but nobody can drag you.
func _on_last_stand_changed(active: bool) -> void:
	set_downed(active)
	if active:
		drag_handle.enabled = false


# A delayed effect of this player's is due (EffectApplier.apply held it in the meters).
func _on_effect_due(effect: EffectData) -> void:
	EffectApplier.apply_now(effect, self, self)


func _on_died() -> void:
	set_downed(true)
	drag_handle.enabled = false
	# Stop now, not when the helper's hold next notices the handle is disabled.
	drag_handle.dragger = null


func _dragged_step(delta: float) -> MovementStep:
	var dragger: Node2D = drag_handle.dragger
	if dragger == null or not is_instance_valid(dragger):
		return MovementStep.new()
	return model.drag_step((dragger.global_position - global_position) / TILE_SIZE, delta)


## Host (la-tecla-que-no-se-pierde): the interact button came up in an intent that never arrived: the
## press under way ends, and the button down again is a new one.
func let_go() -> void:
	interaction_hold.update(false, 0.0, self, null)
	_interact_was_held = false


func _update_interaction(delta: float) -> void:
	var candidate: Interactable = null
	var pressed: bool = intent.interact_held and not _interact_was_held
	_interact_was_held = intent.interact_held
	# A press still counting down is dropped when its target is out of reach; a completed one
	# (a drag) stays, because the dragger walks faster than the body it drags.
	var target: Interactable = interaction_hold.target
	if is_instance_valid(target) and not interaction_hold.completed 			and target.distance_from(global_position) > HOLD_REACH_PX:
		interaction_hold.cancel(self)
	# Only a fresh press picks a target; holding while walking into reach does nothing.
	if pressed:
		var nearby: Array[Interactable] = []
		for node: Node in get_tree().get_nodes_in_group(Interactable.GROUP):
			var interactable := node as Interactable
			if interactable != null:
				nearby.append(interactable)
		candidate = InteractionPicker.pick(global_position, nearby, self)
	interaction_hold.update(intent.interact_held, delta, self, candidate)


# move_and_slide() takes its time step from the engine, which makes hand-stepped tests inexact;
# moving by an explicit motion and sliding along what was hit gives the same feel and exact
# numbers. el-casco-por-dentro: the ground's walls (a ship's bulkheads) take their part of the motion
# first, the same on every peer.
func _move(motion: Vector2) -> void:
	motion = Bulkheads.clip(terrain, position, motion)
	var collision := move_and_collide(motion)
	if collision != null:
		move_and_collide(collision.get_remainder().slide(collision.get_normal()))


# la-orilla-del-mapa: no stroke, current or wind carries the body past the edge of the map, where the
# camera does not go. A captive goes where the soldiers' boat takes them.
func _keep_in_room() -> void:
	if room.has_area() and not captive:
		position = position.clamp(room.position, room.end)


## la-orilla-del-mapa: the ground `ground` (world pixels) is all there is for this body: its camera stays
## inside it, and so do its own steps.
func hold_inside(ground: Rect2i) -> void:
	camera.limit_left = ground.position.x
	camera.limit_top = ground.position.y
	camera.limit_right = ground.end.x
	camera.limit_bottom = ground.end.y
	room = Rect2(ground).grow(-TILE_SIZE * 0.5)


## la-piedra: one more fall for this body, and `fell`. The host calls it from the body's step; the
## session calls it on the other peers when the host tells them.
func record_fall() -> void:
	falls += 1
	fell.emit()


# la-piedra (player-movement "Falling off a cliff"): a step of the body's own from a cliff cell onto
# water is a fall. Every peer moves the body the same way (nothing blocks the step); the host alone
# decides the fall: it takes the health, once a fall, with the cause `fall`, and counts it.
func _check_fall(from: Vector2i) -> void:
	if not is_inside_tree() or not multiplayer.is_server():
		return
	var to: Vector2i = cell()
	if to == from or terrain.terrain_at(from) != DataEnums.Terrain.CLIFF or not TerrainQuery.is_water(terrain.terrain_at(to)):
		return
	if meters.tuning != null:
		meters.harm(meters.tuning.cliff_fall_health, DeathCause.FALL)
	record_fall()
