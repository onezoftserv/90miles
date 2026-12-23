## ADDED Requirements

### Requirement: A call waits for the picture
While the shell's fade covers the picture, the voice of whoever calls out SHALL wait, as the window with their words does, and SHALL start as the fade ends, or `call_cover_wait_s` after the call if it does not. That number SHALL be the window's own. A call over a clear picture and a line over somebody's head SHALL be heard at once. This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, a neighbour calls as one lands
- **GIVEN** one offline player whose screen is still black
- **WHEN** a neighbour calls out to them
- **THEN** nothing is heard until the picture comes, and then their voice, with their words

#### Scenario: Solo, a fade that stays
- **GIVEN** one offline player under a fade that does not end
- **WHEN** somebody calls out
- **THEN** they are heard `call_cover_wait_s` later

### Requirement: A boss comes in once
- `boss_sting` SHALL be heard as a boss's bar shows for this peer's player, and again for that boss only after its bar has been away for more than `boss_again_s`.
- `boss_rage` SHALL be heard only from a boss whose bar has a line for its fury, once, as it turns furious while its bar is up, and not before the blow that did it is seen to land. A boss met furious already SHALL NOT be heard to turn.

#### Scenario: Solo, along the edge of its ground
- **GIVEN** one offline player who has met the tiger
- **WHEN** they walk out of its reach and back in, four times in half a minute
- **THEN** `boss_sting` was heard once

#### Scenario: Solo, the old crocodile
- **GIVEN** one offline player beside El Viejo
- **WHEN** his health falls under half
- **THEN** `boss_rage` is not heard

#### Scenario: A host and a guest
- **GIVEN** a guest near the tiger and a host far from it
- **WHEN** it comes in and later turns furious
- **THEN** the guest hears each once and the host neither

### Requirement: A weapon breaks on what it struck
`tool_break` SHALL wait until the blow this peer's player is striking is seen to land. With no blow on its way (a tool worn out at work, a guest told of it after the stroke) it SHALL be heard at once.

#### Scenario: Solo, the last use of a machete
- **GIVEN** one offline player with a machete on its last use
- **WHEN** they hit an animal with it
- **THEN** `tool_break` is heard once, as the blow lands, and not at the press

### Requirement: An animal studied, fed and asleep is heard
- While this peer's own player watches an animal for the libreta, `pencil_line` SHALL be heard softly `note_after_s` into the note and then every `note_every_s`, not in its last `note_end_s`, not while their hands are at work, and no more once the watching ends.
- When what this peer's player hands to an animal has left their bag, that animal's `fed_sound_id` SHALL be heard from it at its `fed_pitch`, by that player only. An animal that takes nothing SHALL NOT be heard to eat.
- A creature asleep whose data names an `asleep_sound_id` SHALL be heard `asleep_after_s` after it falls asleep and every `asleep_every_s` while it sleeps, at its `asleep_pitch`, by each peer near it. One already asleep when first seen SHALL first be heard `asleep_every_s` later.

#### Scenario: Solo, a crab under study
- **GIVEN** one offline player who stands still near a crab
- **WHEN** they watch it until its note is written
- **THEN** the pencil is heard three times and then `fresh_page`, once

#### Scenario: Solo, five crabs for the old crocodile
- **GIVEN** one offline player beside El Viejo
- **WHEN** they hand him five cooked crabs, one by one
- **THEN** a low `munch` is heard for each, then he snores every nine seconds, and no more once he wakes

#### Scenario: Solo, one that wants nothing
- **GIVEN** one offline player who has just driven El Viejo off
- **WHEN** they offer him a crab
- **THEN** no munch is heard

#### Scenario: A guest feeds him
- **GIVEN** a host and a guest, both near El Viejo
- **WHEN** the guest hands him a crab, and later he falls asleep
- **THEN** the guest alone hears the munch, and both hear him snore

### Requirement: The album waits for the remark
When a kind of animal is seen for the first time and the player says something of it, `album_new` SHALL be heard `animal_after_s` later, and that SHALL be longer than the longest of those remarks takes to its last note. With nothing said it SHALL be heard at once. Other kinds first seen meanwhile SHALL NOT be heard again, the libreta's page SHALL stay quiet as before, and whoever is down, dying or dead by then SHALL hear none.

#### Scenario: Solo, a first crab
- **GIVEN** one offline player who sees a crab for the first time
- **WHEN** they say so
- **THEN** their remark is heard at once and `album_new` after it, once

### Requirement: Florida is seen, and each shore has its side
- When the true lights come up on the last crossing, each peer aboard SHALL hear `look_out` once. A peer who joins with the lights already up SHALL NOT.
- `florida_lejos` and `neon_buzz` SHALL be heard from the side of the lane each shore is drawn over, seen from where the vessel is.

#### Scenario: Solo, after the false lights
- **GIVEN** one offline player on the last crossing who believes the false lights
- **WHEN** they paddle towards them
- **THEN** Florida, which was dead ahead, is heard from the other side

#### Scenario: Solo, any other crossing
- **GIVEN** one offline player on a crossing that is not the last
- **WHEN** they ride it to its end
- **THEN** neither `look_out` nor `florida_lejos` is heard from these lights

### Requirement: What has no room at sea is heard falling in
When something that did not fit in a rider's bag goes over the side, `drop_plop` SHALL be heard once from that rider, `plop_after_s` later, a teammate's softer. What a rider held as they fell in, and what they threw over, SHALL still be one plop each. What floats already when a peer first sees the crossing SHALL NOT be heard.

#### Scenario: Solo, a gift with a full bag
- **GIVEN** one offline player on the raft with no room in their bag
- **WHEN** they are given something
- **THEN** `drop_plop` is heard once, a moment later

#### Scenario: Two aboard
- **GIVEN** a host and a guest on one raft
- **WHEN** something of the guest's goes over the side
- **THEN** both hear one `drop_plop`, the host a softer one

### Requirement: A vessel nearly gone is heard
When what is left of the vessel this peer's player rides falls to `weak_share` of its whole, where its bar turns red, `hull_weary` SHALL be heard once, `weak_after_s` later, and again only after it was mended to more than `weak_rearm_share`. It SHALL NOT be heard for the blow that breaks the vessel, for one afloat again after a break, for one already so low when first seen, nor on a route with no hull. On a route with a board for each rider it SHALL be one's own board's.

#### Scenario: Solo, the last quarter
- **GIVEN** one offline player on a raft at 40 % of its planks
- **WHEN** a wave leaves it at 20 %
- **THEN** the blow is heard first and `hull_weary` after it, once, and not again at the next blow

#### Scenario: Solo, straight to pieces
- **GIVEN** one offline player on a raft at half of its planks
- **WHEN** one blow breaks it
- **THEN** `raft_break` is heard and `hull_weary` is not

### Requirement: One's own cut line is heard as its row says it
A guest SHALL hear `signal_gone` once when their own line is cut, one way or both, as the row on the screen shows it, and `signal_back` once when it has been good for `signal_good_s`. A line that comes and goes faster than that SHALL be one loss.

#### Scenario: Solo, no line at all
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Only the way to the host is cut
- **GIVEN** a guest who still hears from the host
- **WHEN** nothing they do gets there
- **THEN** `signal_gone` is heard once, and `signal_back` once when it does again

### Requirement: A friend who swims is heard
While a teammate swims near this peer's player, the water's stroke SHALL be heard from them every `swim_stride_tiles` of their way, as they are drawn, `swim_db` under their steps' level. One who floats, dives, is dragged, down, dead or away SHALL NOT be heard to swim.

#### Scenario: Solo, nobody else in the water
- **GIVEN** one offline player who swims
- **WHEN** they cross a bay
- **THEN** only their own strokes are heard, as before

#### Scenario: A friend crosses beside
- **GIVEN** two players in the water
- **WHEN** one swims past the other
- **THEN** the other hears a stroke about every 1.2 tiles, and none while they float
