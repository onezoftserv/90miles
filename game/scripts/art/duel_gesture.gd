class_name DuelGesture
extends RefCounted
## la-gente-tambien (art-pass "The body says it too"): what a player's body does at rock, paper, scissors
## (Suertes): it faces the other one and beats time with its fist while the hands are chosen, holds its hand out
## as both show, the thing it stands for over it (DuelHand), and then the loser's shoulders fall and the winner
## jumps. Every peer draws both players from what the host tells everybody; it moves nobody and settles nothing.

const BEAT_S: float = 0.26
## The frames of the `duel` gesture: the fist up, the fist down, the hand held out.
const UP: int = 0
const DOWN: int = 1
const OUT: int = 2
const LOST_S: float = 1.6
const SHOWN_KICK: float = 0.12

## The gesture it does now (&"": none) and its frame.
var doing: StringName = &""
var frame: int = 0
var toward: Vector2 = Vector2.ZERO
var hand: DuelHand = null
var _other: PlayerBody = null
var _beat_s: float = 0.0
var _lost_s: float = 0.0


func begin(other: PlayerBody) -> void:
	_other = other
	_beat_s = 0.0
	_lost_s = 0.0
	doing = BodyGesture.DUEL
	_put_away()


## Both show: this one `shown` (Suertes.Hand), the other one `theirs`.
func show_hand(shown: int, theirs: int, look: PlayerLook) -> void:
	if doing != BodyGesture.DUEL:
		return
	frame = OUT
	look.bounce.kick(SHOWN_KICK)
	_put_away()
	hand = DuelHand.new()
	hand.hand = shown
	hand.beats = Suertes.beats(shown, theirs)
	look.add_child(hand)


func lose() -> void:
	doing = BodyGesture.LOW
	_lost_s = LOST_S


func win(look: PlayerLook) -> void:
	doing = &""
	look.gesture.play(BodyGesture.CHEER)


## Who it plays against now, or null.
func against() -> PlayerBody:
	return _other if is_instance_valid(_other) else null


## It is over, however it went.
func end() -> void:
	_other = null
	if doing == BodyGesture.DUEL:
		doing = &""
	_put_away()


func step(delta: float, body: PlayerBody) -> void:
	if doing == BodyGesture.LOW:
		_lost_s -= delta
		toward = Vector2.ZERO
		if _lost_s <= 0.0:
			doing = &""
		return
	if doing != BodyGesture.DUEL:
		return
	if not is_instance_valid(_other):
		end()
		return
	toward = _other.global_position - body.global_position
	if hand != null and is_instance_valid(hand):
		hand.toward = toward
		return
	_beat_s += delta
	frame = floori(_beat_s / BEAT_S) % 2


func _put_away() -> void:
	if hand != null and is_instance_valid(hand):
		hand.queue_free()
	hand = null
