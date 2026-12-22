class_name SetPieceProp
extends Sprite2D
## el-cofre-del-capitan (art-pass "The captain's chest"): how a set piece that is a thing of its own, not
## a building's insides (SetPieceLook) nor people (SetPiecePeople), shows on its site's cell. The sheet
## holds one frame a state: the first while the piece is open, then one for each choice, in the order of
## `choices`. Drawing only.

## The choice ids, in the order of the sheet's frames after the first.
@export var choices: Array[StringName] = []


## Every peer: nothing of the island is drawn over a thing of its own.
func bind(_over: Node2D) -> void:
	pass


## Every peer: the piece's state is `now` (empty while it is open, else the choice that closed it).
func show_state(now: StringName) -> void:
	frame = clampi(choices.find(now) + 1, 0, hframes - 1)
