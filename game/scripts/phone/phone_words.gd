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
	"¿No entra nadie? Busca en Windows «Permitir una aplicación a través del Firewall» y marca 90 Millas. Y tengan todos la misma versión.": ["¿No entra nadie? Que se pongan en la misma wifi que tú. Si están en otra casa, mándales la invitación de «Desde otra casa». Y tengan todos la misma versión.", "Nobody getting in? Have them use the same Wi-Fi as you. If they are in another house, send them the \"From another house\" invitation. And make sure you all have the same version."],
	"Alguien quiso entrar con otra copia de la misma versión. Instalen todos el mismo zip.": ["Alguien quiso entrar con otra copia de la misma versión. Bajen todos el juego otra vez del mismo lugar.", "Somebody tried to come in with the same version but a different copy. Everybody should download the game again from the same place."],
	"Copiado. Mándaselo a quien hospeda y espera aquí: en cuanto lo pegue, entras. Sirve diez minutos. Si Windows pregunta por la red, dale permiso.": ["Mándaselo a quien hospeda y vuelve aquí a esperar: en cuanto lo pegue, entras. Si ya lo pegó, puede tardar un minuto: no te vayas. Sirve diez minutos.", "Send it to the host and come back here to wait: as soon as they paste it, you are in. If they already have, it can take a minute: stay here. It is good for ten minutes."],
	"1. Tu IP pública: que la diga tu router, o búscala en internet («cuál es mi IP») y escríbela aquí.\n2. Copia el «Toc, toc», mándaselo solo a quien hospeda y espera sin cerrar esta ventana. En cuanto lo pegue, entras.": ["1. Tu IP pública: que la diga tu router, o búscala en internet («cuál es mi IP») y escríbela aquí.\n2. Manda el «Toc, toc» solo a quien hospeda y vuelve a esta ventana. Con el juego fuera de la vista nadie contesta; aquí, en cuanto lo pegue, entras.", "1. Your public IP: have your router say it, or search the web for \"what is my IP\" and type it here.\n2. Send the \"Knock, knock\" to the host only and come back to this window. With the game out of sight nobody answers; here, as soon as they paste it, you are in."],
	"1. Busca en internet «cuál es mi IP» y escríbela aquí. Cambia a veces.\n2. Copia la invitación y mándala.\n3. ¿Alguien no entra? Que te mande el «Toc, toc» que le da su juego. Cópialo y dale a «Pegar toc, toc».": ["1. Busca en internet «cuál es mi IP» y escríbela aquí. Cambia a veces.\n2. Manda la invitación y vuelve al juego.\n3. ¿Alguien no entra? Que te mande el «Toc, toc» que le da su juego. Cópialo y dale a «Pegar toc, toc».", "1. Search the web for \"what is my IP\" and type it here. It can change.\n2. Send the invitation and come back to the game.\n3. Somebody can't get in? Have them send you the \"Knock, knock\" their game gives them. Copy it and press \"Paste knock, knock.\""],
	"Abierto. Copia la invitación y mándala. Se cierra cuando acabe la partida.": ["Abierto. Manda la invitación. Se cierra cuando acabe la partida.", "Open. Send the invitation. It closes when the game ends."],
}
## The same for the lines of hud_text.tres.
const LINES: Dictionary[StringName, Array] = {
	&"rest_get_up": ["Toca pa' levantarte", "Tap to get up"],
	# With large letters the whole line would run on under the button that was just touched.
	&"rest_meanwhile_eat": ["Mientras, un bocao da fuerza.", "A bite to eat gives you strength."],
	&"rest_meanwhile_still": ["Párate a coger aire y come algo.", "Stand still for breath and eat."],
	&"sky_arrows_gamepad": ["Dedo", "Finger"],
	&"rest_table_get_up": ["Toca pa' levantarte (se acaba la partida)", "Tap to get up (the game ends)"],
}
## The same for why a connection failed (net_backends.tres): whoever hosts may be on a phone or a computer.
const FAILURES: Dictionary[int, Array] = {
	NetFailure.Reason.TIMED_OUT: ["Nadie respondió en esa dirección. Revisa que la partida esté abierta y que los dos estén en la misma wifi; si hospeda una computadora, que Windows deje pasar el juego. Si están en casas distintas, pídele la invitación de «Desde otra casa».", "Nobody answered at that address. Check that the game is open and that you are both on the same Wi-Fi; if a computer hosts, that Windows lets the game through. If you are in different houses, ask for the invitation from \"From another house.\""],
	NetFailure.Reason.PORT_UNAVAILABLE: ["No se pudo abrir el puerto %d. Si hay otra partida abierta en este teléfono, ciérrala y prueba otra vez.", "Could not open port %d. If another game is open on this phone, close it and try again."],
	NetFailure.Reason.NOBODY_CALLED: ["En diez minutos no llamó nadie, y ese «Toc, toc» ya no sirve: manda otro. Si lo habían pegado con la partida abierta, y la invitación y tu IP son de hoy, conéctate a una Wi-Fi y dale antes a «Preguntarle a mi router». Si ya lo hiciste, entre esas dos casas no hay paso: que hospede alguien más, o que abran allá el puerto a mano.", "Nobody called in ten minutes, and that \"Knock, knock\" is no good now: send another. If they had pasted it with the game open, and the invitation and your IP are today's, get on Wi-Fi and press \"Ask my router\" first. If you already did, there is no way through between those two houses: have somebody else host, or have them forward the port by hand."],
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
