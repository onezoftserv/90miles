extends Node
## telefono-humilde: the measure of a phone (PhoneMeasure), on a computer and by itself:
##   xvfb-run -a -s "-screen 0 1600x720x24" godot --path game --rendering-driver opengl3 --resolution 1600x720 \
##       res://tests/manual/phone_measure.tscn [-- --slow] [--ticks=60]
## Without a window (--headless) it says the work of the game itself, with nothing drawn. --slow plays from the start as
## on a phone that cannot draw 60 pictures; --before does so as it was before this change. Compare on one machine only.

const FRAME: PackedScene = preload("res://scenes/phone/phone_frame.tscn")

var frame: PhoneFrame = null


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		get_window().size = Vector2i(1600, 720)
	PhoneMeasure.asked = true
	frame = FRAME.instantiate() as PhoneFrame
	add_child(frame)
	if OS.get_cmdline_user_args().has("--slow"):
		frame.pace.saves = true
		frame.shell.settings.saves_battery = true
	if OS.get_cmdline_user_args().has("--before"):
		frame.shell.settings.saves_battery = true
		frame.thrift = Idle.new()
		frame.pace = AsBefore.new()
		process_priority = 1


func _process(_delta: float) -> void:
	if OS.get_cmdline_user_args().has("--before"):
		Engine.physics_ticks_per_second = PhonePace.FULL
	if not frame.measure.lines.is_empty() and frame.measure.lines[frame.measure.lines.size() - 1] == "END":
		PhoneMeasure.forget_files()
		AudioManager.stop_loops()
		get_tree().quit()


class Idle extends PhoneThrift:
	func picture(_delta: float, _spare: bool) -> void:
		pass


class AsBefore extends PhonePace:
	func pass_time(_delta: float, _held: bool) -> void:
		pass
