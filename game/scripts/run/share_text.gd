class_name ShareText
extends RefCounted
## la-clave (ui-shell "The words to give a friend"): the lines a player copies to send a friend, one line each, for
## `LineEdit` drops line breaks when something is pasted. None of its own words is on the list of the clave's, so
## the whole message reads back as the clave it carries.

const CLAVE_ES: String = "90 MILLAS · Te paso la clave de mi viaje: %s · serie %d · A ver hasta dónde llegas."
const CLAVE_EN: String = "90 MILLAS · Here's the code for my run: %s · series %d · Let's see how far you get."


## The message that carries `number`, in `locale`, with this copy's series.
static func clave(number: int, locale: String = Habla.locale) -> String:
	return Habla.raw(CLAVE_ES, CLAVE_EN, locale) % [Clave.words_of(number), Serie.NUMBER]
