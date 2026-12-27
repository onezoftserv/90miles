class_name RaftJob
extends BuildSite
## A mend or a fitting being worked on a raft (island-stop "Raft jobs are shared"): a build site on
## the raft, where the finished thing will be (`Raft.job_offset`), at the same path on every peer (`Raft/Job`). Anyone deposits its inputs
## and works it as at any build site, and its deposits and progress reach every peer the way a
## level site's do. It never becomes a structure: when the work is done the host tells the raft
## (`Raft.finish_job`), which mends or fits itself and closes the job everywhere; a client's copy
## only marks itself done and waits for the raft's state. The host remembers who deposited what, so
## a launch can give it back (`Raft.end_job`).

## The raft this job is on.
var raft: Raft = null
# Host: one entry per item moved in, {body, id, count}.
var _given: Array[Dictionary] = []


# Every unit that goes in is remembered as its giver's (lo-pesao: a heavy find too), so a launch can give it back.
func _note_given(player: PlayerBody, id: StringName, count: int) -> void:
	super(player, id, count)
	_given.append({"body": player, "id": id, "count": count})


## de-la-mano-al-sitio: a mend is worked on the raft itself; a fitting on its frame.
func aim_from(from: Vector2) -> Vector2:
	var on_hull: bool = is_instance_valid(raft) and recipe.output_kind != RecipeData.OutputKind.VESSEL_UPGRADE
	return raft.aim_from(from) if on_hull else global_position


## quien-cae-suelta: the raft's, for a fitting too: it is worked from anywhere along the raft.
func near_side(from: Vector2) -> Vector2:
	return raft.aim_from(from) if is_instance_valid(raft) else global_position


## Host: what each player put in, {body, id, count} per deposit.
func given() -> Array[Dictionary]:
	return _given


# Done: the host pushes it as built and has the raft take the result; a client's copy waits for the
# raft's state, which closes it.
func _complete() -> void:
	_mark_built()
	if is_instance_valid(raft):
		raft.job_worked(recipe)
	if not multiplayer.is_server():
		return
	_push_state()
	if is_instance_valid(raft):
		raft.finish_job(recipe)
