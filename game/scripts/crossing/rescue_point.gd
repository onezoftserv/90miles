class_name RescuePoint
extends Interactable
## What riders hold interact on during a crossing. A LASH is the raft's lashing (riders aboard tie
## down or untie). A CLIMB point sits at the deck edge nearest a swimmer and only that swimmer may
## use it; a PULL handle sits on the swimmer and only another rider aboard may use it (crossing
## "Rescue timing"). A PADDLE sits inside one edge of the deck (or beside one side of a board, for
## that board's rider only): holding it paddles that way until the button comes up (crossing
## "Paddling"). A PLUG sits on an open leak and closes it (crossing "Leaks"); a GRAB follows a
## passing flotsam piece and takes it (crossing "Flotsam"). The crossing moves each one and enables
## it while it applies.

enum Kind {
	LASH,
	CLIMB,
	PULL,
	PADDLE,
	PLUG,
	GRAB,
	SHOO,
	## a-flote: a broken raft's deck, where a rider in the water lashes it back together.
	REFLOAT,
}

var kind: Kind = Kind.CLIMB
## Peer id of the swimmer this point belongs to; for a board's paddle, the board's rider.
var swimmer: int = 0
## A paddle's side: CrossingSteer.WEST or CrossingSteer.EAST.
var side: int = 0
## A plug's leak id; a grab's beat index in the plan.
var target_id: int = 0
var crossing: Crossing


func usable_by(by: Node) -> bool:
	if not is_instance_valid(crossing) or not by is PlayerBody:
		return false
	var user: int = crossing.peer_of(by as PlayerBody)
	var state: Crossing.Rider = crossing.rider_state(user)
	match kind:
		Kind.CLIMB:
			return user == swimmer
		Kind.PADDLE, Kind.PLUG:
			# Jobs aboard: an untied rider aboard; a board's paddles and leaks are its own rider's.
			return state == Crossing.Rider.ABOARD and (swimmer == 0 or user == swimmer)
		Kind.GRAB, Kind.SHOO:
			return state == Crossing.Rider.ABOARD
		Kind.REFLOAT:
			# a-flote: a rider in the water who carries the wood, while the raft can float again.
			return crossing.can_refloat_by(user)
	var aboard: bool = state == Crossing.Rider.ABOARD or state == Crossing.Rider.TIED
	if kind == Kind.LASH:
		# aguanta-ahi: nobody unties under a swell on its way. The call says to hold on, and the key that
		# holds on is the one that unties, so the rider who was safe would let go.
		return aboard and not (state == Crossing.Rider.TIED and crossing.swell.coming(crossing) != null)
	return aboard and user != swimmer


## coop-hands "Achicador": a plug is quicker for a rider who has just plugged a leak.
func hold_time_for(by: Node) -> float:
	if kind == Kind.PLUG and is_instance_valid(crossing) and by is PlayerBody:
		return crossing.plug_hold_s_for(crossing.peer_of(by as PlayerBody))
	# relleno-de-goma: a swimmer with a float on comes aboard in less (their own climb, or a pull).
	if (kind == Kind.CLIMB or kind == Kind.PULL) and is_instance_valid(crossing):
		return hold_time_s * Flotador.board_hold_factor(crossing.body_of(swimmer))
	return hold_time_s


## A paddle paddles for as long as the button is held: letting go stops it.
func release(by: Node) -> void:
	if kind == Kind.PADDLE and is_instance_valid(crossing) and by is PlayerBody:
		crossing.stop_paddling(crossing.peer_of(by as PlayerBody))


## sin-apretar: a paddle goes on while its rider may paddle.
func lasts_while_held(by: Node, _held_s: float) -> bool:
	return kind == Kind.PADDLE and usable_by(by)


## The HUD prompt (inventory-hud design D4): the lashing reads tie down or untie by the user's own
## state, a climb point "climb aboard", a pull handle "pull" and the swimmer's name, a paddle the
## way it paddles.
func prompt_id_for(by: Node) -> StringName:
	match kind:
		Kind.LASH:
			var tied: bool = is_instance_valid(crossing) and by is PlayerBody \
				and crossing.rider_state(crossing.peer_of(by as PlayerBody)) == Crossing.Rider.TIED
			return &"untie" if tied else &"tie_down"
		Kind.PULL:
			return &"pull"
		Kind.PADDLE:
			return &"paddle_east" if side == CrossingSteer.EAST else &"paddle_west"
		Kind.PLUG:
			return &"plug"
		Kind.GRAB:
			return crossing.flotsam_prompt(target_id) if is_instance_valid(crossing) else &"grab"
		Kind.SHOO:
			return &"shoo"
		Kind.REFLOAT:
			return &"refloat"
		_:
			return &"climb_aboard"


func prompt_target(_by: Node, locale: String) -> String:
	if kind == Kind.GRAB and is_instance_valid(crossing):
		return crossing.flotsam_name(target_id, locale)
	if kind == Kind.SHOO:
		var shark := GameState.content.get_entry(&"creatures", CreatureThreats.SHARK_ID) as CreatureData
		return shark.get_display_name(locale) if shark != null else ""
	var session := CoopSession.of(crossing) if is_instance_valid(crossing) else null
	if kind != Kind.PULL or session == null:
		return ""
	return session.player_name(swimmer)


## bota-algo (crafting-inventory "A full bag says so"): a piece of flotsam goes in the bag, so the prompt says when
## there is no room.
func bag_item(_by: Node) -> StringName:
	return crossing.flotsam_item(target_id) if kind == Kind.GRAB and is_instance_valid(crossing) else &""


## A pull handle sits on its swimmer, so the prompt clears their name tag as over any player.
func prompt_player() -> Node2D:
	if kind != Kind.PULL or not is_instance_valid(crossing):
		return null
	return crossing.body_of(swimmer)
