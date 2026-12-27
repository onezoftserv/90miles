class_name CompanionKeeper
extends NpcRole
## papo (npcs-dialogue "Companions"): the rescued balseros who join the party. A role of the run's
## NpcKeeper (`Npcs/Companions` on every peer), so its RPCs reach the same node. Host-authoritative:
## - Joining: the first talk with a standing NPC that has a companion block plays its `greet` and
##   `join` lines, which end with the choice to take it along (vente-conmigo: NpcChoices, a choice that
##   gives JOIN_PARTY); taken, it joins the party (`join_later`): its standing figure goes on every peer
##   and the host spawns its CompanionBody beside the spot (the session's entity spawner). Not taken, it
##   stays standing, and each later talk asks again (`join_again`). One whose `join` lines end with no
##   choices joins as they are said.
## - On the island: each frame the host steps its meters (CompanionVitals: thirst, the flask,
##   health) and walks it after the nearest living player on the dry grid (CompanionFollow). A talk
##   with its body plays a line; a player holding something its flask takes pours one in instead.
##   Dead, it lies where it fell.
## - Statuses (dayana): an active status slows its walk and rules out the run, keeps it off a
##   swimmers' route while it must be carried, and a player holding one of its cure items cures it
##   through the talk point (one of each cure item taken, or nothing and a line about what is missing).
## - Fear (el-chino): a companion that fears fire is frightened while a lit fire burns within its fear
##   range at night; the host sets it each step, its body carries its fear aura and its badge says so.
## - The arm (yusnavy): a companion with a stone range throws a stone at the nearest creature on to
##   someone within it, and one with ROPE_THROW hauls a winded or chased swimmer ashore beside it
##   (CompanionThrow). A crossing it swims longer than its line hurts it (a status that turns its
##   skills off), and a status cured by a night's rest goes at the first dawn after a whole night
##   it spent ashore with the party.
## - The squad (tania): a companion that flees squads runs into the nearest water when a patrol's
##   squad rows in or stands ashore on its island, and stays there, losing health to the sharks,
##   until a player talks it back (it then stays out for the rest of that landing). It does not
##   board while it is in the water. A companion who reads the patrol's log answers a talk with
##   when the boat comes round (PatrolForecast), and one that finds texts lays the run's found pages
##   on more islands (`party_factor`).
## - The heart (alfredo): a companion with a daily dose takes one at each dawn while ashore with the
##   party (calling it out), or loses its block's health without one; a player holding that item
##   hands one over through the talk point. A swimmers' route longer than its longest swim is
##   refused. One that identifies plants names, for the party, every unknown plant a player near it
##   sees (CompanionSkill.identifies_at, read by IdentifyKeeper's sight check; fruta-roja), and its
##   HEAL_PER_NIGHT doubles Dayana's.
## - Crossing: when a route starts, it boards if it stands within the route's boarding radius and
##   the vessel has room after the players (its seats count); otherwise it stays. Aboard, it has no
##   body and its meters wait (a-bordo: the crossing's CrossingCompanionsLook draws it seated on the
##   deck, or swimming beside the riders, on every peer from `aboard_with`); it lands with the next
##   island beside the first living rider of its route. If no rider of its route is alive by then,
##   it was lost at sea. Before a launch, `staying_names` tells the launch prompt who would stay.
## - Left behind: a route that takes the last living players off its island without it leaves it
##   behind (`companion_<id>_left_behind`); so does an island change or the landing. One whose block
##   says so (marisol) drops every living player's morale as it is left.
## - Captured (marisol): a capture's release or restart moves the whole party, and every living
##   companion on the island goes with it (the guards take everyone), landing beside a player.
## - The sea (marisol): a companion who cannot swim, or must be carried, aboard a vessel that breaks
##   is held up by a broken raft's spare tube or a rider's own float, one each; with none left it
##   drowns. One refused by the vessel that leaves without it says so (`refuse_vessel`).
## - The old sailor (tomas): one that reveals routes on arrival marks every route of the island it
##   lands on (or joins on) as discovered and calls them out by name (`reveal`). One with a stay
##   status takes it on reaching the journey's last island and asks to stay (`ask_stay`): it stands,
##   boards nothing, and a route that leaves without it lets it stay (STAYED, `companion_<id>_stayed`,
##   no loss) waving them off (`stay_wave`); a talk insists it comes (`insisted`), costing every
##   living player its block's morale.
## - The ending: `fates()` says, on every peer, what became of each one met (EndingRoleData's end
##   states), from the records the host sends (where it is, its riders, its fate).
## - The boy (yunior): one that follows its first feeder (FIRST_FEEDER) joins only when a talk hands
##   it food it eats (one taken from the talker's hand, eaten as it joins) and asks for food
##   otherwise; its standing figure's prompt offers the food. It walks after the player who fed it
##   first while that player can be followed, the nearest otherwise, and a meal while its feeder is
##   gone makes the giver its feeder. One with panic creatures (sharks) shouts as one of them comes
##   within its range ashore, which costs every living player its block's morale, once a creature
##   each landing.
## - What it gives (vale-la-pena): one that finds things tosses one to the nearest player as an
##   island begins and again every few minutes of a long stay, while its badge asks for no more than a refill
##   (`_bring`), and one that tends gives health back to whoever is up beside it (`_tend`). What Papo does aboard is the crossing's (CompanionSkill.blocks_aboard).
## Works the same with exactly one player offline.

enum Where {
	## On the island the party is on, with a body (alive or dead).
	ISLAND,
	## On a crossing with the riders of `route_id`.
	ABOARD,
	## Gone from the party for good (left behind, lost at sea).
	GONE,
}

## te-sacude: how a companion on the island is: well enough; with nothing left to drink and its health going;
## close to dying of thirst or hunger; dead. In the order they get worse.
enum Trouble {
	NONE,
	DRY,
	FADING,
	LOST,
}

## en-la-cosa: how long a companion who told a player what it needs has time for something else with them.
const NEED_AGAIN_S: float = 90.0
## The run flags (npcs-dialogue "Ending flags"): set when it joins, and when it is lost.
const ALIVE_FLAG: String = "companion_%s_alive"
const LEFT_FLAG: String = "companion_%s_left_behind"
## en-la-cosa: set when the coast guard takes the party with it along: it was there, nobody told it.
const CAUGHT_FLAG: String = "companion_%s_caught"
## tomas: set when it stays on the last island of its own will.
const STAYED_FLAG: String = "companion_%s_stayed"
## Dialogue states of the companion's own talk file.
const JOIN: StringName = &"join"
## vente-conmigo: what one who was not taken along yet says to the next talk.
const JOIN_AGAIN: StringName = &"join_again"
const PROMPT_FLASK: StringName = &"prompt_flask"
const FLASK_FILLED: StringName = &"flask_filled"
const FLASK_ITEM: String = "flask_%s"
const FLASK_FULL: StringName = &"flask_full"
const FLASK_EMPTY: StringName = &"flask_empty"
const CHAT: StringName = &"chat"
## dayana: the cure of a status (her ankle): the prompt while a player holds one of its items, the
## lines once it is cured, and the lines when the rest of the cure is missing.
const PROMPT_CURE: StringName = &"prompt_cure"
const CURED: StringName = &"cured"
const CURE_MISSING: StringName = &"cure_missing"
## el-chino: what a companion frightened by a fire at night says when talked to.
const FIRE_AFRAID: StringName = &"fire_afraid"
## yusnavy: what a companion says while a status waits for a night's rest (his arm), and the lines
## it calls out over its head when it throws a stone or its rope.
const REST_NEEDED: StringName = &"rest_needed"
const STONE_CALL: StringName = &"stone"
const ROPE_CALL: StringName = &"rope"
## tania: her talk while a boat patrols (soon: within FORECAST_SOON_S, or here; later), what she says
## when talked back out of the water, and what she calls out as she runs into it.
const FORECAST_SOON: StringName = &"forecast_soon"
const FORECAST_LATER: StringName = &"forecast_later"
## en-la-cosa: the same with the boat already there.
const FORECAST_HERE: StringName = &"forecast_here"
## lo-que-acaba-de-pasar: the same while the weather keeps the guard in port, and with the boat at anchor and its crew in the water; and what a companion says, once a
## landing, to whoever talks to it while the guard is on this island.
const FORECAST_PORT: StringName = &"forecast_port"
const FORECAST_ANCHORED: StringName = &"forecast_anchored"
const GUARD_ASHORE: StringName = &"guardia_en_tierra"
const FORECAST_SOON_S: float = 45.0
const TALKED_BACK: StringName = &"talked_back"
const FLEE_CALL: StringName = &"flee"
## marisol: what a companion calls out when a launch leaves it because it will not ride that vessel.
const REFUSE_CALL: StringName = &"refuse_vessel"
## alfredo: the daily dose: the prompt while a player holds one, the lines when one is handed over or
## the bag is full, a talk while it carries none, and the calls at dawn (taken, or none to take).
const PROMPT_DOSE: StringName = &"prompt_dose"
const DOSE_GIVEN: StringName = &"dose_given"
const DOSE_FULL: StringName = &"dose_full"
const NO_DOSES_TALK: StringName = &"no_pills_talk"
const DOSE_CALL: StringName = &"pill"
const NO_DOSE_CALL: StringName = &"no_pill"
## lo-que-acaba-de-pasar: what it shouted stands this long before it says a word about its pill over it.
const DOSE_AFTER_S: float = 6.0
## tomas: the routes he names on arrival (`%s`: their names), his ask to stay on the last island, his
## wave as the party leaves him there, and his answer when a talk insists.
const REVEAL_CALL: StringName = &"reveal"
const ASK_STAY_CALL: StringName = &"ask_stay"
const STAY_WAVE_CALL: StringName = &"stay_wave"
const INSISTED: StringName = &"insisted"
## la-jama: what a companion says when it is fed, when it is full, when it turns food down (spoiled,
## unknown, harmful), and when it is hungry (a talk, and its call as its hunger falls through the line).
const FED: StringName = &"fed"
## en-la-cosa: the same for a bite that leaves it about as hungry (`CompanionBadgeTuning.hunger_rearm`).
const FED_POCO: StringName = &"fed_poco"
const FOOD_FULL: StringName = &"food_full"
const FOOD_REFUSED: StringName = &"food_refused"
## lo-que-dice-la-tarjeta: good food from the sea, turned down for the red tide and for nothing else.
const FOOD_RED_TIDE: StringName = &"food_red_tide"
const HUNGRY: StringName = &"hungry"
## la-jama: the feed prompt's HUD line ("Darle de comer a %s").
const FEED_PROMPT: StringName = &"companion_feed"
## yunior: what one that joins by a meal says to a talk with nothing to eat in hand, and the line it
## shouts as a creature it fears comes near.
const ASK_FOOD: StringName = &"ask_food"
const SHARK_PANIC: StringName = &"shark_panic"
## A sanity bound on the routes named in one host message.
const MAX_NAMED_ROUTES: int = 16
## tania: how far (cells) she looks for water to run into.
const FLEE_SEARCH_CELLS: int = 24
## A sanity bound on a host message.
const MAX_RIDERS: int = 8
## vale-la-pena: the run's claim on what a companion brings on an island (its id, the island's number,
## which of its finds there), and how near the player it tosses it to must stand.
const BRING_CLAIM: String = "trae_%s@%d.%d"
const BRING_REACH_TILES: float = 4.0
const BRING_BEFORE_PX: float = 12.0
## Every keeper joins it, so a companion body finds its own (CompanionBody.keeper).
const GROUP: StringName = &"companion_keepers"


## One companion's record. The host holds all of it; a client holds `where`, `fate`, `stays` and `riders`
## as the host sent them, and reads the meters from the body.
class Member extends RefCounted:
	var npc: NpcData
	var state: CompanionState
	## Flask units (0 to the block's flask_max).
	var flask: float = 0.0
	var where: Where = Where.ISLAND
	## EndingRoleData.NpcEndState once settled: DIED, LEFT_BEHIND or STAYED; ANY while it travels.
	var fate: int = EndingRoleData.NpcEndState.ANY
	## A client's copy of whether it asked to stay (tomas), as the host sent it: a client works out the
	## ending the moment it lands, with no meters of its own to ask.
	var stays: bool = false
	## The route it boarded and the peers that rode it.
	var route_id: StringName = &""
	var riders: Array[int] = []
	## Host: the body on this island, the walk, and the island load it stands on.
	var body: CompanionBody = null
	var follow: CompanionFollow = null
	var load_serial: int = -1
	## yusnavy, host: seconds before its next stone and its next rope; whether it has been ashore
	## with the party since the night began (a status cured by a night's rest goes at dawn); how
	## many calls it has made (they take turns).
	var stone_wait_s: float = 0.0
	var rope_wait_s: float = 0.0
	var night_ashore: bool = false
	var calls: int = 0
	## vale-la-pena, host: the seconds it has stood well since it landed or last brought
	## something, and how many of this island's finds are given.
	var bring_s: float = 0.0
	var brought: int = 0
	## tania, host: talked back out of the water during this landing (cleared once no squad is
	## ashore), and where in the water it runs to.
	var calmed: bool = false
	var flee_to: Vector2 = Vector2.ZERO
	## tomas, host: it has asked to stay on the last island (once a run); the companions it has had
	## its one word with (`chat_<id>`).
	var stay_asked: bool = false
	var chatted: Array[StringName] = []
	## yunior, host: the player who fed it first (FIRST_FEEDER: it walks after them; their body,
	## which a reclaim keeps), and the creatures (instance ids) that have frightened it this landing.
	var feeder: PlayerBody = null
	## Host (yunior): the key of a feeder who has not come back to a run gone on with; 0 for none.
	var feeder_key: int = 0
	var panicked: Dictionary[int, bool] = {}
	## los-encargos, host: it has made its last-island call (once a run; a reload does not repeat it).
	var last_called: bool = false
	## lo-que-acaba-de-pasar, host: the seconds since its last shout, and the word about its pill that waits for them.
	var quiet_s: float = DOSE_AFTER_S
	var dose_call: StringName = &""
	## Host: its hunger is to be called out once the guard has left; and it has said to be quiet this landing.
	var hunger_waits: bool = false
	var hushed: bool = false
	## en-la-cosa, host: it has said it is hungry and has not eaten enough since to say it again.
	var hunger_said: bool = false
	## Host: "need state|player key" -> the seconds left in which it does not tell that player the same need again.
	var needs_told: Dictionary[String, float] = {}


## Every peer: NPC id -> record, for every companion that has joined this run.
var members: Dictionary[StringName, Member] = {}
## yusnavy, every peer: the id of the line a companion last called out over its head.
var last_call: StringName = &""
## Counts island loads on this peer (a body stands on the load it was spawned on).
var _loads: int = 0
## yusnavy, host: whether it was night at the last step (a night's rest is counted dawn to dawn).
var _was_night: bool = false
## la-jama: the hunger line ("Tiene hambre", the badges' tuning) and the feed prompt's words.
var _badge_tuning: CompanionBadgeTuning = load(CompanionBadgeTuning.STANDARD_PATH) as CompanionBadgeTuning
var _hud_text: HudText = HudText.load_default()


## The companion keeper of `of_session`'s run, or null.
static func of(of_session: CoopSession) -> CompanionKeeper:
	var keeper := NpcKeeper.of(of_session)
	return keeper.companions if keeper != null else null


func node_name() -> StringName:
	return &"Companions"


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	if keeper != null and keeper.travel != null:
		keeper.travel.party_moving.connect(_carry_all)
	if keeper != null and session() != null:
		session().player_rebound.connect(_on_player_rebound)


# la-vuelta (coop-reconnect), every peer: a rider who rejoined at sea is the same rider, so who sails
# with them is still aboard beside them and lands with them.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	for id: StringName in members:
		var at: int = members[id].riders.find(old_peer)
		if at >= 0:
			members[id].riders[at] = new_peer


## te-sacude, host: how companion `id` is on this island. Close to dying is the badge's own line for "'Tá mal",
## with an empty meter still taking from it; hunger alone takes so little that it counts only then.
func trouble_of(id: StringName) -> Trouble:
	var member: Member = members.get(id)
	if member == null or member.state == null or member.where != Where.ISLAND or not member.state.has_meters:
		return Trouble.NONE
	var state: CompanionState = member.state
	if not state.alive:
		return Trouble.LOST
	var hurt_at: float = _badge_tuning.health_need_at if _badge_tuning != null else 0.0
	if (state.thirst <= 0.0 or state.hunger <= 0.0) and state.health_share() * 100.0 <= hurt_at:
		return Trouble.FADING
	return Trouble.DRY if state.thirst <= 0.0 else Trouble.NONE


## Whether NPC `id` has joined the party this run.
func has_joined(id: StringName) -> bool:
	return members.has(id)


## Host, la-vuelta: whether NPC `id` joined and is still with the party: alive, and neither left
## behind, stayed nor lost.
func is_with_party(id: StringName) -> bool:
	if not members.has(id):
		return false
	var member: Member = members[id]
	return member.where != Where.GONE and member.fate == EndingRoleData.NpcEndState.ANY and _alive(member)


## What became of each companion met this run, on this peer: NPC id -> EndingRoleData.NpcEndState.
## DIED, LEFT_BEHIND and STAYED (tomas) as they happened; after the landing, ARRIVED for one aboard
## the last crossing with a living rider (DIED if none lives) and LEFT_BEHIND for one still on the
## island (STAYED if it asked to stay); ANY for one still with a party that has not landed.
## los-que-se-quedan: with a party that chose to stay, every living one ARRIVED: it lives there too.
func fates() -> Dictionary[StringName, int]:
	var found: Dictionary[StringName, int] = {}
	var landed: bool = keeper != null and keeper.travel != null and keeper.travel.landed
	var stayed: bool = keeper != null and keeper.travel != null and keeper.travel.stayed
	for id: StringName in members:
		var member: Member = members[id]
		var fate: int = member.fate
		if fate == EndingRoleData.NpcEndState.ANY and not _alive(member):
			fate = EndingRoleData.NpcEndState.DIED
		elif fate == EndingRoleData.NpcEndState.ANY and landed:
			if member.where == Where.ABOARD:
				fate = EndingRoleData.NpcEndState.ARRIVED if _a_rider_lives(member) else EndingRoleData.NpcEndState.DIED
			elif _asked_to_stay(member):
				fate = EndingRoleData.NpcEndState.STAYED
			else:
				fate = EndingRoleData.NpcEndState.LEFT_BEHIND
		if fate == EndingRoleData.NpcEndState.ANY and stayed:
			fate = EndingRoleData.NpcEndState.ARRIVED
		found[id] = fate
	return found


## The body of companion `id` on this island on this peer, or null.
func body_of(id: StringName) -> CompanionBody:
	var run_session := session() if keeper != null else null
	if run_session == null:
		return null
	for node: Node in run_session.get_tree().get_nodes_in_group(CompanionState.GROUP):
		var body := node as CompanionBody
		if body != null and body.npc_id == id and not body.is_queued_for_deletion() and CoopSession.of(body) == run_session:
			return body
	return null


## a-bordo, every peer: the companions aboard a crossing whose riders include any of `peers`, in the
## order they joined (ABOARD and still travelling, as the host sent it).
func aboard_with(peers: Array[int]) -> Array[StringName]:
	var found: Array[StringName] = []
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ABOARD or member.fate != EndingRoleData.NpcEndState.ANY:
			continue
		for peer: int in member.riders:
			if peers.has(peer):
				found.append(id)
				break
	return found


## a-bordo, every peer: the companions a launch of `route` from `anchor` with `rider_count` players
## would leave on the island, in the order they joined, by the boarding rule of `board`: each living
## one with a body on this island that stands beyond the boarding radius, or that the vessel will not
## take after the players and the companions before it.
func staying(route: RouteData, anchor: Vector2, rider_count: int) -> Array[StringName]:
	var found: Array[StringName] = []
	if route == null:
		return found
	var taken: int = rider_count
	var radius_px: float = RouteLauncher.board_radius_px(route, _party_bodies())
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or member.fate != EndingRoleData.NpcEndState.ANY or member.npc == null:
			continue
		var body := body_of(id)
		if body == null or not body.alive:
			continue
		var block: CompanionData = member.npc.companion
		if body.global_position.distance_to(anchor) > radius_px or not may_ride(block, route, taken, CompanionState.of_node(body), _talked_round(block, CompanionState.of_node(body))):
			found.append(id)
			continue
		taken += block.seats
	return found


## a-bordo: the names of `staying`'s companions in `locale` (the launch prompt's line; the prompt
## finds this keeper by its group, so the HUD loads nothing of the run's keepers).
func staying_names(route: RouteData, anchor: Vector2, rider_count: int, locale: String) -> PackedStringArray:
	var names := PackedStringArray()
	for id: StringName in staying(route, anchor, rider_count):
		names.append(members[id].npc.get_display_name(locale))
	return names


# --- the role --------------------------------------------------------------------------------------

## Host: a talk with a standing NPC that can join: its greeting and its joining lines, whose choice takes
## it along (vente-conmigo); with no such choice it joins as they are said.
## la-foto: an NPC that joins by one of its favours (Ramón) is left to its favours (`join_later`).
## yunior: one that follows its first feeder joins only on a meal from the talker's hand (`_first_meal`).
func talk(id: StringName, player: PlayerBody, npc_talk: NpcTalk) -> Dictionary:
	if npc_talk == null or npc_talk.npc.companion == null or has_joined(id) or CompanionLot.joins_by_favour(npc_talk.npc):
		return {}
	var key: int = player.get_instance_id()
	var first: bool = npc_talk.mark_met(key)
	var lines: Array[StringName] = []
	if first:
		# el-escondite: the greeting's variants are read for the talker (El Chino's in the roots).
		lines.append_array(npc_talk.state_lines(NpcTalk.GREET, key, player))
	var standing := keeper.body_of(id)
	var at: Vector2 = standing.position if standing != null else player.global_position
	if npc_talk.npc.companion.follow_mode == CompanionData.FollowMode.FIRST_FEEDER:
		lines.append_array(npc_talk.state_lines(_first_meal(id, player, npc_talk.npc.companion, at), key))
		return {"lines": lines, "first": first, "paid": false}
	# vente-conmigo: whoever heard the deal before is asked in short.
	var asked: Array[StringName] = npc_talk.state_lines(JOIN if first else JOIN_AGAIN, key)
	if asked.is_empty():
		asked = npc_talk.state_lines(JOIN, key)
	lines.append_array(asked)
	# lo-que-si-hay: what its deal asks for may be laid near where it stands.
	keeper.favour_lays.favour_asked(id, FavourLays.JOINED)
	var entry := npc_talk.entry_of(asked[asked.size() - 1]) if not asked.is_empty() else null
	if entry == null or entry.choices.is_empty():
		# After the talk is answered: the standing figure is freed, and it is the one being talked to.
		_join.call_deferred(id, at)
	return {"lines": lines, "first": first, "paid": false}


## Every peer, yunior: over the standing figure of one that joins by a meal, the feed prompt while
## `by` holds food ("Darle de comer a Yunior"; what its flask takes is drink); its own otherwise.
func prompt(id: StringName, by: PlayerBody, npc_talk: NpcTalk, locale: String, _met: bool) -> String:
	var npc: NpcData = npc_talk.npc if npc_talk != null else null
	if npc == null or npc.companion == null or npc.companion.follow_mode != CompanionData.FollowMode.FIRST_FEEDER or has_joined(id):
		return ""
	var item := held_item(by)
	if _meal_of(item, npc.companion, by) <= 0.0:
		return ""
	return _hud_text.line(FEED_PROMPT, locale) % npc.get_display_name(locale)


# Host, yunior: `player` talks to companion `id` standing at `at`, which joins by a meal: food in
# their hand that it eats is taken, one, and it joins with that meal eaten and `player` as its feeder
# (JOIN); food it will not eat stays in the hand (`_refusal`); with nothing to eat it asks (ASK_FOOD).
func _first_meal(id: StringName, player: PlayerBody, block: CompanionData, at: Vector2) -> StringName:
	var item := held_item(player)
	var gain: float = _meal_of(item, block, player)
	if gain <= 0.0:
		return ASK_FOOD
	if not _eats(item, player) or not ItemUser.hand_over_one(player, player.held_slot):
		return _refusal(item, player)
	Giving.handed(player, at, item.id)
	# After the talk is answered, as any joining: the standing figure is the one being talked to.
	_join.call_deferred(id, at, gain, player)
	return JOIN


## Host, la-foto: NPC `id` joins the party from `at` once the talk now being answered is said (a
## favour, or vente-conmigo a talk's choice, gave JOIN_PARTY); the standing figure is the one being talked to until then. Nothing for
## an NPC with no companion block, or one that has joined.
func join_later(id: StringName, at: Vector2) -> void:
	if is_host() and not has_joined(id):
		_join.call_deferred(id, at)


## Host: a joined companion never stands again as a figure to talk to.
func is_gone(id: StringName, _index: int) -> bool:
	return has_joined(id)


## Every peer: the island is loaded. The host lands the companions that crossed and leaves behind
## the ones whose island is gone.
func island_ready() -> void:
	_loads += 1
	if not is_host():
		return
	for id: StringName in members:
		var member: Member = members[id]
		if member.fate != EndingRoleData.NpcEndState.ANY:
			continue
		if member.where == Where.ABOARD:
			_land(member)
		elif member.where == Where.ISLAND and member.load_serial != _loads and _alive(member):
			_leave_behind(member)
	# The crossing is over once all have landed: nobody's record counts against the next one's floats.
	for member: Member in members.values():
		member.route_id = &""
		member.riders.clear()


## Host: a joiner hears every companion's record.
func tell_joiner(peer_id: int) -> void:
	for id: StringName in members:
		var member: Member = members[id]
		receive_member.rpc_id(peer_id, String(id), member.where, member.fate, PackedInt32Array(member.riders), _asked_to_stay(member))


## The prompt over `body` for `by`: pour into the flask while `by` holds something it takes and it
## is not full; otherwise talk.
func prompt_for(body: CompanionBody, by: PlayerBody, locale: String) -> String:
	var npc_talk := keeper.talk_of(body.npc_id)
	if npc_talk == null:
		return body.data.get_display_name(locale)
	if _cure_in_hand(body, by) != null:
		var cure: String = npc_talk.form_text(PROMPT_CURE, locale)
		if not cure.is_empty():
			return cure
	if _dose_in_hand(body, by):
		var dose: String = npc_talk.form_text(PROMPT_DOSE, locale)
		if not dose.is_empty():
			return dose
	if _fill_in_hand(body, by) > 0.0:
		var form: String = npc_talk.form_text(PROMPT_FLASK, locale)
		if not form.is_empty():
			return form
	if _food_in_hand(body, by):
		# la-jama: one line for every companion, its name in it.
		return _hud_text.line(FEED_PROMPT, locale) % body.data.get_display_name(locale)
	# los-encargos: a favour of its own that `by` can pay now names the hand-over.
	var favour: QuestData = npc_talk.payable(by)
	return npc_talk.prompt_text(locale, favour != null, favour)


## Host: `by` completed the hold on `body`'s talk point.
func used(body: CompanionBody, by: PlayerBody) -> void:
	if not is_host() or not can_act(by) or not body.alive:
		return
	var member: Member = members.get(body.npc_id)
	var npc_talk := keeper.talk_of(body.npc_id)
	if member == null or npc_talk == null:
		return
	var key: int = by.get_instance_id()
	var block: CompanionData = member.npc.companion
	var item := held_item(by)
	var had: int = by.inventory.count_id(item.id) if item != null else 0
	var fill: float = CompanionVitals.fill_of(block, item.id) if item != null else 0.0
	var gain: float = _meal_of(item, block, by) if block.has_meters else 0.0
	var lines: Array[StringName] = []
	var status: CompanionStatusData = CompanionVitals.status_cured_by(member.state, block, item.id) if item != null else null
	# los-encargos: the favour `by` can pay now, asked before the hand-over is changed by anything else.
	var favour: QuestData = npc_talk.payable(by)
	# What goes from hand to hand here, or "".
	var given: StringName = &""
	# la-gente-distingue: they never talked before a friend brought it along, nor in an earlier run ("NPC memory").
	if npc_talk.mark_met(key) and by.known_by.get(body.npc_id, 0) <= 0:
		npc_talk.owe_introduction(key)
	if CompanionVitals.stays(member.state, block):
		# tomas: insisted he comes; it weighs on everyone.
		for stay: CompanionStatusData in CompanionNeed.active_statuses(member.state, block):
			if stay.stays_behind:
				member.state.statuses.erase(stay.id)
		body.show_state(member.state)
		_weigh(block.insist_morale)
		lines = npc_talk.state_lines(INSISTED, key)
	elif member.state.fled:
		# tania: talked back out of the water; she stays out for the rest of this landing.
		member.state.fled = false
		member.calmed = true
		body.show_state(member.state)
		lines = npc_talk.state_lines(TALKED_BACK, key)
	elif status != null:
		lines = npc_talk.state_lines(CURED if _cure(member, status, by) else CURE_MISSING, key)
	elif item != null and not block.daily_item_id.is_empty() and item.id == block.daily_item_id:
		# alfredo: a pill handed over, while the bag has room.
		if member.state.doses < block.daily_item_max and by.inventory.remove_id(item.id, 1):
			member.state.doses = maxi(member.state.doses, 0) + 1
			# hasta-en-balsa: that not one is left is no news any more.
			if member.dose_call == NO_DOSE_CALL:
				member.dose_call = &""
			body.show_state(member.state)
			lines = npc_talk.state_lines(DOSE_GIVEN, key)
		else:
			lines = npc_talk.state_lines(DOSE_FULL, key)
	elif fill > 0.0 and member.flask < block.flask_max and by.inventory.remove_id(item.id, 1):
		member.flask = minf(member.flask + fill, block.flask_max)
		member.state.flask = member.flask / block.flask_max
		body.show_state(member.state)
		lines = npc_talk.state_lines(StringName(FLASK_ITEM % item.id), key)
		if lines.is_empty():
			lines = npc_talk.state_lines(FLASK_FILLED, key)
	elif gain > 0.0:
		# la-jama: food handed over, or turned down with a line.
		lines = npc_talk.state_lines(_feed(member, by, item, gain), key)
	elif favour != null:
		# los-encargos: a favour of its own, paid as a standing NPC's (the keeper's one pay path).
		npc_talk.set_done(favour.id, true)
		keeper.settle_favour(npc_talk, favour, by, body.global_position)
		given = favour.item_taken()
		lines = npc_talk.state_lines(StringName(NpcTalk.DONE % favour.id), key, by)
	elif fill > 0.0:
		lines = npc_talk.state_lines(FLASK_FULL, key)
	if lines.is_empty():
		lines = _need_lines(member, npc_talk, key, by)
	if lines.is_empty() and not member.hushed and LaunchSight.squad_out(session()):
		member.hushed = true
		lines = npc_talk.state_lines(GUARD_ASHORE, key)
	# tania: she reads the patrol's log: when the boat comes round.
	var watch: StringName = _forecast(body, block)
	var boat_near: bool = watch == FORECAST_SOON or watch == FORECAST_HERE
	if lines.is_empty() and not boat_near and not _too_grave(npc_talk, key, by):
		# la-gente-distingue: who it is comes after what cannot wait and before the small talk.
		lines = npc_talk.introduction(key, by)
	if lines.is_empty():
		lines = _chat_with_other(member, npc_talk, key)
	# la-ultima-lectura: at anchor it stays the rest of the day: that is a word before her small talk, not all she says.
	if lines.is_empty() and boat_near:
		lines = npc_talk.state_lines(watch, key)
	if lines.is_empty():
		# se-corrio-la-bola: what just happened comes before the sky and the small talk, never before a boat about to show.
		var line := npc_talk.fresh_news(key, by)
		if line != null:
			npc_talk.mark_told(line, key)
			if keeper.news != null:
				keeper.news.told_in_talk(body.npc_id, line.slot)
			lines.append(line.id)
	if lines.is_empty() and not watch.is_empty():
		# con-otras-palabras: with the boat far off, or its crew having a swim, there is time for the small talk as well.
		lines = npc_talk.state_lines(watch, key)
		lines.append_array(npc_talk.state_lines(CHAT, key, by))
	if lines.is_empty():
		# la-foto: for the player who talks, so a chat variant holds (Ramón's companion chat).
		lines = npc_talk.state_lines(CHAT, key, by)
	if given.is_empty() and item != null and by.inventory.count_id(item.id) < had:
		given = item.id
	if not given.is_empty():
		# se-te-ve-en-el-cuerpo: something went from hand to hand; what a favour asks for may come out of the bag.
		Giving.handed(by, body.global_position, given)
	# la-gente-distingue: no first meeting for the libreta, whose pages tell of somebody found standing on a cay.
	keeper.say_to(by, body.npc_id, lines, false)


# en-la-cosa: what `member` tells the player `key` that it needs, the most pressing first: a night's rest, no fire,
# food, water (que-cuadre: before food once thirst is what kills it, as its badge says), its pills. One it told them moments ago is on its badge already, so the talk goes on to the next, or
# to anything else (nothing here). A loss nobody has spoken of with them comes before it, in the same talk.
func _need_lines(member: Member, npc_talk: NpcTalk, key: int, by: PlayerBody) -> Array[StringName]:
	var lines: Array[StringName] = []
	for need: StringName in _needs_of(member):
		var told: String = "%s|%d" % [need, key]
		if member.needs_told.has(told):
			continue
		lines = npc_talk.state_lines(need, key)
		if lines.is_empty():
			continue
		member.needs_told[told] = NEED_AGAIN_S
		if need == HUNGRY:
			# lo-que-acaba-de-pasar: told now, so not shouted as soon as the guard leaves.
			member.hunger_waits = false
		var loss := npc_talk.fresh_news(key, by, [] as Array[StringName], true)
		if loss != null:
			npc_talk.mark_told(loss, key)
			if keeper.news != null:
				keeper.news.told_in_talk(member.npc.id, loss.slot)
			lines.push_front(loss.id)
		return lines
	return lines


# la-gente-distingue: no moment for the player `key` to hear who somebody is: a loss nobody has spoken of with them,
# or the hurricane on top of them all.
func _too_grave(npc_talk: NpcTalk, key: int, by: PlayerBody) -> bool:
	if session().climate != null and session().climate.weather_id == NewsKeeper.QUIET_WEATHER:
		return true
	return npc_talk.fresh_news(key, by, [] as Array[StringName], true) != null


# The dialogue states of what `member` needs now, the most pressing first.
func _needs_of(member: Member) -> Array[StringName]:
	var block: CompanionData = member.npc.companion
	var found: Array[StringName] = []
	if CompanionVitals.resting(member.state, block):
		found.append(REST_NEEDED)
	if member.state.afraid:
		found.append(FIRE_AFRAID)
	var parched: bool = block.has_meters and member.state.flask_empty() and member.state.thirst <= _thirst_line()
	if parched:
		found.append(FLASK_EMPTY)
	if block.has_meters and member.state.hunger <= _hunger_line():
		found.append(HUNGRY)
	if member.state.flask_empty() and not parched:
		found.append(FLASK_EMPTY)
	if member.state.out_of_doses():
		found.append(NO_DOSES_TALK)
	return found


# tania: which forecast `body` has for whoever asks: a boat in sight, one about to show, one far off, or none (&"").
func _forecast(body: CompanionBody, block: CompanionData) -> StringName:
	if not block.abilities.has(CompanionData.Ability.PREDICT_PATROL_LOOP):
		return &""
	# lo-que-acaba-de-pasar: its clock stands still in a squall, with the boat tied up in port. In the hurricane
	# there is something else to talk about.
	if LaunchSight.round_in_port(session()):
		return FORECAST_PORT if session().climate != null and session().climate.weather_id != NewsKeeper.QUIET_WEATHER else &""
	var seconds: float = PatrolForecast.next_pass_s(PatrolForecast.boats_of(body))
	if seconds < 0.0:
		return &""
	if PatrolForecast.boats_of(body).any(func(boat: Node) -> bool: return boat.get(&"state_id") == PatrolRoute.State.ANCHORED):
		return FORECAST_ANCHORED
	if seconds <= 0.0:
		return FORECAST_HERE
	return FORECAST_SOON if seconds <= FORECAST_SOON_S else FORECAST_LATER


## Host, as `route` starts from `anchor` with `riders` (IslandRoutes.start_for): every companion
## standing within the boarding radius boards if it may ride that vessel and the vessel has room
## after the players; one left on an island the riders were the last to leave is left behind.
func board(route: RouteData, anchor: Vector2, riders: Array[PlayerBody]) -> void:
	if route == null or not is_host():
		return
	var peers: Array[int] = []
	for rider: PlayerBody in riders:
		peers.append(session().peer_of(rider))
	var taken: int = riders.size()
	var radius_px: float = RouteLauncher.board_radius_px(route, _party_bodies())
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or not _alive(member) or not is_instance_valid(member.body):
			continue
		var block: CompanionData = member.npc.companion
		if member.body.global_position.distance_to(anchor) > radius_px:
			continue
		if not may_ride(block, route, taken, member.state, _talked_round(block, member.state)):
			# tomas: one that asked to stay waves them off; marisol: one standing by that will not
			# ride this vessel says so as it leaves.
			if CompanionVitals.stays(member.state, block):
				_call(member, STAY_WAVE_CALL)
			elif refuses(block, route):
				# la-tabla: a refusal of its own for this route ("refuse_tabla") when the dialogue has one.
				_call(member, _state_or(member, StringName("refuse_%s" % route.id), REFUSE_CALL))
			continue
		taken += block.seats
		# el-almendron: a line of its own as it climbs aboard this route ("board_almendron": Tomás on
		# the car), when the dialogue has one; said before its body leaves the island.
		var boarding: StringName = StringName("board_%s" % route.id)
		if _has_lines(member, boarding):
			_call(member, boarding)
		member.where = Where.ABOARD
		member.night_ashore = false
		member.route_id = route.id
		member.riders = peers.duplicate()
		_free_body(member)
		_tell(member)
	if _nobody_stays(riders):
		for id: StringName in members:
			var member: Member = members[id]
			if member.where == Where.ISLAND and member.fate == EndingRoleData.NpcEndState.ANY and _alive(member):
				_leave_behind(member)


## Whether a companion of `block` may ride `route` with `taken` seats already taken: a vessel it is
## allowed on (any, when its list is empty), room for its seats on a FIXED route, and a swimmers'
## route only if it can swim and, in `state`, no status has it carried (dayana's broken ankle: she
## needs a seat, and nobody carries her through the water). hasta-en-balsa: with `any_vessel` the list of vessels
## does not count (`_talked_round`).
static func may_ride(block: CompanionData, route: RouteData, taken: int, state: CompanionState = null, any_vessel: bool = false) -> bool:
	if block == null or route == null:
		return false
	# tania: in the water, hiding from a squad, it boards nothing; tomas: nor one that asked to stay.
	if state != null and (state.fled or CompanionVitals.stays(state, block)):
		return false
	if not any_vessel and not block.allowed_vessels.is_empty() and not block.allowed_vessels.has(route.vessel):
		return false
	# la-tabla: a board carries the one player who rigged it (one board per rider), never a companion.
	if route.vessel == DataEnums.Vessel.BOARD:
		return false
	match route.capacity_mode:
		RouteData.CapacityMode.FIXED:
			return taken + block.seats <= route.capacity
		RouteData.CapacityMode.PER_SWIMMER:
			return block.can_swim and not swims_too_far(block, route) and not CompanionVitals.carried(state, block)
	return true


## hasta-en-balsa: whether a companion of `block` in `state` asked to stay on this last island and somebody insisted
## until it said yes. That island offers only rafts, so it comes in whatever they have. Every peer knows it: on the last
## island it always asks, and only insisting takes that away.
func _talked_round(block: CompanionData, state: CompanionState) -> bool:
	if block == null or state == null or block.stay_status_id.is_empty() or keeper.travel == null:
		return false
	return keeper.travel.on_last_island() and not CompanionVitals.stays(state, block)


## alfredo: whether `route` makes a companion of `block` swim farther than its longest swim.
static func swims_too_far(block: CompanionData, route: RouteData) -> bool:
	if block == null or block.max_swim_tiles < 0:
		return false
	return CompanionThrow.swim_tiles(route, CrossingTuning.standard().scroll_tiles_per_s) > float(block.max_swim_tiles)


## marisol: whether a companion of `block` refuses `route`'s vessel outright (not a lack of room or a
## status): a vessel off its list, or a swimmers' route when it cannot swim.
static func refuses(block: CompanionData, route: RouteData) -> bool:
	if block == null or route == null:
		return false
	if not block.allowed_vessels.is_empty() and not block.allowed_vessels.has(route.vessel):
		return true
	return route.capacity_mode == RouteData.CapacityMode.PER_SWIMMER and (not block.can_swim or swims_too_far(block, route))


# --- the host's step -------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not is_host():
		return
	var night: bool = _is_night()
	if night != _was_night:
		_night_turned(night)
	_was_night = night
	if members.is_empty():
		return
	var squad: bool = _squad_landed()
	var guard: bool = LaunchSight.squad_out(session())
	for id: StringName in members:
		var member: Member = members[id]
		if member.where != Where.ISLAND or not is_instance_valid(member.body) or member.body.is_queued_for_deletion():
			continue
		if not member.state.alive:
			continue
		member.quiet_s += delta
		# lo-que-acaba-de-pasar: nobody shouts about their pill or their stomach with the guard on the beach.
		if not guard:
			member.hushed = false
			_tell_dose(member)
		var block: CompanionData = member.npc.companion
		var hunger_before: float = member.state.hunger
		for told: String in member.needs_told.keys():
			member.needs_told[told] -= delta
			if member.needs_told[told] <= 0.0:
				member.needs_told.erase(told)
		member.flask = CompanionVitals.step(member.state, member.flask, block, delta)
		# la-jama: it says so once as its hunger falls through the line; en-la-cosa: and not again until it has eaten well.
		if hunger_before > _hunger_line() + _hunger_rearm():
			member.hunger_said = false
		if block.has_meters and member.state.alive and hunger_before > _hunger_line() and member.state.hunger <= _hunger_line() and not member.hunger_said:
			member.hunger_said = true
			member.hunger_waits = true
		# And not over what it has just shouted.
		if member.hunger_waits and not guard and member.quiet_s >= DOSE_AFTER_S:
			member.hunger_waits = false
			if member.state.alive and member.state.hunger <= _hunger_line():
				_call(member, HUNGRY)
		# el-chino: a lit fire near him at night frightens him (his aura sinks the party's Ánimo).
		if block.fire_fear_tiles > 0.0:
			member.state.afraid = member.state.alive and CompanionVitals.frightened(block, member.body.global_position, _is_night(), _fires(member.body))
		# yunior: a shark near him ashore; everyone's Ánimo takes the blow and he shouts.
		if not block.panic_creature_ids.is_empty() and member.state.alive:
			_panic(member)
		var fleeing: bool = block.flees_squads and _flee_step(member, squad, delta)
		member.body.show_state(member.state)
		if not member.state.alive:
			_died(member)
			continue
		if fleeing:
			continue
		_walk(member, delta)
		_use_arm(member, delta)
		_bring(member, delta)
	_tend(delta)


# vale-la-pena, host: a companion who finds things and is well (a dry flask is no matter) tosses one to
# the nearest player as an island begins, and again on a long stay; every peer sees it fly from its
# hands. The run's claims remember each; the turns begin at the island's number.
func _bring(member: Member, delta: float) -> void:
	var block: CompanionData = member.npc.companion
	if block.brings.is_empty() or member.brought >= block.brings_most or keeper.travel == null:
		return
	var need: CompanionNeed.Kind = CompanionNeed.of(member.state, block, _badge_tuning)
	if not CompanionVitals.skills_on(member.state, block) or (need != CompanionNeed.Kind.NONE and need != CompanionNeed.Kind.FLASK):
		return
	member.bring_s += delta
	if member.bring_s < (block.brings_after_s if member.brought == 0 else block.brings_every_s):
		return
	var built: IslandLayout = keeper.travel.island.built if keeper.travel.island != null else null
	# la-otra-mitad: the nearest of those on dry ground: a friend who swims nearer keeps nobody waiting.
	var dry: Array[PlayerBody] = _players().filter(func(one: PlayerBody) -> bool: return built == null or not TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(one.global_position))))
	var player: PlayerBody = CompanionFollow.leader(member.body.global_position, dry)
	if player == null or player.global_position.distance_to(member.body.global_position) > BRING_REACH_TILES * CreatureNav.TILE:
		return
	# What this island already gave (begun again, or gone on with) is not given twice: the next one is.
	var index: int = keeper.travel.history.current_index()
	member.bring_s = 0.0
	while member.brought < block.brings_most:
		var turn: int = member.brought
		member.brought += 1
		if not session().run_record.claim(BRING_CLAIM % [member.npc.id, index, turn], EffectData.Limit.ONCE_PER_RUN, 0):
			continue
		var find: StringName = block.brings[posmod(index - 1 + turn, block.brings.size())]
		# la-gente-tambien: before their feet, not under them, where nobody saw it.
		var at: Vector2 = player.global_position.move_toward(member.body.global_position, BRING_BEFORE_PX)
		if built != null and TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(at))):
			at = player.global_position
		session().spawn_pickup(find, maxi(block.brings_count, 1), at, 0.0, member.body.global_position)
		return


# vale-la-pena, host: a companion who tends (Dayana, Alfredo) gives health back to every living player
# near it who is up; one resting is tended by the night's rest (RestKeeper).
func _tend(delta: float) -> void:
	for player: PlayerBody in _players():
		if player.meters.dead or player.downed or player.left_island or player.rest_state != 0 or player.meters.health >= player.meters.health_max:
			continue
		var rate: float = CompanionSkill.tends_at(player)
		if rate > 0.0:
			player.meters.add(DataEnums.Meter.HEALTH, rate * delta)


# tania: a companion that flees squads runs for the water while a squad lands (unless talked back
# this landing) and waits there, losing health each second it is in the water. True while it is
# fled (the walk after the party waits).
func _flee_step(member: Member, squad: bool, delta: float) -> bool:
	if not squad:
		member.calmed = false
	var state: CompanionState = member.state
	var body: CompanionBody = member.body
	if not state.fled:
		if not squad or member.calmed:
			return false
		var cell: Vector2i = _water_near(body.global_position)
		if cell == NpcPlacement.NO_CELL:
			return false
		state.fled = true
		member.flee_to = IslandLayout.cell_center(cell)
		_call(member, FLEE_CALL)
	var from: Vector2 = body.global_position
	body.global_position = from.move_toward(member.flee_to, MovementModel.RUN_SPEED * PlayerBody.TILE_SIZE * delta)
	if absf(body.global_position.x - from.x) > 0.01:
		body.facing_left = body.global_position.x < from.x
	var built: IslandLayout = keeper.travel.island.built if keeper.travel.island != null else null
	if built != null and TerrainQuery.is_water(built.terrain.terrain_at(CreatureNav.cell_of(body.global_position))):
		state.health = maxf(state.health - member.npc.companion.water_health_per_s * delta, 0.0)
		if state.health <= 0.0:
			state.alive = false
	return true


# tania: the water cell nearest `at` (shallows first, where a player can wade to her and she can
# walk back), within FLEE_SEARCH_CELLS; NO_CELL with none.
func _water_near(at: Vector2) -> Vector2i:
	var built: IslandLayout = keeper.travel.island.built if keeper.travel.island != null else null
	if built == null:
		return NpcPlacement.NO_CELL
	var from: Vector2i = CreatureNav.cell_of(at)
	var best: Vector2i = NpcPlacement.NO_CELL
	var best_score: int = -1
	for dy: int in range(-FLEE_SEARCH_CELLS, FLEE_SEARCH_CELLS + 1):
		for dx: int in range(-FLEE_SEARCH_CELLS, FLEE_SEARCH_CELLS + 1):
			var cell := from + Vector2i(dx, dy)
			var ground: DataEnums.Terrain = built.terrain.terrain_at(cell)
			if not TerrainQuery.is_water(ground):
				continue
			# Deep water only when no shallows are near: the distance counts double.
			var score: int = (dx * dx + dy * dy) * (1 if ground == DataEnums.Terrain.SHALLOWS else 4)
			if best_score < 0 or score < best_score:
				best = cell
				best_score = score
	return best


# tania: whether a patrol's squad is rowing in or ashore on this peer's island.
func _squad_landed() -> bool:
	for node: Node in _creatures():
		var creature := node as Creature
		if creature == null or creature.data == null or creature.data.patrol == null:
			continue
		if creature.squad_state == PatrolRoute.Squad.ROWING_IN or creature.squad_state == PatrolRoute.Squad.ASHORE:
			return true
	return false


## tania, host: the best `stat` factor (MULTIPLY) of the living companions still with the party
## whose skills work (1 with none): her TEXT_FIND_RATE for the run's found pages.
func party_factor(stat: int) -> float:
	var best: float = 1.0
	for id: StringName in members:
		var member: Member = members[id]
		if member.npc == null or member.where == Where.GONE or member.fate != EndingRoleData.NpcEndState.ANY or not _alive(member):
			continue
		if not CompanionVitals.skills_on(member.state, member.npc.companion):
			continue
		best = maxf(best, CompanionVitals.stat_factor(member.npc.companion, stat))
	return best


# yusnavy: a stone at the nearest creature on to someone, and the rope to a swimmer in trouble,
# each on its own wait, while its skills work.
func _use_arm(member: Member, delta: float) -> void:
	var block: CompanionData = member.npc.companion
	member.stone_wait_s = maxf(member.stone_wait_s - delta, 0.0)
	member.rope_wait_s = maxf(member.rope_wait_s - delta, 0.0)
	if not CompanionVitals.skills_on(member.state, block):
		return
	var at: Vector2 = member.body.global_position
	if block.stone_range_tiles > 0.0 and member.stone_wait_s <= 0.0:
		var target: Creature = CompanionThrow.stone_target(block, at, _creatures())
		if target != null:
			member.stone_wait_s = maxf(block.stone_period_s, 0.1)
			member.body.facing_left = target.global_position.x < at.x
			target.struck(CompanionThrow.stone_damage(block), member.body)
			_call(member, STONE_CALL)
	if member.rope_wait_s <= 0.0 and block.abilities.has(CompanionData.Ability.ROPE_THROW):
		var swimmer: PlayerBody = CompanionThrow.rope_target(block, at, _players(), _chased())
		if swimmer != null and _haul(member, swimmer):
			member.rope_wait_s = maxf(block.rope_cooldown_s, 0.1)
			_call(member, ROPE_CALL)


# yusnavy: `swimmer` is hauled ashore on the free dry cell nearest the companion (false when the
# island has none), out of breath no more.
func _haul(member: Member, swimmer: PlayerBody) -> bool:
	if keeper.travel.island == null:
		return false
	var cell: Vector2i = NpcPlacement.cell_for(keeper.travel.island.built, CreatureNav.cell_of(member.body.global_position))
	if cell == NpcPlacement.NO_CELL:
		return false
	swimmer.global_position = IslandLayout.cell_center(cell)
	swimmer.velocity = Vector2.ZERO
	swimmer.model.reset()
	swimmer.winded = false
	return true


# yusnavy, host: the night began (every companion ashore now starts its night's rest) or ended (one
# that spent the whole night ashore is rested: its statuses cured by a night's rest go).
func _night_turned(night: bool) -> void:
	for id: StringName in members:
		var member: Member = members[id]
		var ashore: bool = member.where == Where.ISLAND and is_instance_valid(member.body) and member.state != null and member.state.alive
		if night:
			member.night_ashore = ashore
			continue
		if member.night_ashore and ashore and CompanionVitals.rest_cures(member.state, member.npc.companion):
			member.body.show_state(member.state)
		member.night_ashore = false
		if ashore:
			_take_dose(member)


# alfredo, host, at dawn: a companion ashore with a daily dose takes one, or loses health without.
func _take_dose(member: Member) -> void:
	var block: CompanionData = member.npc.companion
	if block.daily_item_id.is_empty():
		return
	if member.state.doses > 0:
		member.state.doses -= 1
		# Nobody says good morning with the roof flying off.
		var storm: HurricaneKeeper = HurricaneKeeper.of(session())
		if storm == null or not storm.is_blowing():
			member.dose_call = DOSE_CALL
	else:
		member.state.health = maxf(member.state.health - block.daily_miss_health, 0.0)
		if member.state.health <= 0.0:
			member.state.alive = false
		member.dose_call = NO_DOSE_CALL
	if not member.state.alive or not LaunchSight.squad_out(session()):
		_tell_dose(member, not member.state.alive)
	member.body.show_state(member.state)
	if not member.state.alive:
		_died(member)


# lo-que-acaba-de-pasar, host: `member`'s word about this dawn's pill, once what it shouted last has been read (at
# once when it is its last word).
func _tell_dose(member: Member, now: bool = false) -> void:
	if member.dose_call.is_empty() or (member.quiet_s < DOSE_AFTER_S and not now):
		return
	var state: StringName = member.dose_call
	member.dose_call = &""
	_call(member, state)


# Host, yunior: each creature `member` fears that has come near it and has not frightened it yet
# this landing costs every living player its block's panic morale; it shouts once for them all.
func _panic(member: Member) -> void:
	var block: CompanionData = member.npc.companion
	var fresh: bool = false
	for creature: Creature in panic_sources(block, member.body.global_position, _creatures()):
		var key: int = creature.get_instance_id()
		if member.panicked.has(key):
			continue
		member.panicked[key] = true
		_weigh(block.panic_morale)
		fresh = true
	if fresh:
		_call(member, SHARK_PANIC)


## yunior: the creatures of `creatures` that frighten a companion of `block` standing at `at`:
## alive, of its panic creatures, within its panic range. None for a block without panic creatures.
static func panic_sources(block: CompanionData, at: Vector2, creatures: Array[Node]) -> Array[Creature]:
	var found: Array[Creature] = []
	if block == null or block.panic_creature_ids.is_empty() or block.panic_tiles <= 0.0:
		return found
	var reach: float = block.panic_tiles * CreatureNav.TILE
	for node: Node in creatures:
		if not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		var creature := node as Creature
		if creature == null or creature.data == null or creature.slain or not block.panic_creature_ids.has(creature.data.id):
			continue
		if creature.global_position.distance_to(at) <= reach:
			found.append(creature)
	return found


# The creatures of this peer's world (the session's creature group), for a companion's stones.
func _creatures() -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in get_tree().get_nodes_in_group(Creature.GROUP):
		if node.multiplayer == multiplayer and not node.is_queued_for_deletion():
			found.append(node)
	return found


# The players a creature of this peer's world chases now.
func _chased() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for node: Node in _creatures():
		var creature := node as Creature
		if creature != null and creature.brain != null and is_instance_valid(creature.brain.chase_target) and not found.has(creature.brain.chase_target):
			found.append(creature.brain.chase_target)
	return found


# la-tabla: `preferred` when `member`'s dialogue has lines for it, else `fallback`.
func _state_or(member: Member, preferred: StringName, fallback: StringName) -> StringName:
	return preferred if _has_lines(member, preferred) else fallback


# Whether `member`'s dialogue has a state `state` with lines.
func _has_lines(member: Member, state: StringName) -> bool:
	var npc_talk := keeper.talk_of(member.npc.id) if member.npc != null else null
	if npc_talk == null or npc_talk.dialogue == null:
		return false
	for found: DialogueStateData in npc_talk.dialogue.states:
		if found != null and found.state == state and not found.lines.is_empty():
			return true
	return false


# Every peer sees companion `member` call out the next line of its dialogue state `state`.
func _call(member: Member, state: StringName) -> void:
	member.calls += 1
	call_out.rpc(String(member.npc.id), String(state), member.calls - 1)


func _walk(member: Member, delta: float) -> void:
	var body: CompanionBody = member.body
	# yunior: one that follows its first feeder walks after that player while they can be followed.
	var leader: PlayerBody = _feeder_of(member)
	if leader == null:
		leader = CompanionFollow.leader(body.global_position, _players())
	if leader == null:
		return
	if member.follow == null:
		member.follow = CompanionFollow.for_island(keeper.travel.island.built if keeper.travel.island != null else null)
	var block: CompanionData = member.npc.companion
	# dayana: an active status (her ankle) slows the walk and rules out the run.
	var factor: float = CompanionVitals.walk_factor(member.state, block)
	var walk: float = MovementModel.WALK_SPEED * factor
	var run: float = MovementModel.RUN_SPEED * factor if CompanionVitals.can_run(member.state, block) else walk
	var from: Vector2 = body.global_position
	var to: Vector2 = member.follow.step(from, leader.global_position, walk, run, delta)
	if to != from:
		body.global_position = to
		if absf(to.x - from.x) > 0.01:
			body.facing_left = to.x < from.x


func _is_night() -> bool:
	var run_session := session()
	return run_session.climate != null and run_session.climate.phase == DataEnums.DayPhase.NIGHT


# The lit fires of `body`'s peer (the lit fires group), by position.
func _fires(body: CompanionBody) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for node: Node in get_tree().get_nodes_in_group(PlayerBody.FIRE_GROUP):
		var fire := node as Node2D
		if fire != null and fire.multiplayer == body.multiplayer and not fire.is_queued_for_deletion():
			found.append(fire.global_position)
	return found


func _players() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null:
			found.append(player)
	return found


# --- joining, landing, losing (host) ---------------------------------------------------------------

# `gain`, `feeder` (yunior): the hunger of the meal it joins on, and the player who handed it over.
func _join(id: StringName, at: Vector2, gain: float = 0.0, feeder: PlayerBody = null) -> void:
	if has_joined(id) or not is_host():
		return
	var npc_talk := keeper.talk_of(id)
	if npc_talk == null or npc_talk.npc.companion == null:
		return
	var member := Member.new()
	member.npc = npc_talk.npc
	member.state = CompanionState.starting(member.npc)
	member.state.hunger = minf(member.state.hunger + maxf(gain, 0.0), CompanionState.FULL)
	member.feeder = feeder if is_instance_valid(feeder) else null
	member.flask = member.npc.companion.flask_max
	# lo-que-acaba-de-pasar: whoever joins with the guard already ashore has made up their mind to stay.
	member.calmed = _squad_landed()
	members[id] = member
	if keeper.news != null:
		keeper.news.joined(id)
	session().run_record.set_flag(StringName(ALIVE_FLAG % id))
	if not session().multiplayer.get_peers().is_empty():
		joined_party.rpc(String(id))
	keeper.withdraw(id, true)
	_spawn(member, at)


func _spawn(member: Member, at: Vector2) -> void:
	member.where = Where.ISLAND
	member.load_serial = _loads
	member.follow = null
	member.night_ashore = false
	member.bring_s = 0.0
	member.brought = 0
	# yunior: a new landing starts clean (each creature frightens it once a landing).
	member.panicked.clear()
	member.body = session().spawn_companion(member.npc.id, at)
	if member.body != null:
		member.body.show_state(member.state)
	_tell(member)
	_arrived(member)


# Host, tomas: `member` stands on this island with the party (joined or landed): one that reveals
# routes marks and names them; one with a stay status asks to stay once it reaches the last island.
func _arrived(member: Member) -> void:
	if not is_instance_valid(member.body):
		return
	var block: CompanionData = member.npc.companion
	if block.abilities.has(CompanionData.Ability.REVEAL_ROUTES_ON_ARRIVAL) and CompanionVitals.skills_on(member.state, block):
		var routes := session().get_node_or_null(^"Routes") as IslandRoutes
		var found: Array[StringName] = routes.reveal_all() if routes != null else [] as Array[StringName]
		if not found.is_empty():
			member.calls += 1
			call_routes.rpc(String(member.npc.id), String(REVEAL_CALL), member.calls - 1, PackedStringArray(found))
	# los-encargos: its call for the last island, once a run, while its flag is set.
	_last_island_call(member)
	if block.stay_status_id.is_empty() or keeper.travel == null or not keeper.travel.on_last_island():
		return
	var asks: bool = member.state.statuses.has(block.stay_status_id)
	# un-si-es-un-si: in a kept run gone on with, whoever was talked round does not ask again; whoever still asks says so.
	if member.stay_asked and not asks:
		return
	member.stay_asked = true
	if not asks:
		member.state.statuses.append(block.stay_status_id)
	member.body.show_state(member.state)
	# el-mismo-final: every peer knows before anyone sails, so every card counts it as staying.
	_tell(member)
	_call(member, ASK_STAY_CALL)


## Host, los-encargos: a favour of NPC `id` was just paid; one that travels with the party and
## stands on the last island makes its call there if that favour set its flag.
func favour_done(id: StringName) -> void:
	var member: Member = members.get(id)
	if member != null and is_host():
		_last_island_call(member)


# Host, los-encargos: `member` calls out its last-island line (CompanionData.last_island_call) to
# every peer, once a run: on the journey's last island, alive and ashore, while its flag is set.
func _last_island_call(member: Member) -> void:
	var block: CompanionData = member.npc.companion
	if block == null or block.last_island_call.is_empty() or member.last_called:
		return
	if member.where != Where.ISLAND or not _alive(member) or not is_instance_valid(member.body):
		return
	if keeper.travel == null or not keeper.travel.on_last_island():
		return
	if not block.last_island_call_flag.is_empty() and not session().run_record.has_flag(block.last_island_call_flag):
		return
	member.last_called = true
	_call(member, block.last_island_call)


# Lands an aboard companion beside the first living rider of its route, or loses it at sea.
func _land(member: Member) -> void:
	var rider: PlayerBody = null
	for peer_id: int in member.riders:
		var player := session().body(peer_id)
		if player != null and not player.meters.dead:
			rider = player
			break
	if rider == null:
		_lost_at_sea(member)
		return
	var block: CompanionData = member.npc.companion
	# marisol: the vessel broke under one who cannot swim and nothing was left to hold it up.
	if not _held_up(member):
		_lost_at_sea(member)
		return
	# yusnavy: a long swim hurts its arm.
	var route: RouteData = null
	if not member.route_id.is_empty():
		route = GameState.content.get_entry(&"routes", member.route_id) as RouteData
	if CompanionThrow.hurts(block, route, CrossingTuning.standard().scroll_tiles_per_s) and not member.state.statuses.has(block.swim_injury_status_id):
		member.state.statuses.append(block.swim_injury_status_id)
	var at: Vector2 = rider.global_position
	if keeper.travel.island != null:
		var cell: Vector2i = NpcPlacement.cell_for(keeper.travel.island.built, CreatureNav.cell_of(rider.global_position))
		if cell != NpcPlacement.NO_CELL:
			at = IslandLayout.cell_center(cell)
	_spawn(member, at)


func _leave_behind(member: Member) -> void:
	member.where = Where.GONE
	session().run_record.clear_flag(StringName(ALIVE_FLAG % member.npc.id))
	# tomas: one that asked to stay stays, alive and of its own will: no loss.
	if _asked_to_stay(member):
		member.fate = EndingRoleData.NpcEndState.STAYED
		session().run_record.set_flag(StringName(STAYED_FLAG % member.npc.id))
		_tell(member)
		return
	member.fate = EndingRoleData.NpcEndState.LEFT_BEHIND
	session().run_record.set_flag(StringName(LEFT_FLAG % member.npc.id))
	# marisol: leaving her weighs on everyone.
	_weigh(member.npc.companion.left_behind_morale)
	_tell(member)


# Host, tomas: the first time it is talked to while another living companion stands on this island
# and it has lines for that one (`chat_<id>`: his apology to Marisol's belly), those lines, once.
func _chat_with_other(member: Member, npc_talk: NpcTalk, key: int) -> Array[StringName]:
	for id: StringName in members:
		var other: Member = members[id]
		if other == member or member.chatted.has(id) or other.where != Where.ISLAND or not _alive(other):
			continue
		var lines: Array[StringName] = npc_talk.state_lines(StringName("chat_%s" % id), key)
		if not lines.is_empty():
			member.chatted.append(id)
			return lines
	return [] as Array[StringName]


# Host: every living player's morale changes by `weight` (0: nothing).
func _weigh(weight: float) -> void:
	if weight == 0.0:
		return
	for player: PlayerBody in _players():
		if not player.meters.dead:
			player.meters.add(DataEnums.Meter.MORALE, weight)


# Gone at sea: dead, out of the party for good.
func _lost_at_sea(member: Member) -> void:
	member.state.alive = false
	member.where = Where.GONE
	_died(member)


# marisol: whether `member` came through its crossing afloat: true unless its vessel broke (the
# crossing that ended for its riders on its route) while it cannot swim or must be carried and no
# spare tube or float was left for it. Companions of the same crossing take them in join order.
func _held_up(member: Member) -> bool:
	var block: CompanionData = member.npc.companion
	if block.can_swim and not CompanionVitals.carried(member.state, block):
		return true
	var result: CrossingResult = _result_of(member)
	if result == null or not result.broken:
		return true
	var helps: int = result.tubes_left + result.floats_worn
	for id: StringName in members:
		var other: Member = members[id]
		if other == member:
			break
		var other_block: CompanionData = other.npc.companion
		if other.route_id == member.route_id and (not other_block.can_swim or CompanionVitals.carried(other.state, other_block)) and _result_of(other) == result:
			helps -= 1
	return helps > 0


# The result of the crossing `member` rode: one of its route that ended for one of its riders.
func _result_of(member: Member) -> CrossingResult:
	if member.route_id.is_empty() or keeper.travel == null:
		return null
	for result: CrossingResult in keeper.travel.landed_results:
		if result.route_id != member.route_id:
			continue
		for peer: int in member.riders:
			if result.riders.has(peer):
				return result
	return null


# Host, marisol: a capture's outcome moves the whole party; every living companion on the island
# goes with it, riding with every living player, and lands beside the first of them.
func _carry_all(_onward: bool) -> void:
	if not is_host():
		return
	var peers: Array[int] = []
	for peer_id: int in session().peer_ids():
		var player := session().body(peer_id)
		if player != null and not player.meters.dead:
			peers.append(peer_id)
	for id: StringName in members:
		var member: Member = members[id]
		if member.fate != EndingRoleData.NpcEndState.ANY or not _alive(member):
			continue
		# Taken with everybody on the beach, or on the vessel with whoever it rode with.
		if member.where == Where.ISLAND or (member.where == Where.ABOARD and member.riders.any(func(peer: int) -> bool: return peers.has(peer))):
			session().run_record.set_flag(StringName(CAUGHT_FLAG % id))
		if member.where != Where.ISLAND:
			continue
		member.where = Where.ABOARD
		member.night_ashore = false
		member.route_id = &""
		member.riders = peers.duplicate()
		# tania: taken out of the water with everyone else.
		member.state.fled = false
		member.calmed = false
		_free_body(member)
		_tell(member)


## Host, seguir-sin: the party goes on from here without a friend who is away. Every living companion on the island
## comes too, but one who asked to stay, who stays as when the last player crosses.
func go_along() -> void:
	if not is_host():
		return
	for id: StringName in members:
		var member: Member = members[id]
		if member.where == Where.ISLAND and member.fate == EndingRoleData.NpcEndState.ANY and _alive(member) and _asked_to_stay(member):
			_leave_behind(member)
	_carry_all(true)


func _died(member: Member) -> void:
	member.fate = EndingRoleData.NpcEndState.DIED
	session().run_record.clear_flag(StringName(ALIVE_FLAG % member.npc.id))
	_tell(member)
	# en-la-cosa: this peer's player reads it; the others hear of it in `receive_member`.
	session().companion_died.emit(member.npc.id)


## Host, el-entierro (npcs-dialogue "A buried companion's body"): companion `id`, dead, was laid in its
## grave: the body that lay where it fell goes from every peer (and its badge with it). Its record keeps
## its fate for the endings. Returns whether a body went.
func lay_to_rest(id: StringName) -> bool:
	var member: Member = members.get(id)
	if member == null or not is_host() or member.fate != EndingRoleData.NpcEndState.DIED:
		return false
	if not is_instance_valid(member.body) or member.body.is_queued_for_deletion():
		return false
	_free_body(member)
	return true


func _free_body(member: Member) -> void:
	if is_instance_valid(member.body):
		member.body.queue_free()
	member.body = null
	member.follow = null


# True when no living player stays on the island once `riders` leave it.
func _nobody_stays(riders: Array[PlayerBody]) -> bool:
	for player: PlayerBody in _players():
		if riders.has(player) or player.meters.dead or player.left_island:
			continue
		return false
	return true


func _alive(member: Member) -> bool:
	if member.state != null and is_host():
		return member.state.alive
	if member.fate == EndingRoleData.NpcEndState.DIED:
		return false
	var body := body_of(member.npc.id) if member.where == Where.ISLAND else null
	return body == null or body.alive


func _a_rider_lives(member: Member) -> bool:
	for peer_id: int in member.riders:
		var player := session().body(peer_id)
		if player != null and not player.meters.dead:
			return true
	return false


# dayana: the active status of `body` that `by`'s held item helps cure, or null.
func _cure_in_hand(body: CompanionBody, by: PlayerBody) -> CompanionStatusData:
	var item := held_item(by)
	if item == null or body.data == null or not body.alive:
		return null
	return CompanionVitals.status_cured_by(CompanionState.of_node(body), body.data.companion, item.id)


# Host, dayana: `by` cures `status` of `member` if they carry one of each of its items, all taken.
# False (nothing taken) when one is missing.
func _cure(member: Member, status: CompanionStatusData, by: PlayerBody) -> bool:
	for id: StringName in status.cure_item_ids:
		if by.inventory.count_id(id) < 1:
			return false
	for id: StringName in status.cure_item_ids:
		by.inventory.remove_id(id, 1)
	member.state.statuses.erase(status.id)
	if is_instance_valid(member.body):
		member.body.show_state(member.state)
	return true


# alfredo: whether `by` holds the item `body` takes each day.
func _dose_in_hand(body: CompanionBody, by: PlayerBody) -> bool:
	var item := held_item(by)
	if item == null or body.data == null or not body.alive:
		return false
	return not body.data.companion.daily_item_id.is_empty() and item.id == body.data.companion.daily_item_id


# How much flask `by`'s held item would pour into `body`'s, 0 for none or a full flask.
func _fill_in_hand(body: CompanionBody, by: PlayerBody) -> float:
	var item := held_item(by)
	if item == null or body.data == null:
		return 0.0
	var block: CompanionData = body.data.companion
	if body.flask >= 1.0:
		return 0.0
	return CompanionVitals.fill_of(block, item.id)


# la-jama: whether `by` holds food a living companion with meters could be handed (not what its
# flask takes: that is drink).
func _food_in_hand(body: CompanionBody, by: PlayerBody) -> bool:
	var item := held_item(by)
	if item == null or body.data == null or body.data.companion == null or not body.alive:
		return false
	var block: CompanionData = body.data.companion
	return block.has_meters and _meal_of(item, block, by) > 0.0


# The hunger `item`, in `by`'s hand, gives a companion of `block`; 0 for none. la-jama: what its flask
# takes is drink, never food (a coconut still fills the flask). lo-que-dice-la-tarjeta: nor is a can that
# `by` carries nothing to open, so nobody turns it down for being raw or rotten.
static func _meal_of(item: ItemData, block: CompanionData, by: PlayerBody) -> float:
	if item == null or CompanionVitals.fill_of(block, item.id) > 0.0 or ItemUser.missing_opener(item, by) != DataEnums.Capability.NONE:
		return 0.0
	return CompanionVitals.food_gain(item)


## Every peer, lo-que-dice-la-tarjeta: the tool `by` is missing to open the food in their hand for a
## companion of `block`, or NONE. The prompt over it says so (InteractPrompt.tool_lines).
static func missing_tool(block: CompanionData, by: PlayerBody) -> DataEnums.Capability:
	var item := held_item(by)
	if block == null or not block.has_meters or CompanionVitals.food_gain(item) <= 0.0:
		return DataEnums.Capability.NONE
	return ItemUser.missing_opener(item, by)


# Host, la-jama: `member` is handed `item` from `by`'s hand: it eats one (its hunger rises by `gain`)
# or turns it down. Returns the dialogue state to say.
func _feed(member: Member, by: PlayerBody, item: ItemData, gain: float) -> StringName:
	var block: CompanionData = member.npc.companion
	if member.state.hunger >= block.fed_full_at:
		return FOOD_FULL
	if not _eats(item, by) or not ItemUser.hand_over_one(by, by.held_slot):
		return _refusal(item, by)
	member.state.hunger = minf(member.state.hunger + gain, CompanionState.FULL)
	if is_instance_valid(member.body):
		member.body.show_state(member.state)
	# yunior: a meal while its feeder cannot be followed makes the giver its feeder.
	if block.follow_mode == CompanionData.FollowMode.FIRST_FEEDER and _feeder_of(member) == null:
		member.feeder = by
		member.feeder_key = 0
	# en-la-cosa: a bite that leaves it about as hungry as before is no meal.
	return FED if member.state.hunger > _hunger_line() + _hunger_rearm() else _state_or(member, FED_POCO, FED)


# Host, la-jama: whether a companion eats `item` from `by`'s hand: nothing harmful (raw, poisonous),
# no plant the party has not named, nothing rotten.
func _eats(item: ItemData, by: PlayerBody) -> bool:
	var record: RunRecord = session().run_record if session() != null else null
	if CompanionVitals.harmful_food(item, record) or PlantLooks.hides(item, session()):
		return false
	return Spoilage.state_at(by, by.held_slot) != Spoilage.State.PODRIDO


# Host, lo-que-dice-la-tarjeta: what a companion says of the `item` it will not eat from `by`'s hand: raw,
# rotten or unknown, or, with nothing else wrong with it, the red tide.
func _refusal(item: ItemData, by: PlayerBody) -> StringName:
	var sound: bool = Spoilage.state_at(by, by.held_slot) != Spoilage.State.PODRIDO and not PlantLooks.hides(item, session())
	return FOOD_RED_TIDE if sound and not CompanionVitals.harmful_food(item) else FOOD_REFUSED


# Host, yunior: `member`'s feeder while that player can be followed (alive, on the island and not at
# sea, neither held nor taken), or null.
func _feeder_of(member: Member) -> PlayerBody:
	if not is_instance_valid(member.feeder) or member.feeder.is_queued_for_deletion():
		return null
	var player: PlayerBody = member.feeder
	if player.left_island or player.captive or player.taken or not CoopSession.is_alive(player):
		return null
	# la-vuelta: at sea their body is out on the crossing, long before they count as off the island.
	var run_session := session() if keeper != null else null
	if run_session != null and run_session.has_left(run_session.peer_of(player)):
		return null
	return player


# la-jama: the hunger at or under which a companion is hungry.
func _hunger_line() -> float:
	return _badge_tuning.hunger_need_at if _badge_tuning != null else 30.0


# que-cuadre: the thirst at or under which its badge asks for water.
func _thirst_line() -> float:
	return _badge_tuning.thirst_need_at if _badge_tuning != null else 30.0


# en-la-cosa: how far over that line a companion must have eaten to be hungry anew.
func _hunger_rearm() -> float:
	return _badge_tuning.hunger_rearm if _badge_tuning != null else 15.0


# --- every peer ------------------------------------------------------------------------------------

func _tell(member: Member) -> void:
	if is_host() and not session().multiplayer.get_peers().is_empty():
		receive_member.rpc(String(member.npc.id), member.where, member.fate, PackedInt32Array(member.riders), _asked_to_stay(member))


## Every client, from the host: companion `npc_id` joined the party; its standing figure goes.
@rpc("authority", "call_remote", "reliable")
func joined_party(npc_id: String) -> void:
	if not _is_from_host():
		return
	var id := StringName(npc_id)
	_member_of(id)
	keeper.withdraw(id, true)


## Every peer, from the host (yusnavy): companion `npc_id` calls out line `index` (wrapping) of its
## dialogue state `state_name` over its body, as the standing NPCs' calls are shown (lines that take turns
## in the one this peer's player has not read, a-grito-limpio); a line in another
## companion's voice (hablando-se-entiende) shows over that one.
@rpc("authority", "call_local", "reliable")
func call_out(npc_id: String, state_name: String, index: int) -> void:
	if not _is_from_host() or index < 0:
		return
	var id := StringName(npc_id)
	var npc_talk := keeper.talk_of(id)
	var body := body_of(id)
	if npc_talk == null or npc_talk.dialogue == null or body == null:
		return
	body.called.emit(StringName(state_name))
	# nadie-empieza-de-cero: what is said over a head was said too, and Gritos keeps it.
	var line := keeper.gritos.line(session(), npc_talk, StringName(state_name), index)
	if line == null:
		return
	last_call = line.id
	keeper.note_call(npc_talk, StringName(state_name), index)
	if line.speaker_id != id and members.has(line.speaker_id):
		body = body_of(line.speaker_id)
	if members.has(body.npc_id if body != null else id):
		members[body.npc_id if body != null else id].quiet_s = 0.0
	if body != null:
		session().call_shown.emit(body, DeathLines.text(line, CoopSession.locale_of(session())))


## Every peer, from the host (tomas): companion `npc_id` calls out line `index` (wrapping) of its
## dialogue state `state_name`, its `%s` filled with the names of `route_ids` in this peer's locale.
@rpc("authority", "call_local", "reliable")
func call_routes(npc_id: String, state_name: String, index: int, route_ids: PackedStringArray) -> void:
	if not _is_from_host() or index < 0 or route_ids.size() > MAX_NAMED_ROUTES:
		return
	var id := StringName(npc_id)
	var npc_talk := keeper.talk_of(id)
	if npc_talk == null or npc_talk.dialogue == null:
		return
	var locale: String = CoopSession.locale_of(session())
	var names := PackedStringArray()
	for route_id: String in route_ids:
		var route := GameState.content.get_entry(&"routes", StringName(route_id)) as RouteData
		if route != null:
			names.append(route.get_display_name(locale))
	if names.is_empty():
		return
	var line := keeper.gritos.line(session(), npc_talk, StringName(state_name), index)
	if line == null:
		return
	last_call = line.id
	var body := body_of(id)
	var text: String = DeathLines.text(line, locale)
	if body != null and text.contains("%s"):
		session().call_shown.emit(body, text % ", ".join(names))


# tomas: whether an active status keeps `member` where it is of its own will: the host asks its
# state, a client what the host told it.
func _asked_to_stay(member: Member) -> bool:
	if member.state != null:
		return CompanionVitals.stays(member.state, member.npc.companion)
	return member.stays


## Every client, from the host: where companion `npc_id` is, its fate, its route's riders and whether
## it asked to stay.
@rpc("authority", "call_remote", "reliable")
func receive_member(npc_id: String, where: int, fate: int, riders: PackedInt32Array, stays: bool) -> void:
	if not _is_from_host() or where < 0 or where >= Where.size() or fate < 0 or fate >= EndingRoleData.NpcEndState.size() or riders.size() > MAX_RIDERS:
		return
	var known: bool = members.has(StringName(npc_id))
	var member := _member_of(StringName(npc_id))
	if member == null:
		return
	# en-la-cosa: a joiner told of one who died before they came reads nothing.
	if known and fate == EndingRoleData.NpcEndState.DIED and member.fate != fate:
		session().companion_died.emit(member.npc.id)
	member.where = where as Where
	member.fate = fate
	member.stays = stays
	member.riders.assign(Array(riders))


# A client's record of `id` (made on first word of it), or null for an id that is no companion.
func _member_of(id: StringName) -> Member:
	if members.has(id):
		return members[id]
	var npc := GameState.content.get_entry(NpcKeeper.CONTENT_TYPE, id) as NpcData
	if npc == null or npc.companion == null:
		return null
	var member := Member.new()
	member.npc = npc
	members[id] = member
	return member


# los-delfines-del-musico: the players of the session, for a route's boarding radius.
func _party_bodies() -> Array[PlayerBody]:
	var found: Array[PlayerBody] = []
	var run_session: CoopSession = session()
	if run_session == null:
		return found
	for peer: int in run_session.peer_ids():
		var player := run_session.body(peer)
		if player != null:
			found.append(player)
	return found
