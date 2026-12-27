class_name CrewLooks
extends RefCounted
## cuatro-en-la-balsa (ui-shell "Lobby", coop-networking "Looks in the lobby"): how everybody aboard looks
## before the run begins: each peer's [look slot, pinta], dealt by the host as the spawns will be (art-pass
## "Player look slots", "Look slots in a rematch") and sent inside the roster under its own key. A copy that
## knows nothing of looks drops the key with everything else that is no peer (`CoopSession.clean_roster`), so
## both play together. cual-es-cual: whoever picked no look never comes out with the hair of a friend. Drawing only.

const KEY: String = "looks"


## The looks of `aboard`, in the order they will be spawned: the slot a peer kept from the run that ended or
## had in the kept run (`carried`), unless somebody before them has it, otherwise the lowest one nobody holds or keeps; with the look each one picked (`pintas`),
## or, where they picked none and their slot's hair is on somebody else, their slot's look with another (`unlike`).
static func deal(aboard: Array[int], carried: Dictionary[int, int], pintas: Dictionary[int, String]) -> Dictionary[int, Array]:
	var looks: Dictionary[int, Array] = {}
	var taken: Dictionary[int, bool] = {}
	for peer_id: int in aboard:
		if carried.has(peer_id):
			taken[clampi(carried[peer_id], 0, NetPeers.MAX_PLAYERS - 1)] = true
	var given: Dictionary[int, bool] = {}
	for peer_id: int in aboard:
		var slot: int = clampi(carried[peer_id], 0, NetPeers.MAX_PLAYERS - 1) if carried.has(peer_id) else -1
		# Two of a kept run may have had the same one, one after the other: the first aboard has it.
		if slot < 0 or given.has(slot):
			slot = 0
			while slot < NetPeers.MAX_PLAYERS - 1 and taken.has(slot):
				slot += 1
			taken[slot] = true
		given[slot] = true
		looks[peer_id] = [slot, pintas.get(peer_id, "")]
	for peer_id: int in aboard:
		looks[peer_id][1] = unlike(looks[peer_id][0], looks[peer_id][1], hairs(looks, peer_id))
	return looks


## cual-es-cual: the hairs of everybody in `looks` but `except`.
static func hairs(looks: Dictionary[int, Array], except: int = 0) -> Array[StringName]:
	var worn: Array[StringName] = []
	for peer_id: int in looks:
		if peer_id != except:
			worn.append(hair_in(looks[peer_id][0], looks[peer_id][1]))
	return worn


## cual-es-cual: the hair whoever has look slot `slot` and look `pinta` ("" for the slot's own) is drawn with.
static func hair_in(slot: int, pinta: String) -> StringName:
	var hair: StringName = Pinta.hair_of(pinta)
	return hair if not hair.is_empty() else Pinta.hair_of(Pinta.from_look(BodyArt.standard().look_for_slot(slot)))


## cual-es-cual: `pinta`, unless it says no look and slot `slot`'s hair is among `worn`: then the slot's body and
## skin with the first hair nobody else has, the ones that body usually has before the rest. In the water and in the
## dark the hair is all that is seen of a friend. A look somebody picked is theirs, whoever else has it.
static func unlike(slot: int, pinta: String, worn: Array[StringName]) -> String:
	if not Pinta.look_of(pinta).is_empty() or not worn.has(hair_in(slot, pinta)):
		return pinta
	var usual: String = Pinta.from_look(BodyArt.standard().look_for_slot(slot))
	var body: StringName = Pinta.body_of(usual)
	for hair: StringName in Pinta.USUAL_HAIRS[body] + Pinta.HAIRS:
		if not worn.has(hair):
			return Pinta.with_flag(Pinta.make(body, Pinta.skin_of(usual), hair), Pinta.flag_of(pinta))
	return pinta


## `roster` with `looks` beside it, as the host sends it; the roster alone when there are none.
static func with_roster(roster: Dictionary[int, String], looks: Dictionary[int, Array]) -> Dictionary:
	var sent: Dictionary = {}
	sent.merge(roster)
	if not looks.is_empty():
		sent[KEY] = looks
	return sent


## The looks in a roster that arrived over the network, each checked; anything else is dropped.
static func read(data: Dictionary) -> Dictionary[int, Array]:
	var looks: Dictionary[int, Array] = {}
	# The names alone, as an older host sends them, arrive as a dictionary that takes no key but a number.
	if data.is_typed_key():
		return looks
	var sent: Variant = data.get(KEY)
	if not sent is Dictionary:
		return looks
	for key: Variant in (sent as Dictionary):
		var look: Variant = sent[key]
		if not key is int or not data.has(key) or not look is Array or (look as Array).size() != 2:
			continue
		if look[0] is int and look[1] is String:
			looks[key] = [clampi(look[0], 0, NetPeers.MAX_PLAYERS - 1), Pinta.checked(look[1])]
	return looks
