class_name LandingWear
extends RefCounted
## a-la-primera (ui-shell "What the landing cost the raft"): every landing works a raft's lashings loose
## (crossing "Lashing wear on arrival"), under a black screen, and the chip only showed a smaller number
## ashore. This says it once, when the notice row is free. It reads what the raft chip shows, the same on
## every peer: the raft's last number at sea and its first one on the beach.
## la-noticia-entre-paginas: whoever mends the raft before the row was free has no use for it any more.
## cada-loco-con-su-tema: nor does whoever mends it with the line said: one that waits behind "Listo: Remiendo" to be read
## whole is taken off the row.

const KEY: StringName = &"raft_loosened"
## How long the raft must have stood on the beach before its number counts: a client hears it from the host.
const SETTLE_S: float = 1.0
## A smaller loss than this is no news.
const LEAST: float = 1.0
const NONE: float = -1.0

## What the landing took, waiting to be said; 0 for nothing.
var lost: int = 0

var _at_sea: float = NONE
var _landed: float = NONE
var _ashore_s: float = 0.0
var _bare_s: float = 0.0
# The line said last, until the raft is mended or sails again, and whether it has been mended since.
var _said: String = ""
var _mended: bool = false


## One frame of `delta` seconds: `readout` is what the chip shows (null: no vessel, or the HUD is away),
## `sailing` whether it is the vessel of a crossing, `no_raft` whether the player is ashore on an island with no
## raft: the one that sailed is lost then, and the next is another raft.
func step(delta: float, readout: RaftReadout, sailing: bool, no_raft: bool = false) -> void:
	if readout == null:
		_bare_s = _bare_s + delta if no_raft else 0.0
		if _bare_s >= SETTLE_S:
			_at_sea = NONE
		return
	_bare_s = 0.0
	if sailing:
		_at_sea = readout.value if readout.is_raft else NONE
		_ashore_s = 0.0
		lost = 0
		_said = ""
		_mended = false
		return
	if _at_sea == NONE:
		if readout.value > _landed:
			lost = 0
			_mended = true
		return
	_ashore_s += delta
	if _ashore_s < SETTLE_S:
		return
	var gone: float = _at_sea - readout.value
	# The same rounding as the chip's two numbers, so the player's own sum comes out.
	lost = ceili(_at_sea) - ceili(readout.value) if gone >= LEAST else 0
	_landed = readout.value
	_mended = false
	_at_sea = NONE


## Says it on `notice` if there is something to say and nothing else is on the row or waits for it.
func say(notice: HudNotice, text: HudText, locale: String) -> bool:
	if _mended and not _said.is_empty():
		notice.drop_line(_said)
		_said = ""
	if lost <= 0 or not notice.shown_text().is_empty() or not notice.waiting_text().is_empty():
		return false
	_said = text.line(KEY, locale) % lost
	notice.show_line(_said, HudNotice.AUTO_S, HudNotice.Priority.NEWS)
	lost = 0
	return true
