class_name BottleWreckLook
extends Node2D
## botella-al-mar: the mark of the bottle's wreck on its island: a pole planted in the sand with a
## rag tied to it and a few ribs of a boat beside it (drawing only, on every peer; its own frame,
## art-objetos). What lies there is laid by the host as ordinary pick-ups and a heavy find.

const ART: SpriteFrames = preload("res://assets/art/structures/bottle_wreck_frames.tres")
const ART_FOOT_PX: float = 5.0
const LOOK: StringName = &"marker"


func _draw() -> void:
	PropLook.draw(self, ART, LOOK, ART_FOOT_PX)
