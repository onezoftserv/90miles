class_name Sight
extends RefCounted
## lo-visto: one line of the "Lo visto" page: a cay of the journey as one of its variants, a way off, or
## (quien-es-quien) somebody a run may meet.

## What the profile counts it by, "%s" already filled in (a way off with two files has two).
var keys: PackedStringArray = PackedStringArray()
var name: String = ""
var about: String = ""
## A cay: the island numbers it may stand at. A way off and a person: empty.
var stops: PackedInt32Array = PackedInt32Array()
## A cay: its island or chain id, its variant (&"" the standard) and its family.
var isle: StringName = &""
var variant: StringName = &""
var family: int = -1
## quien-es-quien: a person's id; empty for a cay and a way off.
var npc: StringName = &""
## A way off: the cays that offer it, in the journey's order, and what to look for there, in its own words, for a
## player who has not used it. A person: the cays they may be on, and how to know them.
var from: Array[Sight] = []
## algo-que-querer: those of them where it stands in every run.
var always_from: Array[Sight] = []
var hint: String = ""
## quien-es-quien: a person: the first island number each cay of `from` may have them at.
var from_stops: PackedInt32Array = PackedInt32Array()


## Whether the way off is the raft's, which every cay offers and the player knows from the start.
var known_from_start: bool = false
