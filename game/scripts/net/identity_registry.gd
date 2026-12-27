class_name IdentityRegistry
extends RefCounted
## coop-reconnect "Reclaiming a player": the host's map, for one run, from player id to the peer
## that plays it and the proof of who they are (PlayerIdentity.proof_of the key they signed with). A join
## with a player's id and the same proof takes that player back: one who dropped, or one whose old
## connection the host still holds (the client crashed and came back before the host noticed). Another
## proof, none, no valid id, or the host's own id joins as a guest: a new player whose identity is not
## kept. Ids and proofs never leave the host.

enum Claim {
	## A new id, now kept for this peer.
	NEW,
	## A dropped player's id with their proof: the peer takes back `old_peer`'s player.
	RECLAIM,
	## A connected player's id with their proof: `old_peer` is a dead connection the host has not
	## noticed yet. The host closes it, and the peer takes back its player.
	TAKEOVER,
	## A new player whose identity is not kept.
	GUEST,
}


## What a join request's identity means for the joining peer.
class Outcome:
	var kind: Claim = Claim.GUEST
	## The peer whose player is taken back (RECLAIM and TAKEOVER), else 0.
	var old_peer: int = 0

	func _init(claim_kind: Claim, reclaimed_from: int = 0) -> void:
		kind = claim_kind
		old_peer = reclaimed_from


## The host's peer: its own player is never claimed by a client (a host and a client from one
## install share the id).
const HOST_PEER: int = MultiplayerPeer.TARGET_PEER_SERVER


## seguir-juntos: the peer of a player the run remembers who is not here.
const NOBODY: int = 0


class Entry:
	var peer: int = NOBODY
	## seguir-juntos: the run remembers this player, so their id is theirs even while they are away.
	var remembered: bool = false
	var proof: PackedByteArray = PackedByteArray()


var _entries: Dictionary[String, Entry] = {}


## `peer` is `player_id`, and has answered for it with the key of this `proof` (empty: with none).
## `is_dropped(peer) -> bool` says whether a peer dropped and its player still waits in the world.
func claim(player_id: String, proof: PackedByteArray, peer: int, is_dropped: Callable) -> Outcome:
	if proof.is_empty() or not PlayerIdentity.is_hex(player_id, PlayerIdentity.ID_LENGTH):
		return Outcome.new(Claim.GUEST)
	var known: Entry = _entries.get(player_id)
	if known == null:
		var entry := Entry.new()
		entry.peer = peer
		entry.proof = proof
		_entries[player_id] = entry
		return Outcome.new(Claim.NEW)
	# A run kept before la-firma says who its players are and not how to know them: the first to answer for
	# an id has it from then on. Only the hosts they had played with ever knew it.
	if known.proof.is_empty():
		known.proof = proof
	if known.proof != proof or known.peer == HOST_PEER:
		return Outcome.new(Claim.GUEST)
	var old_peer := known.peer
	known.peer = peer
	if old_peer == NOBODY:
		return Outcome.new(Claim.NEW)
	return Outcome.new(Claim.RECLAIM if is_dropped.call(old_peer) else Claim.TAKEOVER, old_peer)


## Keeps `player_id` for `peer` whatever was there (the host's own identity at start()).
func reserve(player_id: String, proof: PackedByteArray, peer: int) -> void:
	if proof.is_empty() or not PlayerIdentity.is_hex(player_id, PlayerIdentity.ID_LENGTH):
		return
	var entry := Entry.new()
	entry.peer = peer
	entry.proof = proof
	_entries[player_id] = entry


## seguir-juntos: `player_id` is of a player the run kept, away for now: only their proof takes it (an empty
## one: the first who answers for it). One who is still here is remembered once their peer is released
## (el-que-se-va-primero).
func remember(player_id: String, proof: PackedByteArray) -> void:
	if _entries.has(player_id):
		_entries[player_id].remembered = _entries[player_id].remembered or proof.is_empty() or _entries[player_id].proof == proof
		return
	var entry := Entry.new()
	entry.proof = proof
	entry.remembered = true
	_entries[player_id] = entry


## The player id `peer` plays under, or "" for a guest.
func id_of(peer: int) -> String:
	for player_id: String in _entries:
		if _entries[player_id].peer == peer:
			return player_id
	return ""


func proof_of(player_id: String) -> PackedByteArray:
	var known: Entry = _entries.get(player_id)
	return known.proof if known != null else PackedByteArray()


## The peer playing `player_id`, or 0.
func peer_for(player_id: String) -> int:
	var known: Entry = _entries.get(player_id)
	return known.peer if known != null else 0


## Forgets the identity of `peer`'s player (it was removed, or left the lobby): that id joins
## as a new player next time.
func release_peer(peer: int) -> void:
	for player_id: String in _entries.keys():
		if _entries[player_id].peer == peer:
			if _entries[player_id].remembered:
				_entries[player_id].peer = NOBODY
			else:
				_entries.erase(player_id)
