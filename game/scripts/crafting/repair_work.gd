class_name RepairWork
extends RefCounted
## cada-oficio-cumple (escape-routes "A repair hold goes at the mender's pace"): how long a hold that is
## a repair takes the player who holds it: a stranded boat's own holds, a broken well's fix, a cut
## generator's. It goes as many times as fast as the same player mends the raft (`Crafter.mend_factor`:
## the background's trade and manía, the level of Construcción, a song they hear), half as long with
## the pliers in hand (ToolVerbs.repair_share) and as many times as fast as the best companion near the
## place mends. All of it multiplies, as at the raft. Every part is read from what the owning peer holds
## too, so the ring it draws is the host's hold; a teammate's ring comes from the host (WorkShown).


## The seconds `by` holds a repair of `seconds` at `at`. `tool_counts` is false when a tool verb of the
## place's own already set `seconds` (the almendrón's shaft), so one tool never counts twice.
static func hold_s(seconds: float, by: Node, at: Node2D, tool_counts: bool = true) -> float:
	var share: float = ToolVerbs.repair_share(by) if tool_counts else 1.0
	return maxf(seconds, 0.0) * share / (own_factor(by) * CompanionSkill.repair_factor_at(at))


## How many times as fast `by` repairs for who they are: 1 for anyone who is not a player with a trade.
static func own_factor(by: Node) -> float:
	var player := by as PlayerBody
	return player.crafter.mend_factor() if player != null and player.crafter != null else 1.0
