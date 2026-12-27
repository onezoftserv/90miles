class_name HouseNote
extends RefCounted
## toc-toc (net-platform "What a message says about a house"): one word that carries how to call at a house:
## its public addresses, the UDP port and, in a friend's answer, the secret the host's game must say to be
## believed. An IPv6 in plain figures would be broken by the chats that turn ":100:" into a picture, so the
## word is only capital letters, figures and a hyphen, and it ends in a check that tells one cut short.

## INVITES goes with a host's invitation, KNOCKS is a friend's "Toc, toc".
enum Kind { INVITES, KNOCKS }

const PREFIXES: Dictionary[int, String] = {Kind.INVITES: "VEN-", Kind.KNOCKS: "TOC-"}
## No I, L, O or U: whoever has to type it by hand cannot take one for another.
const LETTERS: String = "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const BLANKS: String = " \t\r\n"
const LOOKALIKES: Dictionary[String, String] = {"I": "1", "L": "1", "O": "0"}
## A computer may hold several IPv6 addresses and cannot tell which one its packets leave with.
const MAX_SIX: int = 4
const SECRET_BYTES: int = 4
const FOUR_BYTES: int = 4
const SIX_BYTES: int = 16

var kind: Kind = Kind.INVITES
## The public IPv4, "" when not known.
var four: String = ""
var six: PackedStringArray = []
var port: int = NetPeers.DEFAULT_PORT
var secret: PackedByteArray = [0, 0, 0, 0]


static func of(kind_of_note: Kind, public: String, own_six: PackedStringArray, open_port: int) -> HouseNote:
	var note := HouseNote.new()
	note.kind = kind_of_note
	note.four = public
	note.six = own_six.slice(0, MAX_SIX)
	note.port = open_port
	if kind_of_note == Kind.KNOCKS:
		note.secret = Crypto.new().generate_random_bytes(SECRET_BYTES)
	return note


## Every address to call at, the IPv4 first.
func addresses() -> PackedStringArray:
	var all: PackedStringArray = [] if four.is_empty() else [four]
	all.append_array(six)
	return all


func word() -> String:
	var bytes: PackedByteArray = [port >> 8, port & 255, (1 if four.is_empty() else 0) << 4 | six.size()]
	bytes.append_array(secret)
	if not four.is_empty():
		bytes.append_array(bytes_of(four))
	for address: String in six:
		bytes.append_array(bytes_of(address))
	bytes.append(_check(bytes, kind))
	return PREFIXES[kind] + _spell(bytes)


## The last whole word of a house in `text`, whatever is around it, or null.
static func find(text: String) -> HouseNote:
	var upper: String = text.to_upper()
	var best: HouseNote = null
	var best_at: int = -1
	for each: Kind in PREFIXES:
		var at: int = upper.rfind(PREFIXES[each])
		while at > best_at:
			var note: HouseNote = _read(upper.substr(at + PREFIXES[each].length()), each)
			if note != null:
				best = note
				best_at = at
			at = upper.rfind(PREFIXES[each], at - 1) if at > 0 else -1
	return best


# From the first letter after the prefix to the first character that cannot be part of the word. A program that cuts
# long lines, or whoever types it in groups, leaves blanks inside. One that names no house on the internet is none:
# whoever made it by hand would choose where this computer writes to.
static func _read(from: String, as_kind: Kind) -> HouseNote:
	var bytes: PackedByteArray = []
	var held: int = 0
	var bits: int = 0
	for letter: String in from:
		if BLANKS.contains(letter):
			continue
		var value: int = LETTERS.find(LOOKALIKES.get(letter, letter))
		if value < 0:
			break
		held = held << 5 | value
		bits += 5
		if bits >= 8:
			bits -= 8
			bytes.append(held >> bits & 255)
			held &= (1 << bits) - 1
	var head: int = 3 + SECRET_BYTES
	if bytes.size() <= head:
		return null
	var note := HouseNote.new()
	note.kind = as_kind
	note.port = bytes[0] << 8 | bytes[1]
	var has_four: bool = bytes[2] >> 4 == 0
	var sixes: int = bytes[2] & 15
	var size: int = head + (FOUR_BYTES if has_four else 0) + sixes * SIX_BYTES
	# Anything glued behind the word is not part of it.
	if sixes > MAX_SIX or note.port == 0 or bytes.size() <= size or bytes[size] != _check(bytes.slice(0, size), as_kind):
		return null
	note.secret = bytes.slice(3, head)
	var at: int = head
	if has_four:
		note.four = "%d.%d.%d.%d" % [bytes[at], bytes[at + 1], bytes[at + 2], bytes[at + 3]]
		at += FOUR_BYTES
		if not NetPeers.is_public_four(note.four):
			return null
	for _i: int in sixes:
		var groups: PackedStringArray = []
		for group: int in 8:
			groups.append("%x" % (bytes[at + group * 2] << 8 | bytes[at + group * 2 + 1]))
		note.six.append(":".join(groups))
		at += SIX_BYTES
		if not NetPeers.is_public_six(note.six[-1]):
			return null
	return note


static func _spell(bytes: PackedByteArray) -> String:
	var spelled: String = ""
	var held: int = 0
	var bits: int = 0
	for byte: int in bytes:
		held = held << 8 | byte
		bits += 8
		while bits >= 5:
			bits -= 5
			spelled += LETTERS[held >> bits & 31]
			held &= (1 << bits) - 1
	return spelled if bits == 0 else spelled + LETTERS[held << (5 - bits) & 31]


static func bytes_of(address: String) -> PackedByteArray:
	var bytes: PackedByteArray = []
	if not address.contains(":"):
		for part: String in address.split("."):
			bytes.append(part.to_int())
		return bytes
	var halves: PackedStringArray = address.split("::")
	var left: PackedStringArray = halves[0].split(":", false)
	var right: PackedStringArray = halves[1].split(":", false) if halves.size() > 1 else PackedStringArray()
	for _i: int in 8 - left.size() - right.size():
		left.append("0")
	for group: String in left + right:
		bytes.append(group.hex_to_int() >> 8)
		bytes.append(group.hex_to_int() & 255)
	return bytes


# The kind is part of it, so one never passes for the other.
static func _check(bytes: PackedByteArray, as_kind: Kind) -> int:
	var sum: int = 90 + as_kind
	for byte: int in bytes:
		sum = (sum * 31 + byte + 7) % 251
	return sum
