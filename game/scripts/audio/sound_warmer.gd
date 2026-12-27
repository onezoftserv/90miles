class_name SoundWarmer
extends RefCounted
## sin-esperar-la-orquesta (audio "The first screen does not wait for the sounds"): reads the bank's files one after another
## while the title shows, on a thread of its own, so that the game never waits for them all and none is read as it is
## needed. Its own thread, because the engine has one or two for slow work on most machines, and the next islands are
## made there for seconds. What the first screens can ask for comes first (the title's tune, the lobby's, which is one press
## away, and the buttons) and the endings last. A sound asked for
## before its turn is read then and there by SoundData. It holds nothing itself: what is read goes to its SoundData.
## la-musica-cuando-toca: on a phone the scores that come and go (PhoneMusic), all but the title's, wait to be asked for.
## Whoever starts it calls `step` each frame, and `finish` before letting go of it.

## What the menus play begins so.
const MENUS: String = "ui_"


# One file to read: whose, and its number (SoundData.take).
class Turn:
	extends RefCounted
	var sound: SoundData = null
	var number: int = 0


# What the thread has read and the game has not taken yet. The only thing both touch, one at a time.
class Shelf:
	extends RefCounted
	var _lock := Mutex.new()
	var _read: Array[AudioStream] = []
	var _closed: bool = false

	func put(stream: AudioStream) -> void:
		_lock.lock()
		_read.append(stream)
		_lock.unlock()

	func take_all() -> Array[AudioStream]:
		_lock.lock()
		var taken: Array[AudioStream] = _read
		_read = []
		_lock.unlock()
		return taken

	func size() -> int:
		_lock.lock()
		var count: int = _read.size()
		_lock.unlock()
		return count

	func close() -> void:
		_lock.lock()
		_closed = true
		_lock.unlock()

	func is_closed() -> bool:
		_lock.lock()
		var closed: bool = _closed
		_lock.unlock()
		return closed


# In the order they are read, and how many of them the game has taken.
var _turns: Array[Turn] = []
var _taken: int = 0
var _shelf := Shelf.new()
var _thread: Thread = null


func _init(bank: SoundBank) -> void:
	if bank == null:
		return
	var endings: Array[StringName] = bank.shell_music()
	var lobby: Array[Turn] = []
	var menus: Array[Turn] = []
	var rest: Array[Turn] = []
	var last: Array[Turn] = []
	for sound: SoundData in bank.entries:
		if sound == null or (sound.id != bank.title_music and PhoneMusic.comes_and_goes(sound)):
			continue
		var into: Array[Turn] = rest
		if sound.id == bank.title_music:
			into = _turns
		elif sound.id == bank.lobby_music:
			into = lobby
		elif String(sound.id).begins_with(MENUS):
			into = menus
		elif endings.has(sound.id):
			into = last
		for number: int in sound.take_count() + 1:
			if sound.is_read(number) or sound.path_of(number).is_empty():
				continue
			var turn := Turn.new()
			turn.sound = sound
			turn.number = number
			into.append(turn)
	_turns.append_array(lobby)
	_turns.append_array(menus)
	_turns.append_array(rest)
	_turns.append_array(last)


## The names of the files still to come, in the order they are read.
func paths() -> PackedStringArray:
	var found: PackedStringArray = []
	for index: int in range(_taken, _turns.size()):
		found.append(_turns[index].sound.path_of(_turns[index].number))
	return found


## Begins to read. Nothing to read needs no thread.
func start() -> void:
	if _thread != null or left() == 0:
		return
	_thread = Thread.new()
	_thread.start(_read_all.bind(paths(), _shelf))


## One frame of it: hands what was read to its sounds. False once every file is in.
func step() -> bool:
	if _thread == null:
		return false
	_take_in()
	if left() > 0:
		return true
	_thread.wait_to_finish()
	_thread = null
	return false


## The game closes: waits for the one file being read and reads no more.
func finish() -> void:
	if _thread == null:
		return
	_shelf.close()
	_thread.wait_to_finish()
	_thread = null
	_take_in()
	_turns.resize(_taken)


## How many files are still to come.
func left() -> int:
	return _turns.size() - _taken


func _take_in() -> void:
	for stream: AudioStream in _shelf.take_all():
		_turns[_taken].sound.keep(_turns[_taken].number, stream)
		_taken += 1


# On the thread. It knows names and the shelf, nothing of the game. A name with no file leaves a gap on the shelf.
static func _read_all(names: PackedStringArray, shelf: Shelf) -> void:
	for path: String in names:
		if shelf.is_closed():
			return
		shelf.put(ResourceLoader.load(path) as AudioStream if ResourceLoader.exists(path) else null)
