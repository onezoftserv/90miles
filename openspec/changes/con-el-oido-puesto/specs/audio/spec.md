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
- While this peer's own player watches an animal for the libreta, or the hurricane from shelter, `pencil_line` SHALL be heard softly `note_after_s` into the note and then every `note_every_s`, not in its last `note_end_s`, and no more once the watching ends. It SHALL NOT be heard while their hands are at work, at the button or at a bench, nor while they rest or play dominoes, though the note goes on.
- When what this peer's player hands to an animal has left their bag, that animal's `fed_sound_id` SHALL be heard from it at its `fed_pitch`, by that player only. An animal that takes nothing SHALL NOT be heard to eat, nor SHALL food that leaves the bag another way.
- A feral dog that took meat, out of a hand or off the ground, SHALL be heard with one `munch` as it stops to eat, by each peer near it, and so SHALL each dog that comes to lie at that meal.
- A creature asleep whose data names an `asleep_sound_id` SHALL be heard `asleep_after_s` after it falls asleep and every `asleep_every_s` while it sleeps, at its `asleep_pitch`, by each peer near it. One already asleep when first seen SHALL first be heard `asleep_every_s` later.

#### Scenario: Solo, a crab under study
- **GIVEN** one offline player who stands still near a crab
- **WHEN** they watch it until its note is written
- **THEN** the pencil is heard three times and then `fresh_page`, once

#### Scenario: Solo, at a bench beside a crab
- **GIVEN** one offline player whose rope is being made at a bench, near a crab
- **WHEN** the note on the crab gets on meanwhile
- **THEN** no pencil is heard until the rope is done

#### Scenario: Solo, the hurricane from under a roof
- **GIVEN** one offline player who stands still in shelter while the hurricane blows
- **WHEN** its note gets on
- **THEN** the pencil is heard, with no animal in sight

#### Scenario: One sleeps and a friend is up
- **GIVEN** a player asleep near a crab while a friend is still up
- **WHEN** the night goes on at its own pace
- **THEN** no pencil is heard from the one who sleeps

#### Scenario: Solo, five crabs for the old crocodile
- **GIVEN** one offline player beside El Viejo
- **WHEN** they hand him five cooked crabs, one by one
- **THEN** a low `munch` is heard for each, then he snores every nine seconds, and no more once he wakes

#### Scenario: Solo, one that wants nothing
- **GIVEN** one offline player who has just driven El Viejo off
- **WHEN** they offer him a crab, and then set it down at once
- **THEN** no munch is heard

#### Scenario: Solo, the pack takes the fish
- **GIVEN** one offline player at night with a raw fish in hand
- **WHEN** a feral dog darts in and takes it
- **THEN** `munch` is heard from that dog as it stops to eat

#### Scenario: A guest feeds him
- **GIVEN** a host and a guest, both near El Viejo
- **WHEN** the guest hands him a crab, and later he falls asleep
- **THEN** the guest alone hears the munch, and both hear him snore

### Requirement: The album waits for the remark
When a kind of animal is seen for the first time and the player says something of it, `album_new` SHALL be heard `animal_after_s` later, and that SHALL be longer than the longest of those remarks takes to its last note. With nothing said it SHALL be heard at once. Another kind first seen meanwhile SHALL be the same one chime, `animal_after_s` after the last of the remarks, the libreta's page SHALL stay quiet as before, and whoever is down, dying or dead by then SHALL hear none.

#### Scenario: Solo, a first crab
- **GIVEN** one offline player who sees a crab for the first time
- **WHEN** they say so
- **THEN** their remark is heard at once and `album_new` after it, once

#### Scenario: Solo, a warning cuts in
- **GIVEN** one offline player who is speaking of their first hutía
- **WHEN** they see their first feral dog a second later and warn of it
- **THEN** `album_new` is heard once, after the warning

### Requirement: Florida is seen, and each shore has its side
- When the true lights come up on the last crossing, each peer aboard SHALL hear `look_out` once on that crossing, also if the host's word sets their clock back. A peer who joins with the lights already up SHALL NOT.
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
When something that did not fit in a rider's bag goes over the side, `drop_plop` SHALL be heard once from that rider, `plop_after_s` later, a teammate's softer. Things that go over within `plop_after_s` of each other SHALL be one plop. What a rider held as they fell in, and what they threw over, SHALL still be one plop each. What floats already when a peer first sees the crossing SHALL NOT be heard. While a fish just landed on the stern line floats astern for lack of room, its line SHALL say so (`landed_over`) and not that it is aboard.

#### Scenario: Solo, a gift with a full bag
- **GIVEN** one offline player on the raft with no room in their bag
- **WHEN** they are given something
- **THEN** `drop_plop` is heard once, a moment later

#### Scenario: Solo, a fish with a full bag
- **GIVEN** one offline rider with a full bag who lands a fish on the stern line
- **WHEN** it goes over the side
- **THEN** the crossing's line says that it did not fit and floats astern, until it is taken out of the sea

#### Scenario: Two aboard
- **GIVEN** a host and a guest on one raft
- **WHEN** something of the guest's goes over the side
- **THEN** both hear one `drop_plop`, the host a softer one

### Requirement: A vessel nearly gone is heard
When what is left of the vessel this peer's player rides falls to `weak_share` of its whole, where its bar turns red, `hull_weary` SHALL be heard once, `weak_after_s` later, and again only after it was mended to more than `weak_rearm_share`. It SHALL NOT be heard for the blow that breaks the vessel, for one afloat again after a break, for one already so low when first seen, nor on a route with no hull. On a route with a board for each rider it SHALL be one's own board's. What carries the riders and is alive does not come apart: when its strength runs out it dives, and `big_splash` SHALL be heard in place of `raft_break` ("A living carrier dives").

#### Scenario: Solo, the last quarter
- **GIVEN** one offline player on a raft at 40 % of its planks
- **WHEN** a wave leaves it at 20 %
- **THEN** the blow is heard first and `hull_weary` after it, once, and not again at the next blow

#### Scenario: Solo, straight to pieces
- **GIVEN** one offline player on a raft at half of its planks
- **WHEN** one blow breaks it
- **THEN** `raft_break` is heard and `hull_weary` is not

#### Scenario: Solo, on La Vieja
- **GIVEN** one offline player on the turtle's back
- **WHEN** blow after blow leaves her with nothing
- **THEN** `hull_weary` is heard at her last quarter, and `big_splash` as she dives

### Requirement: One's own cut line is heard as its row says it
A guest SHALL hear `signal_gone` once when their own line is cut, one way or both, as the row on the screen shows it, and while the host's phone is away, when a window says it in place of the row. They SHALL hear `signal_back` once when the line has been good for `signal_good_s`. A line that comes and goes faster than that SHALL be one loss.

#### Scenario: Solo, no line at all
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Only the way to the host is cut
- **GIVEN** a guest who still hears from the host
- **WHEN** nothing they do gets there
- **THEN** `signal_gone` is heard once, and `signal_back` once when it does again

#### Scenario: The host takes a call
- **GIVEN** a guest in a run
- **WHEN** the host's phone goes to another app and comes back
- **THEN** `signal_gone` and then `signal_back` are heard, once each, with the window up and no row

### Requirement: A friend who swims is heard
While a teammate swims near this peer's player, the water's stroke SHALL be heard from them every `swim_stride_tiles` of their way, as they are drawn, `swim_db` under `friend_db`: about as loud as their steps. One who floats, dives, is dragged, down, dead or away SHALL NOT be heard to swim.

#### Scenario: Solo, nobody else in the water
- **GIVEN** one offline player who swims
- **WHEN** they cross a bay
- **THEN** only their own strokes are heard, as before

#### Scenario: A friend crosses beside
- **GIVEN** two players in the water
- **WHEN** one swims past the other
- **THEN** the other hears a stroke about every 1.2 tiles, and none while they float

## MODIFIED Requirements

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing is heard, and every death puff of an animal; the puff of a thing that came apart plays `take_apart`, or `washed_off` while the hurricane blows, and never the animals' sound; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting and its roar are heard as "A boss comes in once" says. A sighting's carrier plays its route's call as it shows, and a tended carrier plays the net cut and each feeding. A raft stove plays as it is lit.

#### Scenario: A kill
- **GIVEN** a reef shark 2 tiles from the player
- **WHEN** a swing kills it
- **THEN** `swing`, `creature_death` and `big_splash` are played, and no hit

#### Scenario: Far off
- **GIVEN** a reef shark beyond the hearing distance
- **WHEN** it strikes
- **THEN** nothing is played

#### Scenario: Gone before it was heard
- **GIVEN** a solo run
- **WHEN** a swing arc and a death puff are freed in the frame they appear
- **THEN** nothing is played and no error is logged

#### Scenario: Solo, a camp piece taken down
- **GIVEN** one offline player who takes down a rain catcher
- **WHEN** it comes apart
- **THEN** `take_apart` is heard and `creature_death` is not

### Requirement: What goes right is heard
- This peer SHALL hear, once each as it happens: a skill level and a recipe of its own player, a way off learned, what the guards kept, a favour done, a companion who joins and one who dies, a feat of the party, and `boss_won` in place of `feat_done` for the feats listed in `boss_feats`. An animal new to its album SHALL be heard as "The album waits for the remark" says. A page of the libreta SHALL sound only when no other news did in the last 0.8 s.
- A promise made and one kept SHALL have sounds of their own, and one kept SHALL be heard in place of `back_up`.

#### Scenario: Solo, El Tigre driven off
- **GIVEN** one offline player
- **WHEN** the party's feat `drive_off_el_tigre` is told
- **THEN** `boss_won` is heard once and `feat_done` is not
