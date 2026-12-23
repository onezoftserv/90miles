class_name PhoneWords
extends RefCounted
## en-la-mano: what the game says on a phone in the place of a line that names keys, a gamepad or a computer.
## The shared lines stay as they are: PhoneFrame puts these before them while it stands, and takes them away.

## A menu's line, as it is written in Spanish, and what a phone reads: Spanish, English. They stay with a gamepad or
## keys in hand (con-mando-y-teclas), so each is true of a finger and of a button.
const MENUS: Dictionary[String, Array] = {
	"Zafarse manteniendo la tecla": ["Zafarse manteniendo el botón", "Break free by holding the button"],
	"Un toque en vez de mantener la tecla": ["Un toque en vez de mantener el botón", "One tap instead of holding the button"],
	"Vibración del mando": ["Vibración", "Vibration"],
	"Las teclas y los botones del mando para cada cosa.": ["Qué hace cada botón.", "What each button does."],
	"Tu nombre, la pantalla, la escala y el volumen.": ["Tu nombre, el idioma, las letras y el volumen.", "Your name, the language, the letters and the volume."],
	"Abre una partida para hasta 4 jugadores. Los demás se unen por IP en el puerto UDP 7777.": ["Abre una partida para hasta 4 jugadores y manda la invitación por mensaje.", "Open a game for up to 4 players and send the invitation in a message."],
	"No se pudo guardar lo de este viaje: mira si queda espacio en el disco.": ["No se pudo guardar lo de este viaje: mira si queda espacio en el teléfono.", "This run could not be saved: see if the phone has room."],
	"El viaje no se pudo guardar. ¿Queda espacio en el disco?": ["El viaje no se pudo guardar. ¿Queda espacio en el teléfono?", "The run could not be saved. Is there room on the phone?"],
	"Entra a una partida con su dirección IP.": ["Entra a una partida con la invitación que te mandaron.", "Join a friend's game with the invitation they sent you."],
	"¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión.": ["¿No entra nadie? Que se pongan en la misma wifi que tú. Si están en otra casa, mándales la invitación de «Desde otra casa». Y tengan todos la misma versión.", "Nobody getting in? Have them use the same Wi-Fi as you. If they are in another house, send them the invitation from \"From another house.\" And make sure you all have the same version."],
	"Alguien quiso entrar con otra copia de la misma versión. Instalen todos el mismo zip.": ["Alguien quiso entrar con otra copia de la misma versión. Bajen todos el juego otra vez del mismo lugar.", "Somebody tried to come in with another copy of the same version. Everybody should download the game again from the same place."],
}
## The same for the lines of hud_text.tres.
const LINES: Dictionary[StringName, Array] = {
	&"rest_get_up": ["Toca pa' levantarte", "Tap to get up"],
	&"sky_arrows_gamepad": ["Dedo", "Finger"],
	&"rest_table_get_up": ["Toca pa' levantarte (se acaba la partida)", "Tap to get up (the game ends)"],
}
## The same for why a connection failed (net_backends.tres): whoever hosts may be on a phone or a computer.
const FAILURES: Dictionary[int, Array] = {
	NetFailure.Reason.TIMED_OUT: ["Nadie respondió en esa dirección. Revisa que la partida esté abierta y que los dos estén en la misma wifi; si hospeda una computadora, que Windows deje pasar el juego. Si están en casas distintas, pídele la invitación de «Desde otra casa».", "Nobody answered at that address. Check that the game is open and that you are both on the same Wi-Fi; if a computer hosts, that Windows lets the game through. If you are in different houses, ask for the invitation from \"From another house.\""],
	NetFailure.Reason.PORT_UNAVAILABLE: ["No se pudo abrir el puerto %d. Si hay otra partida abierta en este teléfono, ciérrala y prueba otra vez.", "Could not open port %d. If another game is open on this phone, close it and try again."],
	NetFailure.Reason.NO_ANSWER_OUTSIDE: ["Nadie respondió. La partida tiene que estar abierta, y quien hospeda tiene que abrir el puerto UDP %d en su router y, si es desde una computadora, dejar pasar el juego en Windows. Si están en la misma casa, pide la otra invitación.", "Nobody answered. The game has to be open, and the host has to forward UDP port %d on their router and, if a computer hosts, let the game through on Windows. If you are in the same house, ask for the other invitation."],
}

const LOCALES: PackedStringArray = ["es", "en"]

# One table of menu words a language, looked up before the game's own.
var _menus: Array[Translation] = []
# The file, held so that whoever loads it reads these lines; the lines of NetManager's own copy of its table; and
# what each said before.
var _lines: Resource = null
var _failures: Dictionary = {}
var _lines_before: Dictionary = {}
var _failures_before: Dictionary = {}


func speak() -> void:
	if not _menus.is_empty():
		return
	for column: int in LOCALES.size():
		var words := Translation.new()
		words.locale = LOCALES[column]
		for line: String in MENUS:
			words.add_message(line, String(MENUS[line][column]))
		_menus.append(words)
		# The first table that has a line answers, so the game's own goes back in after this one.
		var own: Array[Translation] = TranslationServer.find_translations(LOCALES[column], true)
		for table: Translation in own:
			TranslationServer.remove_translation(table)
		TranslationServer.add_translation(words)
		for table: Translation in own:
			TranslationServer.add_translation(table)
	_lines = load(HudText.PATH)
	_failures = NetManager.table.failure_texts
	in_fingers(true)
	_failures_before = _swap(_failures, FAILURES)


func forget() -> void:
	if _menus.is_empty():
		return
	for words: Translation in _menus:
		TranslationServer.remove_translation(words)
	_menus.clear()
	in_fingers(false)
	_swap(_failures, _failures_before)
	_lines = null
	_failures = {}


## con-mando-y-teclas: with a gamepad or a keyboard in hand the lines of play name its buttons, as on a computer.
func in_fingers(yes: bool) -> void:
	if _lines == null or yes != _lines_before.is_empty():
		return
	if yes:
		_lines_before = _swap(_lines.get(&"lines"), LINES)
	else:
		_swap(_lines.get(&"lines"), _lines_before)
		_lines_before = {}


# Puts `words` in `into` and gives back what was there.
static func _swap(into: Dictionary, words: Dictionary) -> Dictionary:
	var was: Dictionary = {}
	for key: Variant in words:
		was[key] = into[key]
		into[key] = PackedStringArray(words[key])
	return was
