class_name BuildSite
extends Node2D
## A shared build (crafting-inventory "Shared builds"): any player deposits the recipe's inputs
## from their own inventory, progress is shared, and work advances only once every input is in.
## One player can deposit everything and do all the work. A recipe with stages (island-pressure) is
## worked stage by stage: progress stays one shared value, the stage being worked is derived from it,
## and work stops at the end of the last stage whose inputs are in. When it completes it becomes the
## structure scene named by the recipe id (game/scenes/structures/<id>.tscn).
## A synced site (the level's raft site, or one placed at a bench) has the host push its item and
## tag deposits and its progress to every client, and a client asks for the live state when it is
## ready (a joiner gets only the spawn payload otherwise); a level site the host already built is
## answered as built, so a joiner's copy becomes its structure too. A site placed at a bench (`spawned`)
## becomes its structure through the session: the host spawns the structure once, on every peer,
## runs its build effects alone and frees the site; no peer builds it locally.

signal completed(structure: Node)

## Every build site joins it, so the HUD and the host can find the unfinished ones.
const GROUP: StringName = &"build_sites"
## The recipe of the raft, the one thing built that lies long on the beach.
const RAFT: StringName = &"raft"
## How near, pixels, a site stands to where the work on it is said to be.
const AT_PX: float = 2.0
const STRUCTURE_PATH: String = "res://scenes/structures/%s.tscn"
## A synced site pushes its state to the clients each time progress moved this much (1/120 of
## the build; provisional).
const PUSH_EVERY: float = 1.0 / 120.0
## Progress this close to a stage's end counts as at it.
const STAGE_EPSILON: float = 0.000001
## sin-apretar: how long a client may wait to hear what its press put in.
const ANSWER_S: float = 0.5
## de-la-mano-al-sitio: what goes into a site that shows only its stakes lands here from its place.
const STAKES_PX: Vector2 = Vector2(0.0, -3.0)

var recipe: RecipeData
var climate: ClimateState = null
var deposited: Dictionary[StringName, int] = {}
## Tag deposits, by ItemTag value.
var tags_deposited: Dictionary[int, int] = {}
## True once the site became its structure.
var built: bool = false
## Placed by a level on every peer at the same path: the host pushes its state to the clients.
var synced: bool = false
## Placed at a bench through the session's entity spawner: completion goes through the session.
var spawned: bool = false
## Name the finished structure takes (empty keeps the scene's own), so its path matches on every peer.
var structure_name: StringName = &""
## la-travesia "Per head": the level's raft site asks more of some inputs for each living, connected
## player past the first (DifficultyScaling.crewed). The host sets the party and tells the clients.
var party_scaled: bool = false
## The party the recipe is scaled for (1: the recipe as written).
var party: int = 1
## de-a-dos: the party's peer ids in the order of their places (ErrandDeal), dealt by the host as
## they land and told to every client; whoever is not in it comes after. Empty until then, and alone.
var turns: Array[int] = []
var _base_recipe: RecipeData = null
var _progress: float = 0.0
## el-polvo: this peer saw the build under way (some progress before it was built).
var _saw_work: bool = false
var _pushed_progress: float = 0.0
## obra-vieja: a synced client's copy has had the host's state at least once.
var _state_received: bool = false
# primero-el-remiendo, host: what the last deposit put in, by item id.
var _put_in: Dictionary[StringName, int] = {}

@onready var interactable: Interactable = $Interactable


func _enter_tree() -> void:
	add_to_group(GROUP)
	add_to_group(BodyTask.LIES_LONG)


## The site that stands at `at`, or null: a player's work there is told by its place alone (BodyTask, WorkShown).
static func standing_at(tree: SceneTree, at: Vector2) -> BuildSite:
	for node: Node in tree.get_nodes_in_group(GROUP):
		var site := node as BuildSite
		if site != null and site.recipe != null and site.global_position.distance_to(at) <= AT_PX:
			return site
	return null


## lo-que-se-ve: the raft's site answers from anywhere on the raft being built, not only at its cell; any other
## site from its cell alone.
func drawn_distance(from: Vector2) -> float:
	return Raft.hull_distance(self, from) if recipe != null and recipe.id == RAFT else INF


## de-la-mano-al-sitio: what a player at `from` (global) who works here is turned to: the raft where it lies drawn.
func aim_from(from: Vector2) -> Vector2:
	return Raft.aim_at(self, from) if recipe != null and recipe.id == RAFT else global_position


## quien-cae-suelta: the side of it that is nearest to `from` (global), for whoever steps up to it.
func near_side(from: Vector2) -> Vector2:
	return aim_from(from)


func _ready() -> void:
	interactable.hold_time_s = 0.0
	interactable.interacted.connect(_on_interacted)
	ask_for_state()
	var session := CoopSession.of(self)
	if session != null:
		session.player_rebound.connect(_on_player_rebound)


# uno-pa-cada-uno: a friend who dropped comes back with a new peer id and takes their own place again. Whoever the
# deal does not know went by their number: that order is written down first, or the new number would change it.
func _on_player_rebound(old_peer: int, new_peer: int, _body: PlayerBody) -> void:
	# The site of an island taken down for the host's is out of the tree before it is freed, and still hears this.
	var session := CoopSession.of(self)
	if session == null or turns.has(new_peer):
		return
	var rest: Array[int] = []
	for peer: int in session.peer_ids():
		var was: int = old_peer if peer == new_peer else peer
		if not turns.has(was):
			rest.append(was)
	rest.sort()
	turns.append_array(rest)
	if turns.has(old_peer):
		turns[turns.find(old_peer)] = new_peer


## The interact prompt names what is being built: the recipe.
func prompt_target(_by: Node, locale: String) -> String:
	return recipe.get_display_name(locale) if recipe != null else ""


## Moves matching inputs from the player's inventory into the site; returns the units moved.
func deposit(player: PlayerBody) -> int:
	_put_in.clear()
	var moved: int = 0
	for id: StringName in recipe.inputs:
		var take: int = mini(recipe.inputs[id] - deposited.get(id, 0), player.inventory.count_id(id))
		if take > 0 and player.inventory.remove_id(id, take):
			deposited[id] = deposited.get(id, 0) + take
			_note_given(player, id, take)
			moved += take
	for tag: DataEnums.ItemTag in recipe.input_tags:
		var need: int = recipe.input_tags[tag] - tags_deposited.get(tag, 0)
		var taken: Array[StringName] = player.inventory.take_tag(tag, need)
		tags_deposited[tag] = tags_deposited.get(tag, 0) + taken.size()
		for id: StringName in taken:
			_note_given(player, id, 1)
		moved += taken.size()
	if moved > 0:
		_show_given(player, _put_in)
		_push_state()
	return moved + _hand_in(player)


# de-la-mano-al-sitio: `given`, already counted in, goes out of `player`'s hands on every peer, or from where it lay.
func _show_given(player: PlayerBody, given: Dictionary[StringName, int], from: Vector2 = Vector2.INF) -> void:
	var before: Dictionary[StringName, int] = {}
	for id: StringName in given:
		before[id] = maxi(deposited.get(id, 0) - given[id], 0)
	PutFly.tell_all(self, player, before, given, from)


## de-la-mano-al-sitio: where `count` more of `id` come to lie on `had` of it (global pixels): in their places in the
## raft's site, else by the stakes.
func put_spot(id: StringName, had: int, count: int) -> Vector2:
	var look := get_node_or_null(^"Look") as StructureLook
	var spot: Vector2 = look.piece_spot(id, had, count) if look != null else Vector2.INF
	return spot if spot.is_finite() else global_position + STAKES_PX


## de-la-mano-al-sitio: it landed at `at` (global pixels), and the ground gives up its dust.
func put_landed(_id: StringName, at: Vector2) -> void:
	var session := CoopSession.of(self)
	if session != null:
		var here: Vector2 = session.to_local(at)
		PropPop.thud(session, here, GroundDust.colours(session.terrain.terrain_at(Vector2i((here / float(IslandLayout.TILE)).floor()))))


# `count` of `id` from `player` just went in.
func _note_given(_player: PlayerBody, id: StringName, count: int) -> void:
	_put_in[id] = _put_in.get(id, 0) + count


## primero-el-remiendo, host: `player`'s press here (or their choice in the raft's list): what they have goes in
## (`deposit`) and they are told what, or that they have nothing it needs when there is no work to do either.
## Returns the units moved.
func feed(player: PlayerBody) -> int:
	var moved: int = deposit(player)
	if moved > 0 or (not built and work_room() <= STAGE_EPSILON):
		tell_put_in(player)
	return moved


## Host: tells `player` alone what the last deposit put in (nothing: that they have nothing for it).
func tell_put_in(player: PlayerBody) -> void:
	player.fed_site.emit(_put_in.duplicate())


## primero-el-remiendo: whether a press by `by` takes this build further now: every input its work needs is in and
## they have the strength for it, or they have something it lacks. The same on every peer.
func takes_from(by: Node) -> bool:
	var player := by as PlayerBody
	if built or recipe == null or player == null:
		return false
	if work_room() > STAGE_EPSILON:
		return not needs_strength(player) or recipe.exhausted_work_factor > 0.0
	for id: StringName in missing_items():
		if player.inventory.count_id(id) > 0:
			return true
	for tag: int in missing_tags():
		if player.inventory.count_tag(tag as DataEnums.ItemTag) > 0:
			return true
	var keeper := HeavyLoads.of(CoopSession.of(self))
	return keeper != null and keeper.has_for(self, player)


# el-motor-al-lado: a heavy find the recipe still needs, lying by the site, goes in with `player`'s
# press (HeavyLoads.hand_in); it is never in their inventory. Units put in.
func _hand_in(player: PlayerBody) -> int:
	var session := CoopSession.of(self)
	var keeper: HeavyLoads = HeavyLoads.of(session) if session != null else null
	return keeper.hand_in(self, player) if keeper != null else 0


## lo-pesao: one unit of the heavy find `id` that `player` carried here goes in, when the recipe
## still needs it (a heavy find is never in an inventory, so `deposit` cannot take it). True when taken.
## de-la-mano-al-sitio: `from` (global pixels) is where it lay, for it was never in their hands.
func take_unit(id: StringName, player: PlayerBody, from: Vector2 = Vector2.INF) -> bool:
	if built or recipe == null or deposited.get(id, 0) >= recipe.inputs.get(id, 0):
		return false
	deposited[id] = deposited.get(id, 0) + 1
	_note_given(player, id, 1)
	if player != null:
		_show_given(player, {id: 1}, from)
	_push_state()
	return true


## Host (los-restos): `units` of the recipe's inputs are already in, as a wreck's salvage: each input
## the recipe asks for is raised to that many, never past what it asks; anything else is ignored.
## Every client hears it. Returns the units put in.
func put_in(units: Dictionary[StringName, int]) -> int:
	if built or recipe == null or not is_inside_tree() or not multiplayer.is_server():
		return 0
	var added: int = 0
	for id: StringName in units:
		if not recipe.inputs.has(id):
			continue
		var before: int = deposited.get(id, 0)
		var after: int = clampi(maxi(before, units[id]), 0, recipe.inputs[id])
		if after > before:
			deposited[id] = after
			added += after - before
	if added > 0:
		_push_state()
	return added


## Host: the site is built by a party of `players`: its recipe becomes the base recipe scaled for
## them, and every client hears it. Deposits already in stay; a smaller party simply asks less.
func set_party(players: int) -> void:
	if not party_scaled or built or not is_inside_tree() or not multiplayer.is_server():
		return
	if _apply_party(players):
		# After this frame: a site placed as an island loads may be replaced by a beached raft at
		# once, and a client must never hear of a site it no longer has.
		_send_party.call_deferred()


## Host: the places of the party that builds it, `order` being their peer ids; every client hears it.
func set_turns(order: Array[int]) -> void:
	if not party_scaled or built or not is_inside_tree() or not multiplayer.is_server():
		return
	turns = order.duplicate()
	_send_party.call_deferred()


func _send_party() -> void:
	if built or not is_inside_tree() or not multiplayer.is_server():
		return
	if synced:
		for peer: int in CoopSession.run_peers(self):
			receive_party.rpc_id(peer, party, PackedInt32Array(turns))
	_push_state()


## Clients: the host's party for this site, and the order of its places. Anything not from the host is dropped.
@rpc("authority", "call_remote", "reliable")
func receive_party(players: int, order: PackedInt32Array) -> void:
	if multiplayer.get_remote_sender_id() == 1 and party_scaled and not built:
		turns.assign(order.slice(0, NetPeers.MAX_PLAYERS))
		_apply_party(players)


# True when the party changed.
func _apply_party(players: int) -> bool:
	var count: int = clampi(players, 1, NetPeers.MAX_PLAYERS)
	if count == party:
		return false
	if _base_recipe == null:
		_base_recipe = recipe
	party = count
	recipe = DifficultyScaling.for_players(count).crewed(_base_recipe)
	return true


## The inputs still to be deposited, by item id, in the recipe's order.
func missing_items() -> Dictionary[StringName, int]:
	var missing: Dictionary[StringName, int] = {}
	for id: StringName in recipe.inputs:
		var short: int = recipe.inputs[id] - deposited.get(id, 0)
		if short > 0:
			missing[id] = short
	return missing


## The tags still to be deposited, by ItemTag value, in the recipe's order.
func missing_tags() -> Dictionary[int, int]:
	var missing: Dictionary[int, int] = {}
	for tag: DataEnums.ItemTag in recipe.input_tags:
		var short: int = recipe.input_tags[tag] - tags_deposited.get(tag, 0)
		if short > 0:
			missing[tag] = short
	return missing


func inputs_complete() -> bool:
	for id: StringName in recipe.inputs:
		if deposited.get(id, 0) < recipe.inputs[id]:
			return false
	for tag: DataEnums.ItemTag in recipe.input_tags:
		if tags_deposited.get(tag, 0) < recipe.input_tags[tag]:
			return false
	return true


## 0 to 1, the same for every player.
func progress() -> float:
	return _progress


## How many stages the recipe lists (crafting-inventory "Build stages"); 0 for a build without.
func stage_count() -> int:
	return recipe.stages.size() if recipe != null else 0


## The progress (0 to 1) at which stage `index` ends: the stage times so far over the whole time.
func stage_end(index: int) -> float:
	var count: int = stage_count()
	if count == 0 or index >= count - 1:
		return 1.0
	var total: float = 0.0
	var upto: float = 0.0
	for i: int in count:
		total += recipe.stages[i].time_s
		if i <= index:
			upto += recipe.stages[i].time_s
	return upto / total if total > 0.0 else 1.0


## The stage being worked, 0-based: the first whose end lies above the progress (the last once
## built). Derived from the shared progress, so every peer reads the same stage. 0 without stages.
func stage_index() -> int:
	var count: int = stage_count()
	for i: int in count:
		if stage_end(i) > _progress + STAGE_EPSILON:
			return i
	return maxi(count - 1, 0)


## How far the stage being worked is done, 0 to 1 (the whole build's progress without stages).
func stage_progress() -> float:
	if stage_count() == 0:
		return _progress
	var index: int = stage_index()
	var start: float = stage_end(index - 1) if index > 0 else 0.0
	var end: float = stage_end(index)
	return clampf((_progress - start) / (end - start), 0.0, 1.0) if end > start else 1.0


## What stage `index` (the one being worked, by default) still needs before it can be worked: its
## inputs and every earlier stage's, less what is deposited, in the recipe's input order. Without
## stages, the whole recipe's missing items.
func stage_missing_items(index: int = -1) -> Dictionary[StringName, int]:
	if stage_count() == 0:
		return missing_items()
	var upto: int = stage_index() if index < 0 else mini(index, stage_count() - 1)
	var needed: Dictionary[StringName, int] = {}
	for i: int in upto + 1:
		var stage: BuildStageData = recipe.stages[i]
		for id: StringName in stage.inputs:
			needed[id] = needed.get(id, 0) + stage.inputs[id]
	var missing: Dictionary[StringName, int] = {}
	for id: StringName in recipe.inputs:
		var short: int = needed.get(id, 0) - deposited.get(id, 0)
		if short > 0:
			missing[id] = short
	return missing


## The furthest the progress may go now: the end of the last stage whose inputs (and every earlier
## stage's) are in. Without stages, the whole build once every input is in, else where it stands.
func work_limit() -> float:
	if stage_count() == 0:
		return 1.0 if inputs_complete() else _progress
	var limit: float = 0.0
	for i: int in stage_count():
		if not stage_missing_items(i).is_empty():
			break
		limit = stage_end(i)
	return maxf(limit, _progress)


## How much of the build (0 to 1) can be worked before the limit.
func work_room() -> float:
	return 0.0 if built else maxf(work_limit() - _progress, 0.0)


## True when `player` cannot work this site for want of energy: its recipe costs energy and the
## player has none (inventory-hud "Sin fuerzas").
func needs_strength(player: PlayerBody) -> bool:
	return recipe != null and recipe.work_energy_per_s > 0.0 and player != null and player.meters.energy <= SurvivalMeters.EMPTY_EPSILON


## la-que-falta: whether a press by `player` does nothing here: the site waits for things, they have none and no
## heavy find it needs lies by it.
func waits_for_more(player: PlayerBody) -> bool:
	if built or recipe == null or player == null or work_room() > STAGE_EPSILON:
		return false
	return not takes_from(player)


## la-que-falta: what `player`'s press at `from` (global) goes to instead of `own`, this site's interactable: with
## the site waiting for more, the nearest of `things` that is a find it lacks and fits their bag. Every peer
## picks alike.
func first_wanted(own: Interactable, things: Array[Interactable], from: Vector2, player: PlayerBody) -> Interactable:
	if not waits_for_more(player):
		return own
	var wanted: Interactable = null
	for thing: Interactable in things:
		var find := thing.get_parent() as WorldItem
		if find == null or not _lacks(find.item_id) or not BagRoom.row_key(thing, player).is_empty():
			continue
		if wanted == null or thing.spot_distance(from, player) < wanted.spot_distance(from, player):
			wanted = thing
	return wanted if wanted != null else own


func _lacks(id: StringName) -> bool:
	if missing_items().has(id):
		return true
	var item := GameState.content.get_entry(&"items", id) as ItemData
	return item != null and missing_tags().keys().any(func(tag: int) -> bool: return item.tags.has(tag))


## sin-apretar: whether `by`'s held press still works here: a staged site with work left in the stage it is
## at, and strength to do it. The press itself puts in what the player carries, which a client hears
## `ANSWER_S` later at most.
func lasts_while_held(by: Node, held_s: float) -> bool:
	if built or recipe == null or not recipe.is_staged():
		return false
	if needs_strength(by as PlayerBody) and recipe.exhausted_work_factor <= 0.0:
		return false
	return held_s < ANSWER_S or work_room() > STAGE_EPSILON


## Adds `fraction` of the build, never past `work_limit()`. Does nothing (false) while the inputs
## of the stage being worked (every input, without stages) are not all in.
func work(fraction: float) -> bool:
	if built:
		return false
	var limit: float = work_limit()
	if _progress >= limit - STAGE_EPSILON:
		return false
	_progress = minf(_progress + fraction, limit)
	if _progress >= 1.0 - 0.000001:
		_complete()
	elif _progress >= limit - STAGE_EPSILON or _progress - _pushed_progress >= PUSH_EVERY:
		# At a stage's end the clients hear at once, so their prompt asks for the next stage's inputs.
		_push_state()
	return true


## la-balsa-en-la-sala (escape-routes "A vessel laid whole by a set piece"), host: empties the item
## deposits and returns them, id -> units, so the caller lays them back on the ground; every client
## hears the site emptied. Work done stays (a finished whole replaces it at once).
func take_back_deposits() -> Dictionary[StringName, int]:
	var back: Dictionary[StringName, int] = {}
	if built or not multiplayer.is_server():
		return back
	for id: StringName in deposited:
		if deposited[id] > 0:
			back[id] = deposited[id]
	deposited.clear()
	tags_deposited.clear()
	_push_state()
	return back


## la-balsa-en-la-sala, host: the build comes whole at once: every input is in and the last stage is
## done, so it completes as at the end of its work (a level site becomes its structure on every peer,
## joiners included). Nothing once built.
func finish_whole() -> void:
	if built or not multiplayer.is_server():
		return
	for id: StringName in recipe.inputs:
		deposited[id] = recipe.inputs[id]
	for tag: DataEnums.ItemTag in recipe.input_tags:
		tags_deposited[tag] = recipe.input_tags[tag]
	_progress = 1.0
	_complete()


## Host: sends the state now (a held build's work just stopped), so every peer shows where it stopped.
func sync_now() -> void:
	if not built and _progress != _pushed_progress:
		_push_state()


## Clients: the host's item and tag deposits, progress and whether it is built, each clamped to
## the recipe. Anything not from the host or not shaped like a state is dropped. A spawned site
## built on the host is only marked built here: the host's spawner brings the structure.
@rpc("authority", "call_remote", "reliable")
func receive_state(deposits: Dictionary, tag_deposits: Dictionary, progress: float, is_built: bool) -> void:
	if multiplayer.get_remote_sender_id() != 1 or not synced or built or not is_finite(progress):
		return
	for id: StringName in recipe.inputs:
		var amount: Variant = deposits.get(id, 0)
		deposited[id] = clampi(amount if amount is int else 0, 0, recipe.inputs[id])
	for tag: DataEnums.ItemTag in recipe.input_tags:
		var tag_amount: Variant = tag_deposits.get(tag, 0)
		tags_deposited[tag] = clampi(tag_amount if tag_amount is int else 0, 0, recipe.input_tags[tag])
	# el-polvo: a client that saw the work under way gets the puff; a late joiner told of an old
	# build does not.
	_saw_work = _saw_work or _progress > 0.0 or (not is_built and progress > 0.0)
	_progress = clampf(progress, 0.0, 1.0)
	_state_received = true
	if is_built:
		if spawned:
			_mark_built()
			_puff(null)
		else:
			_complete()


## obra-vieja: whether this peer's progress is the host's: always where the site is not synced or
## this peer is the host (solo included), and on a synced client once the host's first state has
## come. Until then a client's copy shows the spawn's progress, which may be behind the host's.
func holds_state() -> bool:
	return not synced or _state_received or not is_inside_tree() or multiplayer.is_server()


## Client: asks the host for this synced site's live state, once connected (the session asks again
## when the host's world state arrives, which covers a site made before the connection). The ask
## goes through the session, which is there on the host even when this site no longer is.
func ask_for_state() -> void:
	if synced and is_inside_tree() and not multiplayer.is_server() and _connected():
		_send_state_request.call_deferred()


## Host: sends this synced site's state to `peer` alone (the session checked the ask).
func send_state_to(peer: int) -> void:
	if synced and multiplayer.is_server():
		# lo-que-dice-la-regla: on the secret cay the raft is one's, and who goes for what is still the party's.
		if party_scaled and (party > 1 or not turns.is_empty()) and not built:
			receive_party.rpc_id(peer, party, PackedInt32Array(turns))
		receive_state.rpc_id(peer, deposited, tags_deposited, _progress, built)


## Client: the host built this level site before this peer asked (`CoopSession.receive_site_built`),
## so it becomes its structure here too. A site placed at a bench never does: the spawner brings it.
func complete_from_host() -> void:
	if synced and not spawned and not built and not multiplayer.is_server():
		_complete()


# Deferred, so a request made as the connection opens follows the session's join request.
func _send_state_request() -> void:
	var session := CoopSession.of(self)
	if session != null and is_inside_tree() and not multiplayer.is_server() and _connected():
		session.ask_site_state(self)


func _connected() -> bool:
	var peer := multiplayer.multiplayer_peer
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


# Host: sends the current state to every client (a synced site only).
func _push_state() -> void:
	_pushed_progress = _progress
	if synced and is_inside_tree() and multiplayer.is_server():
		for peer: int in CoopSession.run_peers(self):
			receive_state.rpc_id(peer, deposited, tags_deposited, _progress, built)


func _on_interacted(by: Node) -> void:
	var player := by as PlayerBody
	if player == null:
		return
	feed(player)
	player.crafter.start_work(self)


func _complete() -> void:
	if spawned:
		_complete_spawned()
		return
	_mark_built()
	_push_state()
	var session := CoopSession.of(self)
	if session != null and synced:
		session.record_site_built(self)
	var scene := load(STRUCTURE_PATH % recipe.id) as PackedScene
	var structure: Node = scene.instantiate() if scene != null else null
	if structure != null:
		if structure is Node2D:
			(structure as Node2D).position = position
		structure.set("climate", climate)
		if not structure_name.is_empty():
			structure.name = structure_name
		get_parent().add_child(structure)
		if structure.has_method(&"on_built"):
			structure.call(&"on_built", recipe)
	# la-balsa-con-nombre: a raft built after one was lost carries a number.
	if recipe.id == RAFT and session != null and session.multiplayer.is_server():
		LaBalsa.count_built(session.run_record)
	_puff(structure)
	completed.emit(structure)
	# Out of the tree at once, so the structure and any later site can take this name.
	get_parent().remove_child(self)
	queue_free()


# A site placed at a bench: marked built everywhere, and on the host the session spawns the
# structure once, on every peer, with its build effects here alone; the site then goes, and the
# spawner removes it on every client.
func _complete_spawned() -> void:
	_mark_built()
	_push_state()
	if not multiplayer.is_server():
		return
	var session := CoopSession.of(self)
	var structure: Node2D = session.spawn_structure(recipe, session.to_local(global_position)) if session != null else null
	_puff(structure)
	completed.emit(structure)
	queue_free()


# el-polvo: the build puff here, landing `structure`'s look when it has one, on the host and solo
# always, and on a client that saw the work under way.
func _puff(structure: Node) -> void:
	if not is_inside_tree() or get_parent() == null:
		return
	if not multiplayer.is_server() and not _saw_work:
		return
	var puff := BuildPuff.new()
	puff.position = position
	var look: Node2D = structure.get_node_or_null(^"Look") as Node2D if structure != null else null
	puff.look = look
	puff.awaits = spawned and structure == null
	# de-la-mano-al-sitio: the raft lies to one side of its cell, and its dust with it.
	var own := get_node_or_null(^"Look") as StructureLook
	if own != null:
		own.spread(puff)
	get_parent().add_child(puff)


func _mark_built() -> void:
	built = true
	interactable.enabled = false
