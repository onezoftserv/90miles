## ADDED Requirements

### Requirement: A heart beats as life runs out
For the body whose meters the HUD shows, `heart_id` SHALL be heard at breaths of the red edge (every `brink_breath_s`, in the listener's own time), over the bank's level by the number given here. The same with "Reducir destellos".
- While something goes on taking Salud, so fast that at that pace nothing would be left within `heart_left_s`: every `heart_far_breaths` breaths at `heart_far_db` while Salud is over `brink_at`, and at every breath from there down, from the first to the second number of `heart_db` the less is left. What a blow takes SHALL NOT count for the pace.
- While Salud is at `brink_at` or under and nothing takes the rest that fast: `heart_rest_beats` beats at `heart_rest_db`, the first at least `heart_rest_after_s` after it came down there, and then none until it was over `heart_rearm_above` and came down again.
- None within `heart_after_s` of a cue of the drain itself, of the moment Salud comes down to `brink_at`, or of a sound in `heart_waits_for`. None from a body that is down, on its last stand or dead. How a body is when it is first shown SHALL NOT be news.
- While the heart is heard, `hurt_drain` SHALL NOT be heard as a cue of its own.

This and all the sounds below SHALL write nothing to the session, add no synced property or RPC, and draw none of the game's random numbers.

#### Scenario: Solo, dying of thirst
- **GIVEN** one offline player with no water left in them and 45 Salud
- **WHEN** it falls to nothing
- **THEN** 6 to 12 beats are heard, none within `heart_after_s` of `health_low`, each at least as loud as the last from 25 down, and none after they fall

#### Scenario: Solo, a drink in time
- **GIVEN** one offline player at 17 Salud whose heart is heard
- **WHEN** they drink
- **THEN** a second later the heart is no longer heard, though the edges stay red

#### Scenario: Solo, hurt and safe
- **GIVEN** one offline player whom a shark leaves at 20 Salud
- **WHEN** ten minutes pass with nothing else taking it
- **THEN** three soft beats are heard in the first seconds and none after

#### Scenario: Solo, an empty stomach
- **GIVEN** one offline player at 24 Salud with nothing to eat
- **WHEN** a minute of hunger takes 12 of it
- **THEN** no beat is heard for the hunger, which leaves them another minute

#### Scenario: A host and a guest
- **GIVEN** a guest dying of thirst and a host who is well
- **THEN** the guest hears the heart and the host does not

#### Scenario: Whoever watches
- **GIVEN** a dead player who watches a teammate
- **WHEN** the teammate's life runs out
- **THEN** the dead player hears that heart

### Requirement: The three newest places answer
Each choice of `la_que_no_salio` SHALL be heard as `take_apart`, each of `la_maleta` as `chest_open`, and the flares and the camping kit of `la_capsula` as `find_box`, as "A set piece answers" says. The letters of `la_capsula` SHALL name no sound, for the Ánimo they give is heard already.

#### Scenario: Solo, the suitcase
- **GIVEN** one offline player at the suitcase
- **WHEN** they take the suero
- **THEN** `chest_open` is heard once, from the suitcase, and nothing else for it

#### Scenario: Solo, the letters
- **GIVEN** one offline player at the capsule, low in Ánimo
- **WHEN** they read the letters
- **THEN** `morale_up` is heard, once, and no sound of the capsule

#### Scenario: A guest chooses
- **GIVEN** a host and a guest beside the suitcase
- **WHEN** the guest chooses
- **THEN** both hear it open, once

### Requirement: A boat tied, mended or lost is told apart from a net cut
As a route's carrier is freed, each peer SHALL hear from it, once: `carrier_tied_id` when it is one tied down against the hurricane (`storm_tie`), `repair_step_id` when its care is a repair, and `carrier_freed_id` otherwise. When the hurricane takes a carrier that was not tied, each peer SHALL hear `washed_off_id` from where it was, `carrier_lost_after_s` later. One that leaves with its riders or by itself SHALL NOT be heard as lost. What a peer is told of a carrier in its first `care_settle_s` there SHALL be silent.

#### Scenario: Solo, the knot holds
- **GIVEN** one offline player on the storm key
- **WHEN** they tie the family's boat down
- **THEN** `rope_tight` is heard, and `net_cut` is not

#### Scenario: Solo, the boat is lost
- **GIVEN** one offline player who left the boat loose
- **WHEN** the hurricane comes in
- **THEN** `washed_off` is heard from the shore it was on

#### Scenario: Solo, the turtle and the skiff
- **GIVEN** one offline player who cuts the turtle's net, and later bails out the skiff
- **THEN** `net_cut` is heard for the first and `care_done` for the second

#### Scenario: Back to no boat
- **GIVEN** a guest who dropped after the storm took the boat
- **WHEN** they come back
- **THEN** they hear nothing of it

### Requirement: Under a roof the rain is further away
While the ears of a peer's player are on an island under a roof or inside a house, where the rain is drawn thinner too, the rain bed SHALL be at `rain_indoors` and the wind at `wind_indoors` of the level the weather asks for. The loops' own fades SHALL carry the change. A pit SHALL NOT count, nor SHALL anything on a crossing. Thunder SHALL be heard whole.

#### Scenario: Solo, in and out of the hut
- **GIVEN** one offline player out in a squall
- **WHEN** they go into the hut and come out again
- **THEN** the rain and the wind sink, not to nothing, and come back whole, slowly both times

#### Scenario: Solo, on the raft
- **GIVEN** one offline player on a crossing in a squall
- **THEN** the rain is as loud as before, wherever they stand

#### Scenario: Two in the rain
- **GIVEN** a guest under a roof and a host three tiles away in the open
- **THEN** the rain is further away for the guest alone
- **AND** a dead player who watches the guest hears it as the guest does

## MODIFIED Requirements

### Requirement: Ánimo is heard
For the body whose meters the HUD shows, Ánimo falling at once by the hit margin, or falling into a lower Ánimo tier, SHALL play `morale_down` once; Ánimo jumping up SHALL play `morale_up`, unless another meter jumped in the same frame, which plays `use_done` alone, or another sound tells that gain ("What another sound tells is not told again"), and then neither plays. Ánimo that climbs into a better tier with no jump SHALL play `morale_up` once, if the last jump or climb heard was at least `animo_up_gap_s` ago in the listener's own time and the body is neither down, on its last stand nor dead. The first tier seen of a body SHALL only set where it starts.

#### Scenario: Solo, a slow fall into the low tier
- **GIVEN** one offline player at 50.5 Ánimo
- **WHEN** it drifts down to 49 in small steps
- **THEN** `morale_down` plays once, as the tier changes

#### Scenario: Solo, a joke lifts them
- **WHEN** Ánimo rises by 10 at once and nothing else moves
- **THEN** `morale_up` plays, and `use_done` does not

#### Scenario: Solo, a night beside a fire
- **GIVEN** one offline player sunk in the lowest tier at night
- **WHEN** they sit by a fire until Ánimo has climbed out of it
- **THEN** `morale_up` plays once

#### Scenario: Solo, over the line and back
- **GIVEN** one offline player whose Ánimo has just climbed into a better tier
- **WHEN** it falls back and climbs again within the minute
- **THEN** `morale_up` is not heard a second time

### Requirement: A loss that goes on is not an alarm clock
While health keeps draining, `hurt_drain` SHALL be heard as it starts and then no oftener than every `drain_sound_gap_s`, in the listener's own time, and not at all while the same sound beats as the heart ("A heart beats as life runs out"). The glow on the bar follows the drain as before.

#### Scenario: Solo, an open wound
- **GIVEN** one offline player who loses a little health every second
- **WHEN** 20 seconds pass
- **THEN** `hurt_drain` is heard at most twice

### Requirement: Day birds and rain
Each peer SHALL play a day birds bed while its player is on an island and the weather is not a squall: at the bank's day level by day, at its edge level at dawn and dusk, and not at night. It SHALL play a rain bed at the bank's rain level in every squall, on an island and at sea; on an island a roof keeps part of it out ("Under a roof the rain is further away").

#### Scenario: Day to night
- **GIVEN** a solo player on an island by day in calm weather
- **WHEN** the night falls
- **THEN** the birds bed goes from its day level to 0 and the night bed comes up

#### Scenario: A squall
- **GIVEN** the same player
- **WHEN** a squall blows
- **THEN** the rain bed is at its level and the birds bed is at 0

### Requirement: Ambience follows place, time and weather
- The `sea` loop SHALL play while a run is on screen, louder while the player rides a crossing.
- The `wind` loop SHALL play while the player rides a crossing and while a squall blows, louder in a squall, and softer under a roof ashore ("Under a roof the rain is further away").
- The `night` loop SHALL play during the night phase while the player is on an island.

#### Scenario: Solo night
- **GIVEN** a solo run, offline, on the first island
- **WHEN** the day phase turns to night
- **THEN** the `night` loop rises from silence and the `sea` loop keeps playing

#### Scenario: Solo crossing
- **GIVEN** a solo player on the first island by day
- **WHEN** they launch the raft and ride the crossing
- **THEN** the `sea` loop grows louder and the `wind` loop rises

### Requirement: Placed world cues
Each peer SHALL play the world's creature, combat, boss, sighting and raft cues from the state it already holds, placed by distance and side from its own player: at the bank level within the tuning's near distance, fading to its far level at the hearing distance, and not at all beyond. The first state seen of anything only seeds. Every swing is heard, and every death puff of an animal; the puff of a thing that came apart plays `take_apart`, or `washed_off` while the hurricane blows, and never the animals' sound; a creature that vanished beside a puff plays its death sound. A swing or puff freed before its cue runs is passed over, with nothing heard and nothing logged. A boss's sting and its roar are heard as "A boss comes in once" says. A sighting's carrier plays its route's call as it shows, and each feeding; as it is freed, or lost to the hurricane, it is heard as "A boat tied, mended or lost is told apart from a net cut" says. A raft stove plays as it is lit.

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

### Requirement: A no to lying down is heard
A player whose press to rest or to deal the dominoes is answered with one of `no_rest_notes` SHALL hear `no_rest_id`, each time. The note that nobody sleeps at sea SHALL be one of them. A note that tells how a rest ended SHALL NOT be heard as a no, nor one told to a player who is still lying down.

#### Scenario: Solo, twice at the wrong hour
- **GIVEN** one offline player at an hour that is neither night nor siesta
- **WHEN** they ask to lie down, twice
- **THEN** `refuse` is heard twice

#### Scenario: Solo, what gets a sleeper up
- **GIVEN** one offline player asleep
- **WHEN** thirst or the hurricane wakes them, with the same line that would deny them a rest
- **THEN** `refuse` is not heard

#### Scenario: Solo, on a crossing
- **GIVEN** one offline player on the raft at sea
- **WHEN** they press the rest key
- **THEN** `refuse` is heard with the line that says why
