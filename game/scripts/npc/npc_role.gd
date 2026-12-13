class_name NpcRole
extends Node
## One of the people changes' keepers (trade, el-chivato, el-lanchero, candado-de-domino): a child
## of the run's NpcKeeper at a fixed name on every peer, so its RPCs reach the same node. The
## NpcKeeper asks each role in turn; a role answers only for the NPCs that have its data file and
## leaves the rest alone. Host-authoritative: state changes on the host and is told to every peer.

var keeper: NpcKeeper


## The node's fixed name under the NpcKeeper.
func node_name() -> StringName:
	return &"Role"


## Every peer: the island is loaded and, on the host, its NPCs are placed.
func island_ready() -> void:
	pass


## Host: NPC `id` was stood on `cell` of island number `index`.
func npc_placed(_id: StringName, _index: int, _cell: Vector2i) -> void:
	pass


## Host: whether NPC `id` no longer stands on island `index`.
func is_gone(_id: StringName, _index: int) -> bool:
	return false


## Host: `player` completed the hold on NPC `id`. A role that answers returns {lines:
## Array[StringName], first: bool, paid: bool}; {} leaves the talk to NpcTalk.
func talk(_id: StringName, _player: PlayerBody, _talk: NpcTalk) -> Dictionary:
	return {}


## Every peer: the prompt's words over NPC `id` for `by`, or "" for the NPC's own.
func prompt(_id: StringName, _by: PlayerBody, _talk: NpcTalk, _locale: String, _met: bool) -> String:
	return ""


## Host: the party did NPC `id`'s favour.
func favour_done(_id: StringName) -> void:
	pass


## Host (las-nasas): a talk with NPC `id` played favour `quest_id`'s offer to a player.
func favour_asked(_id: StringName, _quest_id: StringName) -> void:
	pass


## This peer: its talk with NPC `id` ran to the last line.
func talk_finished(_id: StringName) -> void:
	pass


## This peer: the run's HUD is up.
func open(_hud: RunHud) -> void:
	pass


## Host: a joiner or a rejoined player is told this role's state.
func tell_joiner(_peer_id: int) -> void:
	pass


## Host and every peer: whether NPC `id` does not trade now (comite-del-cayo: the post by night).
func closes_trade(_id: StringName) -> bool:
	return false


## Host: the line ids NPC `id` is about to say to `player` by its own talk; a role may put others
## in their place (el-inspector: Ramón's lines while he is watched). The same ids by default.
func reword(_id: StringName, lines: Array[StringName], _player: PlayerBody, _talk: NpcTalk) -> Array[StringName]:
	return lines


## The session of the run.
func session() -> CoopSession:
	return keeper.session


func is_host() -> bool:
	if keeper == null or not is_instance_valid(keeper.session) or not keeper.session.is_inside_tree():
		return false
	# A role steps every frame and can outlive the connection (the host was lost): asking a closed
	# peer whether it is the server is an engine error.
	var peer: MultiplayerPeer = keeper.session.multiplayer.multiplayer_peer
	if peer == null or peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return false
	return keeper.session.multiplayer.is_server()


# The RPC being handled came from the host, or is the host calling itself.
func _is_from_host() -> bool:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender == CoopSession.HOST_ID or (sender == 0 and multiplayer.is_server())


# The peer whose RPC is being handled (the host's own for a local call).
func _sender() -> int:
	var sender: int = multiplayer.get_remote_sender_id()
	return sender if sender != 0 else multiplayer.get_unique_id()


## Whether `player` can act on something now: alive, standing, on the island.
static func can_act(player: PlayerBody) -> bool:
	return is_instance_valid(player) and CoopSession.is_alive(player) and not player.downed and not player.left_island


## The item in `player`'s hand (the slot selected on their strip), or null.
static func held_item(player: PlayerBody) -> ItemData:
	return ToolVerbs.held_item(player) if is_instance_valid(player) else null


## The sky the run's clock is read from.
func sky() -> WorldSky:
	return keeper.session.sky if keeper.session.sky != null else WeatherManager.sky
