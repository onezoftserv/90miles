class_name PhoneCall
extends RefCounted
## me-estan-llamando: a phone that leaves the game (a call, a message, the lock) while playing with friends. The
## phone stops the program, so what the others must know is said as it goes; back after more than SHORT_S, a
## friend's phone joins again by itself, for the line it left is old by then and answers late if at all.

## Away for less than this, the same line goes on.
const SHORT_S: float = 8.0

## The time of day: a phone asleep stops every other clock. Tests answer it.
var clock: Callable = Time.get_unix_time_from_system
# When it left, or -1 while the game is on the screen.
var _left_at: float = -1.0
# The same by the clock that times the run.
var _run_left_at: float = 0.0


func leave(shell: GameShell) -> void:
	if _left_at >= 0.0:
		return
	_left_at = clock.call()
	_run_left_at = shell.clock.call()
	if is_instance_valid(shell.session):
		shell.session.say_away(true)


func come_back(shell: GameShell) -> void:
	if _left_at < 0.0:
		return
	var gone_s: float = clock.call() - _left_at
	_left_at = -1.0
	shell.leave_out(shell.clock.call() - _run_left_at)
	if gone_s >= SHORT_S and shell.join_again():
		return
	if is_instance_valid(shell.session):
		shell.session.say_away(false)
