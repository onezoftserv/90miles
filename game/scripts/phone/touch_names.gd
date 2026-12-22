class_name TouchNames
extends RefCounted
## con-los-dedos: what the game calls each thing the glass can do: the picture on its button, as a letter
## of assets/fonts/touch_symbols.fnt (tools/art/touch.py), so a prompt reads "[hand] Recoger". PhoneFrame
## alone turns it on: off a phone nothing here is ever asked.

const SYMBOLS_PATH: String = "res://assets/fonts/touch_symbols.fnt"
## The same pictures for the large letters.
const LARGE_SYMBOLS_PATH: String = "res://assets/fonts/touch_symbols_large.fnt"
const FIRST_LETTER: int = 0xE100
## The pictures of tools/art/touch_icons.json, in its order.
const PICTURES: Array[StringName] = [
	&"hand", &"use", &"attack", &"crouch", &"give", &"map", &"rest", &"chat", &"menu", &"card", &"back",
	&"up", &"down", &"left", &"right", &"run", &"stick",
]
const ACTIONS: Dictionary[StringName, StringName] = {
	&"interact": &"hand", &"ui_accept": &"hand", &"use_item": &"use", &"attack": &"attack",
	&"crouch": &"crouch", &"give_item": &"give", &"map": &"map", &"rest": &"rest", &"quick_chat": &"chat",
	&"pause": &"menu", &"item_card": &"card", &"ui_cancel": &"back", &"list_up": &"up",
	&"list_down": &"down", &"run": &"run", &"move_up": &"stick", &"move_down": &"stick",
	&"move_left": &"stick", &"move_right": &"stick",
}

## The player plays on the glass.
static var on: bool = false


static func letter(picture: StringName) -> String:
	var at: int = PICTURES.find(picture)
	return String.chr(FIRST_LETTER + at) if at >= 0 else ""


## Whether `words` name a button by its picture.
static func has(words: String) -> bool:
	for index: int in PICTURES.size():
		if words.contains(String.chr(FIRST_LETTER + index)):
			return true
	return false


## The picture of `action`'s button, or "" for one the glass has no button for (its gamepad name stays).
static func of(action: StringName) -> String:
	return letter(ACTIONS.get(action, &"")) if on else ""
