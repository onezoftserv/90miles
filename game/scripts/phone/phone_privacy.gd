class_name PhonePrivacy
extends RefCounted
## tus-datos: what the game knows of a player and where it goes, in the player's own words, which a store asks
## a phone's copy to say inside itself. `docs/release/privacy.md` is the same text for the store's page:
## `tools/page/test_page.py` compares them, so a line that changes here changes there. Nothing in it may be a promise the code breaks.

const TITLE: String = "Tus datos"
## Spanish, English: a paragraph each.
const TEXT: Array[Array] = [
	[
		"Esta es la política de privacidad de 90 Millas, y es corta porque hay poco que contar.",
		"This is the privacy policy of 90 Millas, and it is short because there is little to tell.",
	],
	[
		"El juego no nos manda nada: no pide cuenta, no tiene anuncios, no anota lo que haces para nadie y no llama a ningún servidor nuestro, porque no tenemos ninguno. Chivatos ya tuvimos bastantes.",
		"The game sends us nothing: it asks for no account, has no ads, keeps no notes on you for anybody and calls no server of ours, because we have none. We've had our fill of chivatos (snitches).",
	],
	[
		"Lo que se queda en tu teléfono: el nombre que escribes, tus ajustes, el número de tu juego, la dirección de la última partida que buscaste y la de tu casa si preparaste una invitación para otra casa o un «Toc, toc», el viaje que dejaste a medias, lo que llevas vivido y un registro de lo que hizo el programa. Si hospedas, también el nombre, el número, la pinta y las cosas de cada persona que entra, para seguir otro día; si entras en la partida de alguien, el nombre de quien hospedó. Nadie más lo lee. Cuando borras el juego, se borra con él. Si tienes encendida la copia de seguridad de Android, tu teléfono guarda también todo eso en tu cuenta de Google, y un teléfono nuevo te trae los recuerdos. Eso es entre tú y Google: nosotros no lo vemos.",
		"What stays on your phone: the name you type, your settings, your game's number, the address of the last game you looked for and your home's if you prepared an invitation for another house or a \"Knock, knock,\" the run you left unfinished, what you've been through in the game and a log of what the program did. If you host, also the name, the number, the look and the belongings of each person who joins, so the run can go on another day; if you join somebody's game, the host's name. Nobody else reads it. When you delete the game, all of it goes too. If Android's backup is on, your phone also keeps all that in your Google account, and a new phone brings your memories along. That is between you and Google: we never see it.",
	],
	[
		"Lo que sale de tu teléfono cuando juegas con otros: tu nombre, tu pinta, tu oficio, lo que traes de otros viajes y lo que haces en la isla van directo al aparato de quien hospeda, y de ahí a los demás. Va también un número al azar, el de tu juego, para que quien hospeda sepa que eres tú si se cae la línea o el viaje sigue otro día. Todo va sin cifrar y nada se queda en ningún sitio nuestro. Como en toda conexión directa, quien hospeda y tú pueden ver la dirección IP del otro lado: juega con gente que conozcas. La invitación para otra casa y el «Toc, toc» llevan la dirección IP de la tuya: mándalos solo a esa gente. Si pides jugar por internet, hospedes o no, el juego le habla a tu router: le pregunta esa dirección y le pide que abra el puerto. Y los dos juegos se llaman directo, de una casa a la otra. Si juegas a solas, el juego no manda nada.",
		"What leaves your phone when you play with others: your name, your look, your oficio, what you bring from other runs and what you do on the island go straight to the host's device, and from there to the others. So does a random number, your game's own, so that the host knows it is you if the connection drops or the run goes on another day. None of it is encrypted, and we keep none of it. As in any direct connection, you and the host can see each other's IP address: play with people you know. The invitation for another house and the \"Knock, knock\" carry your home's IP address: send them to those people alone. If you ask to play over the internet, hosting or not, the game talks to your router: it asks for that address and for the port to be opened. And the two games call each other directly, from one house to the other. When you play alone, the game sends nothing.",
	],
	[
		"Si nos cuentas un fallo, lo mandas tú, por donde tú quieras, y lo puedes leer antes. Lleva la versión, qué teléfono tienes, la isla y lo que llevabas encima. Tu nombre y tu dirección no van. Lo usamos para arreglar el juego y para nada más.",
		"If you report a problem, you are the one who sends it, any way you like, and you can read it first. It includes the version, which phone you have, the island and what you were carrying. Your name and your address are not in it. We use it to fix the game and for nothing else.",
	],
	[
		"Permisos: internet, para jugar con otros, y vibrar. Ni cámara, ni micrófono, ni contactos, ni dónde estás.",
		"Permissions: the internet, to play with others, and vibration. No camera, no microphone, no contacts, no location.",
	],
	[
		"El juego no está hecho para niños: lo recomendamos de 16 años en adelante.",
		"The game is not made for children: we suggest it for ages 16 and up.",
	],
	[
		"¿Dudas, o quieres que borremos un informe que mandaste? Escríbenos al correo que sale en la página de Google Play o, a la vista de todos, en github.com/onezoftserv/90miles/issues. Si algo de esto cambia un día, cambia aquí también.",
		"Questions, or want us to delete a report you sent? Write to the email on the Google Play page or, where everyone can see it, at github.com/onezoftserv/90miles/issues. If any of this changes one day, it changes here too.",
	],
]


## The whole text in the language of now.
static func text() -> String:
	return "\n\n".join(lines(Habla.english()))


static func lines(english: bool) -> PackedStringArray:
	var found := PackedStringArray()
	for paragraph: Array in TEXT:
		found.append(paragraph[1 if english else 0])
	return found
