class_name PhoneNet
extends RefCounted
## hospeda-el-telefono: what a phone has that a computer has not when it hosts: a mobile network nobody can
## come in by, a Wi-Fi of its own to share, and a menu that hands a text to WhatsApp or whatever its owner
## writes in. Only a phone asks (TouchNames.on).

const RUNTIME: String = "AndroidRuntime"
const INTENT: String = "android.content.Intent"
## How the makers name the adapters of the mobile network. The Wi-Fi is wlan0, and the one a phone shares
## with others wlan1, ap0 or swlan0.
const MOBILE_ADAPTERS: PackedStringArray = ["rmnet", "ccmni", "pdp", "ppp", "clat", "v4-", "seth", "epdg", "radio", "dummy"]

## What the lobby and the invitation say where a computer's lines name a computer, Windows or copying.
const SEND_TEXT: String = "Mandar invitación"
## un-fallo-en-el-telefono: the same menu for the text of "Contar un fallo".
const SEND: String = "Mandar"
const NO_WIFI: String = "Tu teléfono no está en ninguna Wi-Fi. Entra en una, o comparte la tuya y que los demás se conecten a ella."
## toc-toc-en-el-telefono: what "Toc, toc" says with no Wi-Fi, and at the first back while the host is waited for.
const BY_DATA: String = "Tu teléfono no está en ninguna Wi-Fi, y con sus datos pocas veces se entra. Conéctate a una antes de mandar el «Toc, toc»."
const STILL_WAITING: String = "Si sales, el «Toc, toc» que mandaste ya no sirve. Espera aquí, o dale atrás otra vez."
const LOBBY_NOTE: String = "Eso vale en la misma Wi-Fi. Si te vas a otra aplicación, el viaje se para pa' todo el mundo."
const THIS_PHONE: String = "este teléfono"
const HELP: String = "Para abrirlo a mano: el puerto UDP %d para %s, en la página de tu router, que suele ser %s."

## Hands a text to the phone's menu for sending; false when there is none. Tests replace it.
static var hand_over: Callable = _through_the_phone


## `interfaces` (NetPeers.adapters()) with no mobile network: the telephone company shares its addresses among
## many, and a friend who writes one reaches nobody.
static func without_mobile(interfaces: Array[Dictionary]) -> Array[Dictionary]:
	return interfaces.filter(func(adapter: Dictionary) -> bool: return not is_mobile(String(adapter.get("name", ""))))


static func is_mobile(adapter: String) -> bool:
	for word: String in MOBILE_ADAPTERS:
		if adapter.to_lower().begins_with(word):
			return true
	return false


## Opens the phone's menu to send `text` with. It is copied too, for whoever goes back and pastes it.
static func send(text: String) -> bool:
	DisplayServer.clipboard_set(text)
	return hand_over.call(text)


# Android's own classes, asked for by name: nothing here exists on another system.
static func _through_the_phone(text: String) -> bool:
	if not Engine.has_singleton(RUNTIME):
		return false
	var activity: Object = Engine.get_singleton(RUNTIME).call(&"getActivity")
	var intents: Object = JavaClassWrapper.wrap(INTENT)
	if activity == null or intents == null:
		return false
	var asked: Object = intents.call(&"Intent")
	asked.call(&"setAction", intents.get(&"ACTION_SEND"))
	asked.call(&"putExtra", intents.get(&"EXTRA_TEXT"), text)
	asked.call(&"setType", "text/plain")
	activity.call(&"startActivity", intents.call(&"createChooser", asked, ""))
	return true
