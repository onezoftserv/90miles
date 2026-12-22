class_name PeerBook
## lo-que-ya-llevaba (coop-networking "What a player did before a drop is still theirs"): a player who
## rejoins has a new peer id, so whatever a keeper wrote down under the old one moves to the new one
## (CoopSession.player_rebound). Solo never rebinds.


## Moves what `book` (keyed by peer id) holds for `old_peer` to `new_peer`. Nothing when it holds none.
static func move(book: Dictionary, old_peer: int, new_peer: int) -> void:
	if old_peer == new_peer or not book.has(old_peer):
		return
	book[new_peer] = book[old_peer]
	book.erase(old_peer)


## Puts `new_peer` in `old_peer`'s place in `list`, a list of peer ids. Nothing when it is not there.
static func rename(list: Array, old_peer: int, new_peer: int) -> void:
	var at: int = list.find(old_peer)
	if at >= 0:
		list[at] = new_peer
