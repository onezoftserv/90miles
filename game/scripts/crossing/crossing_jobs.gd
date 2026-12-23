class_name CrossingJobs
extends RefCounted
## las-manos-libres (crossing "Free hands are told a job"): when the viewer has stood on the deck a while
## with nothing asked of them and nothing on the line row, the row names one job nobody is at: the paddle
## (piedra-al-frente), the watch at the bow, the hand line at the stern, or a slack rope (jalen-parejo). Each is named at most once a crossing, and never again in
## this game once the viewer has done it. Riders begin with different jobs, by their place in the crew,
## so four idle hands are not all sent to the bow. Each peer keeps its own; it reads the crossing and
## changes nothing.

enum Job {
	NONE,
	BOW,
	STERN,
	PADDLE,
	ROPE,
}

## A frame counts for at most this long, so a hitch is not a quiet spell.
const MAX_FRAME_S: float = 0.25

## The jobs the viewer has done since the game was opened (Job -> true).
static var learned: Dictionary[int, bool] = {}

var text: CrossingText = CrossingText.standard()
## The jobs named on this crossing (Job -> true).
var told: Dictionary[int, bool] = {}
## The job on the row now.
var showing: Job = Job.NONE
var _quiet_s: float = 0.0
var _left_s: float = 0.0


## One frame of `delta` seconds of the crossing for the rider `peer`; `row_free` while nothing else has
## the line row.
func step(crossing: Crossing, peer: int, row_free: bool, delta: float) -> void:
	var spent: float = clampf(delta, 0.0, MAX_FRAME_S)
	if crossing.is_at_paddle(peer):
		learned[Job.PADDLE] = true
	if crossing.lookout == peer and peer != 0:
		learned[Job.BOW] = true
	if crossing.troll.reeler == peer and peer != 0:
		learned[Job.STERN] = true
	if crossing.ropes.hands.has(peer):
		learned[Job.ROPE] = true
	if showing != Job.NONE:
		_left_s -= spent
		if _left_s <= 0.0 or not row_free or not _is_open(crossing, peer, showing):
			showing = Job.NONE
			_quiet_s = 0.0
		return
	if not row_free or not _is_idle(crossing, peer):
		_quiet_s = 0.0
		return
	_quiet_s += spent
	if _quiet_s < text.job_quiet_s or crossing.plan.length_s - crossing.elapsed_s < text.job_show_s:
		return
	for job: Job in _order(crossing.peers().find(peer)):
		if not told.has(job) and not learned.has(job) and _is_open(crossing, peer, job):
			told[job] = true
			showing = job
			_left_s = text.job_show_s
			return


# The jobs in the order the rider in `place` of the crew hears of them.
func _order(place: int) -> Array[Job]:
	var order: Array[Job] = [Job.PADDLE, Job.BOW, Job.STERN]
	if place % 2 == 1:
		order.reverse()
	# The third and the fourth begin with the ropes, which go faster in two pairs of hands.
	if place >= 2:
		order.push_front(Job.ROPE)
	else:
		order.push_back(Job.ROPE)
	return order


## What the row says of the job on it in `crossing`, or "" (con-mas-cuento: in the way this peer's player has not
## read).
func line(crossing: Crossing, locale: String) -> String:
	match showing:
		Job.BOW:
			return crossing.words.line(crossing.session(), "oficio_proa", text.job_bow, locale)
		Job.STERN:
			return crossing.words.line(crossing.session(), "oficio_popa", text.job_stern, locale)
		Job.PADDLE:
			return crossing.words.line(crossing.session(), "oficio_remo", text.job_paddle, locale)
		Job.ROPE:
			return crossing.words.line(crossing.session(), "oficio_soga", text.job_rope, locale)
	return ""


# Whether `peer` stands aboard with their hands free.
func _is_idle(crossing: Crossing, peer: int) -> bool:
	var body := crossing.body_of(peer)
	return body != null and crossing.rider_state(peer) == Crossing.Rider.ABOARD and not body.downed \
		and not body.intent.interact_held and crossing.lookout != peer


# Whether nobody is at `job` and `peer` could take it.
func _is_open(crossing: Crossing, peer: int, job: Job) -> bool:
	match job:
		Job.PADDLE:
			return crossing.may_paddle(peer) and absf(crossing.steer.velocity) <= crossing.tuning.pull_back_tiles_per_s + Crossing.EPSILON_S
		Job.BOW:
			return crossing.lookout == 0 and not crossing.bow_spots().is_empty()
		Job.STERN:
			return crossing.troll.state == CrossingTroll.State.IN and crossing.troll.can_fish(crossing, crossing.body_of(peer))
		Job.ROPE:
			return crossing.ropes.any_slack(crossing)
	return false
