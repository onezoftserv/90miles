class_name HablaVoice
extends RefCounted
## la-habladera: who is talking: the bank sound of their instrument (a take a vowel) and how high they play it.
## People and companions carry theirs on their NpcData, soldiers and patrol boats on their CreatureData, the
## players by their place in the party (HabladeraTuning).

var id: StringName = &""
var pitch: float = 1.0


func _init(of_id: StringName = &"", of_pitch: float = 1.0) -> void:
	id = of_id
	pitch = of_pitch


## False for somebody who does not talk: nothing is heard.
func talks() -> bool:
	return not id.is_empty()


## The voice of whoever stands as `speaker`, on this peer; one that does not talk for anybody without one.
static func of(speaker: Node) -> HablaVoice:
	if speaker is PlayerBody:
		return of_player((speaker as PlayerBody).look_slot)
	if speaker is Creature:
		var data: CreatureData = (speaker as Creature).data
		return HablaVoice.new(data.talk_sound_id, data.talk_pitch) if data != null else HablaVoice.new()
	if speaker is BalseroMate:
		# One of a group: the group's own instrument, a little off the one who talks.
		var own: HablaVoice = of(speaker.get_parent())
		own.pitch *= HabladeraTuning.standard().mate_pitch(speaker.get_index())
		return own
	if speaker is CangrejoLook:
		# los-pasos-ajenos: the same person out of a much smaller throat.
		var small: HablaVoice = of_player((speaker as CangrejoLook).look_slot)
		small.pitch *= HabladeraTuning.standard().crab_pitch
		return small
	if speaker is CompanionBody:
		return of_npc((speaker as CompanionBody).data)
	if speaker is NpcBody:
		return of_npc((speaker as NpcBody).data)
	return HablaVoice.new()


static func of_npc(npc: NpcData) -> HablaVoice:
	return HablaVoice.new(npc.talk_sound_id, npc.talk_pitch) if npc != null else HablaVoice.new()


static func of_player(slot: int) -> HablaVoice:
	var tuning := HabladeraTuning.standard()
	return HablaVoice.new(tuning.player_sound(slot), tuning.player_pitch(slot))


## Plays `note` on this peer's own panel: not placed, since the panel is right here.
func say(note: Habladera.Syllable) -> void:
	if note != null and talks():
		AudioManager.play_sfx_at(id, note.volume_db, 0.0, pitch * note.pitch, note.vowel)
