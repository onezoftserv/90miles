class_name SetPieceProp
extends Sprite2D
## el-cofre-del-capitan (art-pass "The captain's chest"): how a set piece that is a thing of its own, not
## a building's insides (SetPieceLook) nor people (SetPiecePeople), shows on its site's cell. The sheet
## holds one frame a state: the first while the piece is open, then one for each choice, in the order of
## `choices`. Drawing only.

## The choice ids, in the order of the sheet's frames after the first.
@export var choices: Array[StringName] = []
## la-tierra-viva: where a rag is knotted (the pole's middle), in each frame's own px from its top left; one for
## every frame when it never moves, none for a thing that flies no rag.
@export var rags: PackedVector2Array = PackedVector2Array()
@export var rag_sheet: Texture2D

var rag: RagLook = null


func _ready() -> void:
	if not rags.is_empty():
		rag = RagLook.tie(self, _knot(), rag_sheet)


## Every peer: nothing of the island is drawn over a thing of its own.
func bind(_over: Node2D) -> void:
	pass


## Every peer: the piece's state is `now` (empty while it is open, else the choice that closed it).
func show_state(now: StringName) -> void:
	frame = clampi(choices.find(now) + 1, 0, hframes - 1)
	if rag != null:
		rag.position = _knot()


func _knot() -> Vector2:
	return get_rect().position + rags[mini(frame, rags.size() - 1)]
