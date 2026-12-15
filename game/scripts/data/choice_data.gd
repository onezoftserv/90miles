class_name ChoiceData
extends DataPart
## One player choice, shared by quest steps (npcs), dialogue states (dialogue) and set pieces
## (set_pieces). Its id is local to its container. No references of its own: its conditions and
## effects carry theirs. Sources: npcs-dialogue 'Dialogue UI', ISLANDS 'What happens'.

## Unique inside its container (quest step, dialogue state or set piece).
@export var id: StringName = &""
## Spanish button text.
@export var label_es: String = ""
## English button text.
@export var label_en: String = ""
## The choice is shown only when all hold.
@export var conditions: Array[ConditionData] = []
## Applied when picked (time costs are PASS_TIME effects).
@export var effects: Array[EffectData] = []
## Dialogue state to show next; empty means close.
@export var next_state: StringName = &""
## Resolves the set piece or step.
@export var ends_interaction: bool = true

@export_group("Set piece")
## la-balsa-en-la-sala (content-data "Set-piece choices as data"): read when the choice is asked at
## a set piece, with the players within the piece's `party_radius_tiles` of the one asking as the
## party: while one fails the row shows dimmed and is refused with `refusal_*`. (`conditions` still
## hide a row, as in a talk.)
@export var needs: Array[ConditionData] = []
## The line the one asking reads when `needs` refuse the choice.
@export_multiline var refusal_es: String = ""
@export_multiline var refusal_en: String = ""
## The line every player on the island reads when the choice is taken at a set piece.
@export_multiline var outcome_es: String = ""
@export_multiline var outcome_en: String = ""
