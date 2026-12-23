class_name LinePatience
extends RefCounted
## me-estan-llamando (coop-networking "A phone that leaves says so"): keeps a session's connections open while
## the host's phone has stopped the game. ENet asks a peer that does not answer again after twice as long each
## time, and gives it up when a question has gone unanswered for its timeout. So the timeout is stretched while
## the phone is away and for as long again after it, when the last of those questions may still be out. A
## transport that is not ENet keeps its own.

## ENet's timeout meanwhile: more than twice the longest wait.
const STRETCHED_MS: int = int(CoopSession.AWAY_S * 3000.0)
## Stretched at least this much longer once the phone is back.
const SETTLE_S: float = 10.0

## How long the phone has been away this time, in this peer's own steps.
var waited_s: float = 0.0
var _away: bool = false
var _left_s: float = 0.0


## The host's phone leaves the game, or is back.
func wait(line: MultiplayerPeer, away: bool) -> void:
	if away == _away:
		return
	_away = away
	if away:
		waited_s = 0.0
		_left_s = maxf(_left_s, SETTLE_S)
		_stretch(line, true)


func step(line: MultiplayerPeer, delta: float) -> void:
	if _away:
		waited_s += delta
		_left_s += delta
	elif _left_s > 0.0:
		_left_s -= delta
		if _left_s <= 0.0:
			_stretch(line, false)


static func _stretch(line: MultiplayerPeer, on: bool) -> void:
	var enet := line as ENetMultiplayerPeer
	if enet == null or enet.host == null:
		return
	for connection: ENetPacketPeer in enet.host.get_peers():
		if connection.get_state() != ENetPacketPeer.STATE_CONNECTED:
			continue
		if on:
			connection.set_timeout(NetPeers.TIMEOUT_LIMIT, STRETCHED_MS, STRETCHED_MS)
		else:
			NetPeers.set_lenient_timeout(connection)
