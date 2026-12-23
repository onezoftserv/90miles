class_name RaftWare
extends Resource
## la-balsa-con-nombre: one thing Experiencia points buy for the raft once every boost is bought: a name painted
## on it, or something to fly from its pole. Bought once, kept for good. For fun: nothing in the run reads it.

@export var id: StringName = &""
## Experiencia points it costs.
@export var cost: int = 0
## As it is painted, article included ("La Ya Casi"). A name is the same in both languages; what flies has a name in each.
@export var name_es: String = ""
@export var name_en: String = ""
## What a name says, for whoever plays in English ("Almost There"). Empty for what flies.
@export var gloss_en: String = ""
## What is said of it on the raft's page.
@export var line_es: String = ""
@export var line_en: String = ""
## What flies: its frame in LaBalsa.FLAG_ART. Empty for a name.
@export var look: StringName = &""


func is_name() -> bool:
	return look.is_empty()
