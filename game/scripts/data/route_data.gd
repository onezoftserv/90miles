class_name RouteData
extends ContentData
## One escape-route type: party and rider requirements, capacity, default starter, discovery,
## start effects and the crossing risk profile the crossing scene reads. Files live in
## game/resources/routes/; chains tune them per chain with ChainRouteEntryData.
## Sources: GAME_DESIGN §7, escape-routes and crossing specs.

## How many riders the route takes.
enum CapacityMode {
	ALL,
	FIXED,
	PER_SWIMMER,
	VESSEL,
}

## What starts the route; decides which content type starter_id points at.
enum StarterKind {
	BUILD_SITE,
	POI,
	NPC,
	ITEM_USE,
	## dolphins, fishing-boat: a carrier seen off the beach (a pod, a passing boat). It shows only while
	## the route's clock and weather requirements hold; using it starts the route. starter_id names it
	## (no content folder), and riders gather within the boarding radius of it.
	SIGHTING,
}

## Crossing events that throw the riders into the water.
enum DumpTrigger {
	SEARCHLIGHT,
	SHARK_ATTACK,
	SQUALL,
}

@export_group("Text")
## Risk and needs blurb.
@export_multiline var description_es: String = ""
## English risk and needs blurb.
@export_multiline var description_en: String = ""
## lo-visto, lo-que-te-falta: what to look for, on the "Lo visto" page of a player who has never left this way, after
## the cay it leaves from. It never gives the name, and two files with one name say the same.
@export_multiline var untried_hint_es: String = ""
@export_multiline var untried_hint_en: String = ""

@export_group("Requirements")
## Party-level conditions (AND; OR via ANY_OF).
@export var requirements: Array[ConditionData] = []
## Checked for every boarding rider (scope EACH_RIDER).
@export var rider_requirements: Array[ConditionData] = []
## ALL, FIXED, PER_SWIMMER, or VESSEL (as many as the raft carries).
@export var capacity_mode: CapacityMode = CapacityMode.ALL
## Seats when capacity_mode is FIXED.
@export var capacity: int = 0
## Riders must stand within this many tiles of the starter (provisional).
@export var board_radius_tiles: int = 5
## los-delfines-del-musico: tiles added to the boarding radius while a player of a background named
## here is in the party (the dolphins come closer to the Músico's music). The largest one counts.
@export var board_radius_bonus: Dictionary[StringName, int] = {}

@export_group("Starter")
## What starts it: BUILD_SITE (recipe), POI, NPC, ITEM_USE (item) or SIGHTING (a carrier off the beach).
@export var starter_kind: StarterKind = StarterKind.BUILD_SITE
## Default starter id (recipe, POI, NPC or item by starter_kind); chains may override it.
@export var starter_id: StringName = &""
## Known without discovery (raft).
@export var starts_discovered: bool = false
## los-prismaticos: false for a route the journey's last island does not offer (a swim cannot reach
## Florida): there the island offers it to nobody and lays none of its finds.
@export var offered_on_last_island: bool = true
## The route becomes known the first time all of these hold for a player on the island.
@export var discover_conditions: Array[ConditionData] = []
## Seen within this distance of the starter, in tiles (TBD). A SIGHTING route is discovered only by a
## player this close to it while it shows.
@export var reveal_radius_tiles: int = 8
## Effects applied when the route starts.
@export var on_start_effects: Array[EffectData] = []
## A launch the island's patrol can see (guardacostas-stealth "Launch in view"): by day always, at
## night in a searchlight's cone. A seen launch does not start and is a spot. False for a swim.
@export var seen_at_launch: bool = false

@export_group("Carrier care")
## turtle-route: seconds of holding interact that free the carrier before it can be fed or ridden
## (Vieja in a ghost net); 0 means nothing to free. A tool whose verb fits `free_tool_kind` (the
## tool verb table) makes it quicker.
@export var free_hold_s: float = 0.0
## The tool-verb target kind while the carrier is still caught (&"net": a blade cuts it).
@export var free_tool_kind: StringName = &""
## Item handed to the carrier, one at a time, before it carries anyone (fish_raw); empty for none.
@export var feed_item_id: StringName = &""
## How many `feed_item_id` the carrier must be given (the party's total, any player's hands).
@export var feed_count: int = 0
## wreck-repair: further steps after the feeding, in order, each taking its own items one a use
## (the wreck's nails, resin, then an oar or fuel).
@export var care_steps: Array[CareStepData] = []
## papo: the freeing hold is a repair (the wreck's bailing), so a companion whose skill speeds
## repairs (REPAIR_SPEED) shortens it while near; false for a carrier freed by other means (the net).
## los-remos: and so does every care step's own hold (`CareStepData.hold_s`: the rowboat's oars).
@export var care_is_repair: bool = false
## el-bote-amarrado (escape-routes "Tying the family's boat down"): the freeing hold is a tie against
## the island's hurricane (the family's boat). It is offered only while the hurricane's ties are open
## (warned, and more than HurricaneKeeper.TIE_CLOSE_S away), and a carrier not tied when the storm
## comes in is lost. The host sets the route's run flags (`storm_tied_flag`, `storm_lost_flag`).
@export var storm_tie: bool = false
## la-chalupa (escape-routes "Steal the guard's dinghy"): the carrier leaves the island with its riders
## as a tended one does, so its going is the host's and every peer's (IslandRoutes.leaves_with_riders):
## the host can take it away mid-stay (the squad's dinghy when the squad comes back for it), and it is
## gone for everyone once its riders leave. False on every route but the guard's dinghy.
@export var carrier_leaves: bool = false
## la-chalupa: the carrier cannot be used while a shore soldier stands within this many tiles of it
## (read on every peer from the soldiers' synced places, as the captive's "Soltar" handle is); 0 never.
@export var guard_radius_tiles: float = 0.0

@export_group("Nest")
## el-nido: what the carrier's nest in the sand gives when dug up (turtle_eggs); empty for no nest.
## IslandRoutes lays the nest on a beach cell near the carrier, on an island that offers the route;
## once anyone digs it the carrier carries nobody for the rest of that island.
@export var nest_item_id: StringName = &""
## How many `nest_item_id` the nest holds (one stack beside the hole; never scaled by party size).
@export var nest_count: int = 0
## Seconds of holding interact that dig the nest up, by hand (no tool is needed or quicker).
@export var nest_hold_s: float = 4.0
## Chance (0..1) that an island offering the route has the nest, rolled from the island's seed.
@export_range(0.0, 1.0) var nest_chance: float = 1.0

@export_group("Island finds")
## wreck-repair, gulf-stream: item id -> units the host lays as pick-ups on an island that offers
## this route, so what it asks for is there to find (RouteFinds). Never scaled by party size.
@export var island_finds: Dictionary[StringName, int] = {}

@export_group("Vessel")
## Vessel used in the crossing.
@export var vessel: DataEnums.Vessel = DataEnums.Vessel.RAFT
## Integrity of a provided vessel (repaired boat 200); crafted ones use RecipeData. 0 means none.
@export var vessel_integrity: int = 100
## The vessel is beached with its integrity; false for borrowed vessels and swimmers.
@export var vessel_kept_on_arrival: bool = true
## el-almendron-flotante: a tended carrier (a SIGHTING with care steps) that ends its crossing whole is
## not lost: it lies off the next island's landing, offered there, freed and with every care step but
## its last already in (the car's fittings stay; it wants a fresh fuel jug), and one unit of each item
## that last step takes is laid on the island. Off on every route but the almendrón.
@export var beached_on_arrival: bool = false
## cada-tabla-su-aleta: what the libreta writes of a carrier that lies off the landing so; the chain's hint is of one
## that was never put right. Empty: nothing.
@export var beached_line_es: String = ""
@export var beached_line_en: String = ""
## And once whoever tended it has put in all it takes. Empty: the line above.
@export var beached_ready_es: String = ""
@export var beached_ready_en: String = ""
## cada-tabla-su-aleta: the run flag the host sets when a crossing ends with this vessel at the bottom by the sea's own
## doing, or it goes no further than the last island: nobody else sinks it later, and no island offers it again.
@export var sunk_flag: StringName = &""
## a-remolque: a boat that brings the party's finished raft along in tow, tied astern: if it lands whole,
## the raft left standing on the island is beached on the next as one that crossed. Off on every route
## that has no boat to pull with (swimmers, a board, La Vieja) and on the raft itself.
@export var tows_raft: bool = false
## la-ultima-parada: what a party that landed in such a carrier on the journey's last island reads there,
## when this route is not `offered_on_last_island`: it came this far and no further. Empty: nothing.
@export var last_stop_es: String = ""
@export var last_stop_en: String = ""
## Landing spread in tiles, minimum and maximum (crossing "Arrival scatter"). The default (0, 5)
## lands riders on the landing cells; a wider one, such as the board's (10, 20), puts each rider
## on a beach cell within that range of every rider already placed.
@export var arrival_scatter_tiles: Vector2i = Vector2i(0, 5)

@export_group("Crossing")
## Min/max base crossing length, in seconds.
@export var duration_s: Vector2 = Vector2(60, 120)
## Scroll speed factor.
@export var speed_multiplier: float = 1.0
## Threat roll factor.
@export var threat_multiplier: float = 1.0
## Shark spawn factor.
@export var shark_multiplier: float = 1.0
## Scales the squall integrity hit.
@export var squall_damage_multiplier: float = 1.0
## Drift factor.
@export var drift_multiplier: float = 1.0
## Drift in tiles at which the vessel is carried past the next island (tarp-sail: CrossingDrift).
@export var overshoot_tiles: int = 40
## tarp-sail, gulf-stream: the east push of the wind or current this route rides, in tiles/s, before
## steering (CrossingDrift). 0 on the coast routes, which never drift (crossing "Coast drift").
@export var current_tiles_per_s: float = 0.0
## Riders are in the water for the whole crossing.
@export var riders_swim: bool = false
## Scales the 3/s swim energy drain during this crossing (TBD).
@export var swim_drain_multiplier: float = 1.0
## Events that throw the riders into the water.
@export var dump_triggers: Array[DumpTrigger] = []

@export_group("Outcome")
## Chance (0..1) that the carrier actually takes the party. Below 1 (fishing-boat) the host rolls it
## once per in-game hour: a carrier that did not stop is not asked again until the next hour.
@export var success_chance: float = 1.0
## la-candela-del-farallon (escape-routes "The cliff fire calls the fishing boat"): for a carrier that
## may not stop, conditions under which it always stops. When there are some and every one holds for
## the hailer (the fishing boat: a beacon burns on the island), the hourly answer is not drawn and the
## hour is not marked asked.
@export var sure_when: Array[ConditionData] = []
## que-te-vean: an item the carrier hears in the hailer's hand (the conch horn): it stops for sure, and
## what the item's own first use does (the horn's noise) happens at the hailer. Empty: none.
@export var hail_item_id: StringName = &""
## Chance (0..1) that starting the route alerts patrols.
@export var patrol_alert_chance: float = 0.0

@export_group("Sounds")
## la-balsa-suena: what is heard as it leaves the beach; empty is heard leaving in silence.
@export var launch_sound_id: StringName = &""
## What it sounds like under way (a motor's loop, or an oar, a breath or a dolphin again and again), or null.
@export var ride_voice: PlaceVoice = null
## What a hit on it sounds like when it is not made of planks (a car, a turtle); empty for the wood's own.
@export var hit_sound_id: StringName = &""
## A stroke of whoever paddles it.
@export var paddle_sound_id: StringName = &"paddle_dip"
## A step on its deck.
@export var deck_step_id: StringName = &"step_wood"


## el-nido: whether the route's carrier has a nest to dig up on its island.
func has_nest() -> bool:
	return not nest_item_id.is_empty() and nest_count > 0


## el-bote-amarrado: the run flag set when this route's carrier is tied against the hurricane
## (`bote_familia_amarrado`).
func storm_tied_flag() -> StringName:
	return StringName("%s_amarrado" % id)


## el-bote-amarrado: the run flag set when the hurricane takes this route's untied carrier
## (`bote_familia_perdido`).
func storm_lost_flag() -> StringName:
	return StringName("%s_perdido" % id)


## turtle-route: whether the carrier must be freed or fed before it carries anyone.
func needs_care() -> bool:
	return free_hold_s > 0.0 or care_units() > 0


## wreck-repair: the units of care the carrier takes in all: its feeding, then every step's.
func care_units() -> int:
	var total: int = maxi(feed_count, 0) if not feed_item_id.is_empty() else 0
	for step: CareStepData in care_steps:
		if step != null and not step.item_ids.is_empty():
			total += maxi(step.count, 0)
	return total


## wreck-repair: the items any one of which counts as the next unit once `given` units are in (the
## feeding's item, then each step's in turn); none when the care is complete.
func care_items_at(given: int) -> Array[StringName]:
	var items: Array[StringName] = []
	var left: int = given
	if not feed_item_id.is_empty() and feed_count > 0:
		if left < feed_count:
			items.append(feed_item_id)
			return items
		left -= feed_count
	for step: CareStepData in care_steps:
		if step == null or step.item_ids.is_empty() or step.count <= 0:
			continue
		if left < step.count:
			items.assign(step.item_ids)
			return items
		left -= step.count
	return items


## rutas-claras: the care step under way once `given` units are in, as (units of it already in, units
## it takes); (0, 0) once the care is complete. The feeding counts as the first step.
func care_step_progress(given: int) -> Vector2i:
	var left: int = maxi(given, 0)
	if not feed_item_id.is_empty() and feed_count > 0:
		if left < feed_count:
			return Vector2i(left, feed_count)
		left -= feed_count
	for step: CareStepData in care_steps:
		if step == null or step.item_ids.is_empty() or step.count <= 0:
			continue
		if left < step.count:
			return Vector2i(left, step.count)
		left -= step.count
	return Vector2i.ZERO


## los-remos: the seconds the next unit is held for once `given` are in: the step's own `hold_s`, or 0
## for the feeding, a step that names none, or a complete care (the carrier's usual short hold then).
func care_hold_at(given: int) -> float:
	var left: int = maxi(given, 0)
	if not feed_item_id.is_empty() and feed_count > 0:
		if left < feed_count:
			return 0.0
		left -= feed_count
	for step: CareStepData in care_steps:
		if step == null or step.item_ids.is_empty() or step.count <= 0:
			continue
		if left < step.count:
			return maxf(step.hold_s, 0.0)
		left -= step.count
	return 0.0


## wreck-repair: the HUD prompt for the next unit once `given` are in: "feed_" and the route id while
## feeding, then the step's own prompt.
func care_prompt_at(given: int) -> StringName:
	var left: int = given
	if not feed_item_id.is_empty() and feed_count > 0:
		if left < feed_count:
			return StringName("feed_%s" % id)
		left -= feed_count
	for step: CareStepData in care_steps:
		if step == null or step.item_ids.is_empty() or step.count <= 0:
			continue
		if left < step.count:
			return step.prompt_id if not step.prompt_id.is_empty() else StringName("feed_%s" % id)
		left -= step.count
	return StringName("route_%s" % id)


func get_reference_fields() -> Dictionary[StringName, StringName]:
	var fields: Dictionary[StringName, StringName] = {}
	match starter_kind:
		StarterKind.BUILD_SITE:
			fields[&"starter_id"] = &"recipes"
		StarterKind.POI:
			fields[&"starter_id"] = &"pois"
		StarterKind.NPC:
			fields[&"starter_id"] = &"npcs"
		StarterKind.ITEM_USE:
			fields[&"starter_id"] = &"items"
	if not feed_item_id.is_empty():
		fields[&"feed_item_id"] = &"items"
	if not nest_item_id.is_empty():
		fields[&"nest_item_id"] = &"items"
	if not hail_item_id.is_empty():
		fields[&"hail_item_id"] = &"items"
	if not island_finds.is_empty():
		fields[&"island_finds"] = &"items"
	return fields


## los-delfines-del-musico: the boarding radius in tiles when the party holds `backgrounds`:
## `board_radius_tiles` plus the largest `board_radius_bonus` among them.
func board_radius_for(backgrounds: Array[StringName]) -> int:
	var bonus: int = 0
	for background: StringName in backgrounds:
		bonus = maxi(bonus, board_radius_bonus.get(background, 0))
	return board_radius_tiles + bonus


## cada-tabla-su-aleta: what the libreta writes in `locale` of this route's carrier afloat off the landing: that it
## wants for nothing (`ready`), or what it takes; "" for a route that has no line.
func beached_text(ready: bool, locale: String) -> String:
	var en: bool = locale.begins_with("en")
	var line: String = (beached_ready_en if en and not beached_ready_en.is_empty() else beached_ready_es) if ready else ""
	if line.is_empty():
		line = beached_line_en if en and not beached_line_en.is_empty() else beached_line_es
	return line
