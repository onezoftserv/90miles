class_name ChatGesture
extends RefCounted
## la-gente-tambien (art-pass "The body says it too"): what a player's body does with a quick-chat phrase, by the
## phrase's own id, so a list in another order still fits: a hop for "¡Dale!", both arms up for help, a hand to
## the mouth for water and food, a no with the whole body, a start and an arm out for a shark or a patrol. It
## begins with the bubble, on every peer, and never holds a player up: whoever walks on just walks.

enum Act {NONE, HOP, WAVE, SIGN, NO, START}

const ACTS: Dictionary[StringName, Act] = {
	&"quick_chat_dale": Act.HOP,
	&"quick_chat_vamonos": Act.HOP,
	&"quick_chat_ayuda": Act.WAVE,
	&"quick_chat_agua": Act.SIGN,
	&"quick_chat_comida_aqui": Act.SIGN,
	&"quick_chat_palla_no": Act.NO,
	&"quick_chat_tiburon": Act.START,
	&"quick_chat_patrulla": Act.START,
}
const HOP_PX: float = 4.0
const HOP_S: float = 0.3
## The start a shark or a patrol gives.
const START_PX: float = 6.0
const START_S: float = 0.22
## The shake of a no: a pixel to either side, this fast and this long.
const NO_S: float = 0.8
const NO_STEPS_S: float = 10.0
## Every phrase takes a breath first.
const VOICE_KICK: float = -0.12

var _no_s: float = 0.0


## Begins what phrase `id` does, on `look`.
func begin(id: StringName, look: PlayerLook) -> void:
	# Crouched, whoever hides stays low: the phrase is all there is.
	if not look.bounces() or look.pose == PlayerPose.Pose.CROUCH:
		return
	look.bounce.kick(VOICE_KICK)
	match ACTS.get(id, Act.NONE):
		Act.HOP:
			look.bounce.hop(HOP_PX, HOP_S)
		Act.WAVE:
			look.gesture.play(BodyGesture.CHEER)
		Act.SIGN:
			look.gesture.play(BodyGesture.USE)
		Act.NO:
			_no_s = NO_S
		Act.START:
			look.bounce.hop(START_PX, START_S)
			look.gesture.play(BodyGesture.SWING, look.facing_way() * PlayerLook.FACE_PX)


## Moves on; the whole pixels the figure is drawn aside.
func step(delta: float) -> float:
	if _no_s <= 0.0:
		return 0.0
	_no_s -= delta
	return -1.0 if floori(_no_s * NO_STEPS_S) % 2 == 0 else 1.0
