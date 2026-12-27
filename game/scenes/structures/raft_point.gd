class_name RaftPoint
extends Interactable
## primero-el-remiendo (escape-routes "Raft work comes before the launch"): one of the spots a raft is used
## from: its launch at its own cell, its work point, or the job laid there. The raft says which of them has
## the button for a player (`Raft.launch_waits`), so a press never goes to a launch that would do nothing or
## would throw the player's own work away. The work point and the job are within reach from anywhere on the
## raft as it is drawn and from their own spot; the launch from its cell alone.


func _raft() -> Raft:
	var whole := get_parent() as Raft
	if whole != null:
		return whole
	var laid := get_parent() as RaftJob
	return laid.raft if laid != null and is_instance_valid(laid.raft) else null


## The launch gives way to the raft's work, for whoever it has work for.
func usable_by(by: Node) -> bool:
	var raft := _raft()
	return raft == null or self != raft.interactable or not raft.launch_waits(by)


func distance_from(from: Vector2) -> float:
	var own_px: float = _own_px(from)
	var raft := _raft()
	if raft == null or self == raft.interactable:
		return own_px
	return minf(own_px, Raft.hull_distance(raft, from))


## In the launch's place its spot counts too, so what the launch won the work wins.
func spot_distance(from: Vector2, by: Node) -> float:
	var own_px: float = _own_px(from)
	var raft := _raft()
	if raft == null or self == raft.interactable or not raft.launch_waits(by):
		return own_px
	return minf(own_px, from.distance_to(raft.global_position))


# de-la-mano-al-sitio: a job's frame stands where the finished thing will, but the work point is its spot as well: whoever
# stands there works on, and the locker beside it does not take their press.
func _own_px(from: Vector2) -> float:
	var own_px: float = from.distance_to(global_position)
	var laid := get_parent() as RaftJob
	return minf(own_px, from.distance_to(laid.raft.work_point.global_position)) if laid != null and is_instance_valid(laid.raft) else own_px
