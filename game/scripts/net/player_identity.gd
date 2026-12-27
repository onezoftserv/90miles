class_name PlayerIdentity
extends RefCounted
## la-firma ("Player identity"): an install's random player id and the key that proves it is theirs, both kept as
## lowercase hex. The game sends the key to nobody (a phone's own backup takes it along with the rest:
## telefono-nuevo). A host asks a question nobody has asked before and gets it signed (ECDSA on the curve P-256 with
## SHA-256, both of them Godot's own `Crypto`), so nothing that travels lets that host, or whoever listens, pass for
## this player at another door. The host keeps only the proof: the hash of the key's public half.

const ID_LENGTH: int = 32
const KEY_LENGTH: int = 64
const HEX_DIGITS: String = "0123456789abcdef"
const QUESTION_BYTES: int = 32
## A point of the curve, not compressed: a 4 and its two numbers.
const PUBLIC_BYTES: int = 65
const POINT_MARK: int = 4
## A signature takes 72 at most.
const SIGNATURE_BYTES: int = 72
## What is signed says what it is signed for, so it is good for nothing else.
const PURPOSE: String = "90 Millas: quien entra en la partida"
# Godot reads keys of this curve and has no call that makes one. A key of the curve is a random number, and these
# are the standard forms such a number and its public half are written in (RFC 5915 and RFC 5480).
const PRIVATE_FORM: String = "30310201010420%sa00a06082a8648ce3d030107"
const PUBLIC_FORM: String = "3059301306072a8648ce3d020106082a8648ce3d030107034200%s"
const PRIVATE_NAME: String = "EC PRIVATE KEY"
const PUBLIC_NAME: String = "PUBLIC KEY"

var id: String = ""
var key: String = ""


## A fresh random identity.
static func create() -> PlayerIdentity:
	return from(Crypto.new().generate_random_bytes(ID_LENGTH / 2).hex_encode(), _new_key())


## An identity with these values, unchecked (see is_valid()).
static func from(player_id: String, player_key: String) -> PlayerIdentity:
	var identity := PlayerIdentity.new()
	identity.id = player_id
	identity.key = player_key
	return identity


## Whether `text` is exactly `length` lowercase hex digits.
static func is_hex(text: String, length: int) -> bool:
	if text.length() != length:
		return false
	for i: int in text.length():
		if not HEX_DIGITS.contains(text[i]):
			return false
	return true


## Whether `text` is a key: a number of the curve. Not all of those that fit are one, and this leaves out the few
## that are not, with one good one in four thousand million.
static func is_key(text: String) -> bool:
	return is_hex(text, KEY_LENGTH) and not text.begins_with("ffffffff") and text != "0".repeat(KEY_LENGTH)


## Whether `bytes` have the shape of a public half.
static func is_public_key(bytes: PackedByteArray) -> bool:
	return bytes.size() == PUBLIC_BYTES and bytes[0] == POINT_MARK


## The only form in which a host keeps who somebody is: the SHA-256 of their public half.
static func proof_of(public_half: PackedByteArray) -> PackedByteArray:
	return _sum(public_half)


## A question for whoever wants to come in. Each one is asked once.
static func new_question() -> PackedByteArray:
	return Crypto.new().generate_random_bytes(QUESTION_BYTES)


## Whether `signature` is `player_id`'s answer to `question`, made with the key whose public half this is.
static func is_answer(signature: PackedByteArray, question: PackedByteArray, player_id: String, public_half: PackedByteArray) -> bool:
	if signature.is_empty() or signature.size() > SIGNATURE_BYTES or not is_public_key(public_half):
		return false
	var public := _read_key(PUBLIC_FORM % public_half.hex_encode(), PUBLIC_NAME, true)
	return public != null and Crypto.new().verify(HashingContext.HASH_SHA256, _signed_sum(question, player_id, public_half), signature, public)


func is_valid() -> bool:
	return is_hex(id, ID_LENGTH) and is_key(key)


## The half of the key that any host may see; empty when the key is no key.
func public_key() -> PackedByteArray:
	var private := _private()
	if private == null:
		return PackedByteArray()
	# True: the public half alone.
	var text: String = private.save_to_string(true)
	var inside: String = "".join(Array(text.split("\n")).filter(func(line: String) -> bool: return not line.begins_with("-")))
	return Marshalls.base64_to_raw(inside).slice(-PUBLIC_BYTES)


func proof() -> PackedByteArray:
	return proof_of(public_key())


## This player's answer to a host's question; empty when it is not one of ours.
func answer(question: PackedByteArray) -> PackedByteArray:
	if question.size() != QUESTION_BYTES or not is_valid():
		return PackedByteArray()
	return Crypto.new().sign(HashingContext.HASH_SHA256, _signed_sum(question, id, public_key()), _private())


static func _new_key() -> String:
	var made: String = ""
	while not is_key(made):
		made = Crypto.new().generate_random_bytes(KEY_LENGTH / 2).hex_encode()
	return made


func _private() -> CryptoKey:
	return _read_key(PRIVATE_FORM % key, PRIVATE_NAME, false) if is_key(key) else null


static func _read_key(form: String, form_name: String, public_only: bool) -> CryptoKey:
	var read := CryptoKey.new()
	var text: String = "-----BEGIN %s-----\n%s\n-----END %s-----\n" % [form_name, Marshalls.raw_to_base64(form.hex_decode()), form_name]
	return read if read.load_from_string(text, public_only) == OK else null


static func _signed_sum(question: PackedByteArray, player_id: String, public_half: PackedByteArray) -> PackedByteArray:
	return _sum(PURPOSE.to_utf8_buffer() + _sum(question) + _sum(player_id.to_utf8_buffer()) + _sum(public_half))


static func _sum(bytes: PackedByteArray) -> PackedByteArray:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	# An empty update is an error to Godot.
	if not bytes.is_empty():
		context.update(bytes)
	return context.finish()
