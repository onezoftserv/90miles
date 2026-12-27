class_name InStep
extends RefCounted
## a-dos-pantallas: two games on one computer, each running as fast as it can, kept to the same frame. Each tells the
## other over a local line that it has begun a frame, and waits when it is `LEAD` ahead. With it goes a message, when
## there is one (a Dictionary). A game that ends, or is not there, holds nobody.

const LEAD: int = 1
## Real seconds one waits for the other (an island is being made, a program starts).
const PATIENCE_S: float = 240.0

var frame: int = 0
var theirs: int = 0
## What the other said last, by key, and the messages not taken yet.
var heard: Dictionary = {}
var inbox: Array[Dictionary] = []

## Real milliseconds spent waiting for the other, added up.
var waited_ms: float = 0.0

var _server: TCPServer = null
var _line: StreamPeerTCP = null
var _outbox: Array[Dictionary] = []
var _half: String = ""
var _port: int = 0
var _gone: bool = false


static func hosted(port: int) -> InStep:
	var made := InStep.new()
	made._server = TCPServer.new()
	if made._server.listen(port, "127.0.0.1") != OK:
		push_error("InStep: no line on port %d" % port)
	return made


static func joined(port: int) -> InStep:
	var made := InStep.new()
	made._port = port
	return made


## Whether the other game is still there.
func together() -> bool:
	return not _gone and _line != null and _line.get_status() == StreamPeerTCP.STATUS_CONNECTED


## Something for the other game, sent with the next frame.
func say(message: Dictionary) -> void:
	_outbox.append(message)


## Tells the frame begun and what this game `is`, and waits for the other. False once the other is gone.
func step(state: Dictionary) -> bool:
	if _gone or not _meet():
		return false
	frame += 1
	var out: Dictionary = {"f": frame, "is": state, "say": _outbox}
	_outbox = []
	_line.put_data((JSON.stringify(out) + "\n").to_utf8_buffer())
	var since: int = Time.get_ticks_msec()
	var from_us: int = Time.get_ticks_usec()
	while true:
		_listen()
		if theirs >= frame - LEAD:
			waited_ms += (Time.get_ticks_usec() - from_us) / 1000.0
			return true
		if not together() or Time.get_ticks_msec() - since > PATIENCE_S * 1000.0:
			_gone = true
			return false
		OS.delay_usec(50)
	return true


func hang_up() -> void:
	if _line != null:
		_line.disconnect_from_host()
	if _server != null:
		_server.stop()
	_gone = true


func _meet() -> bool:
	if _line != null and _line.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		return true
	var since: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - since < PATIENCE_S * 1000.0:
		if _line == null and _server != null and _server.is_connection_available():
			_line = _server.take_connection()
		if _line != null:
			_line.poll()
			if _line.get_status() == StreamPeerTCP.STATUS_CONNECTED:
				_line.set_no_delay(true)
				return true
		if _server == null and (_line == null or _line.get_status() == StreamPeerTCP.STATUS_ERROR):
			# The other game is not there yet.
			_line = StreamPeerTCP.new()
			_line.connect_to_host("127.0.0.1", _port)
		OS.delay_msec(5)
	_gone = true
	return false


func _listen() -> void:
	_line.poll()
	var count: int = _line.get_available_bytes()
	if count <= 0:
		return
	var got: Array = _line.get_data(count)
	_half += (got[1] as PackedByteArray).get_string_from_utf8()
	var lines: PackedStringArray = _half.split("\n")
	_half = lines[lines.size() - 1]
	for i: int in lines.size() - 1:
		var read: Variant = JSON.parse_string(lines[i])
		if not read is Dictionary:
			continue
		theirs = int((read as Dictionary).get("f", theirs))
		heard = (read as Dictionary).get("is", {})
		for message: Variant in (read as Dictionary).get("say", []):
			if message is Dictionary:
				inbox.append(message)
