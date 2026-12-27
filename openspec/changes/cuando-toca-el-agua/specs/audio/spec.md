## ADDED Requirements

### Requirement: A fall is heard as the body reaches the water
- The splash of a player who falls into the water SHALL be heard by each peer as its own drawing of that player goes through the water, and not as the fall begins. When no such drawing comes, it SHALL be heard `splash_late_s` after the fall began, which SHALL be longer than the longest drawn fall. Each fall SHALL be heard once.
- Whoever is aboard again before they reached the water SHALL make no splash.
- Off a crossing, `fall_in` SHALL be heard for whoever goes off a cliff into the sea, a teammate's softer. Whoever steps in off a rock, a dock or the sand makes none, and nothing SHALL splash for a fall that puts a player down or kills them.
- Whoever goes over an edge with the dive held SHALL be heard to splash as anybody else, once, and no `dive_under` with it. One who steps in off a rock with it held is heard to dive.

#### Scenario: Solo, off the raft
- **GIVEN** one offline player on a raft
- **WHEN** they are thrown into the water
- **THEN** nothing is heard while they are in the air, and one `fall_in` in the frame in which they are seen to go through the water

#### Scenario: Solo, off a cliff
- **GIVEN** one offline player who runs over the edge of a cliff
- **WHEN** they fall into the sea
- **THEN** one `fall_in` is heard as they reach it, and none when they walk into it from a rock or from the sand

#### Scenario: Solo, over the edge with crouch held
- **GIVEN** one offline player with breath to dive who crouches at the edge of a cliff
- **WHEN** they go over it into the sea with crouch held
- **THEN** one `fall_in` is heard as they are seen to reach the water, and no `dive_under`

#### Scenario: Solo, a fall that is not drawn
- **GIVEN** one offline player whose figure shows no fall
- **WHEN** they go into the water
- **THEN** one `fall_in` is heard 0.6 s later

#### Scenario: Two aboard
- **GIVEN** a host and a guest on one raft
- **WHEN** the guest falls in
- **THEN** each of the two hears one splash, as their own screen shows it, the host a softer one

### Requirement: Wading is walked
Whoever is drawn on their feet in the water SHALL be heard to walk in it: `step_wading_sound_id` for each stride of a walker, one foot and then the other, for this peer's own player and, softer, for a teammate near. One who stands still there SHALL make no step and no stroke. Strokes SHALL be heard only from whoever is drawn swimming, or has no figure. What a patrol, a creature or a guard hears SHALL be the movement's noise as before, whatever is drawn.

#### Scenario: Solo, along the beach
- **GIVEN** one offline player with the water to their knees
- **WHEN** they walk ten tiles along the shore
- **THEN** wet steps are heard, one for each stride, and no stroke

#### Scenario: Solo, out of their depth
- **GIVEN** that player
- **WHEN** they go on until they swim
- **THEN** strokes are heard and no step

#### Scenario: A friend by the shore
- **GIVEN** a guest on the beach and the host in the shallows beside them
- **WHEN** the host walks along the shore
- **THEN** the guest hears the host's wet steps, softer than the host does

### Requirement: What is slapped down or thrown is heard to land when it is seen to
- While a game of dominoes is drawn near this peer's player, its voice SHALL be heard once for each tile that is slapped down, as it is, and not between them. The washing of the tiles SHALL make no sound.
- The thump inside `flare_throw` SHALL begin within 0.05 s of the end of the flare's drawn flight (`FlareLook.FLIGHT_S`).
- A thing thrown over the side of a vessel, and one that had no room in a bag there, SHALL be heard with `drop_plop` as its drawn flight ends (`AdriftPoint.FLY_S`), from where it floats, a teammate's softer. Two of one player's that land together SHALL be one plop. What is taken before it lands SHALL not be heard.

#### Scenario: Solo, a hand of dominoes
- **GIVEN** one offline player at the table with a companion
- **WHEN** they play a whole line and wash the tiles
- **THEN** `ficha_domino` is heard as many times as a tile is slapped down, each time in that frame

#### Scenario: Solo, a rope over the side
- **GIVEN** one offline player on a raft
- **WHEN** they throw a rope over
- **THEN** one `drop_plop` is heard as it falls into the water, from the side it floats on

#### Scenario: Caught in the air
- **GIVEN** something of a rider's on its way over the side
- **WHEN** it is taken before it lands
- **THEN** no plop is heard

## MODIFIED Requirements

### Requirement: Creature voices are data
A creature's sounds SHALL be fields of its `CreatureData` ("Sounds" group): a hurt sound played as its synced hit count grows, a windup sound played as its synced windup starts, a death sound played where it died, and a map from its brain's state names to the sound played as it turns to that state. An animal that only stands for a shark's pass on a crossing SHALL play none of its windup, state and bite sounds, for the pass has them ("Fins, mats and the current are heard"); its hurt and its death are heard. Every id SHALL be a one-shot of the standard sound bank and every state name one of its brain's. A struck creature whose data names no hurt sound plays the tuning's default hit.

#### Scenario: The moray rises
- **GIVEN** a solo run with a moray 4 tiles east of the player, already seen once
- **WHEN** its synced state turns to `RISE`
- **THEN** `moray_rise` is played once, from the right, at its bank level

#### Scenario: A crab winds up and is struck
- **GIVEN** a land crab beside the player, already seen once
- **WHEN** its windup starts and grows, and later its hit count grows by one
- **THEN** `crab_click` is played once and `hit_shell` once

#### Scenario: Solo, the shark of a pass is speared
- **GIVEN** one offline player on a raft and a shark in the middle of its pass
- **WHEN** they hit it
- **THEN** its hurt is heard

### Requirement: Places are heard
A set piece, a standing POI and the dominoes table MAY name a voice in their data (`PlaceVoice`): a sound of the bank, the phases it is heard in and its level. A loop SHALL be heard all the while, louder the nearer and from its side, within the placed cues' hearing; a one-shot SHALL come back after a gap drawn between the voice's least and most by each peer's own dice, never the simulation's. A set piece speaks while it is open, or for good when its voice says so; the table, while a game is on: tile by tile where the game is drawn ("What is slapped down or thrown is heard to land when it is seen to"), and by its gaps where it is not. The queue at the well murmurs, the wedding plays, the buoy rings its bell, the dominoes clack. Nothing of the game hears them: they are no noise on the host's bus. One offline player hears them the same. A voice whose sound the bank does not have, or whose gap does not rise from above 0, SHALL be a content error.

#### Scenario: Solo walks up to the queue
- **GIVEN** one offline player four tiles from the queue at the well
- **WHEN** they listen, walk out of earshot, come back, and the queue comes apart
- **THEN** the murmur is full, silent, heard again, and silent for good

#### Scenario: The bell
- **GIVEN** a voice with a gap of 2 to 3 seconds, to the east
- **WHEN** 20 seconds pass
- **THEN** it is heard 6 to 10 times, always from the right, and the game's dice have not moved

### Requirement: People and places are heard
Each peer SHALL play, from the state it already holds: the swell's call once as it is called, panned toward its side, and its crash once as it lands, with a splash if this peer's player was swept, as they are seen to reach the water ("A fall is heard as the body reaches the water"), and none when their vessel comes apart under it ("Riders are heard"); a boatman's motor once as it catches; a bell for each flower and for the cross laid at a rite point; a crackle as the scrub starts to smoulder and a louder one as it flares; a creature's voice as its voice count grows; and, on the peer that asked, a coin clink for a trade taken or given and the refuse sound for any other answer. What a person says over their head is heard as "People talk with an instrument" says. The first state seen of anything only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: A swell from the east
- **GIVEN** one player riding a raft with a swell from the east at 20 s
- **WHEN** the crossing runs past 20 s
- **THEN** `swell_call` is played once from the right, then `swell_crash` once

#### Scenario: Solo, swept off
- **GIVEN** one offline player who holds on to nothing
- **WHEN** the swell lands
- **THEN** `swell_crash` is heard at once, `big_splash` as they reach the water, once, and no `fall_in`

#### Scenario: A trade
- **GIVEN** a solo player at a trade panel
- **WHEN** the trade is taken, then given, then refused as short
- **THEN** `trade_done`, `trade_done` and `refuse` are played, unplaced

#### Scenario: Far off or silent
- **GIVEN** the drowned man, who does not talk, beside the player, and Eusebio beyond the hearing distance
- **WHEN** both calls are shown
- **THEN** nothing is played

### Requirement: The tide is heard
Each peer SHALL play, from the island's tide it already holds:
- `tide_flood` once as the water of the day's tide is seen to start over the ground, `TideCreep.TURN_S` before the turn, and `tide_ebb` once as the tide goes out, at its turn, both placed at the tidal ground (band, cave chamber, mangrove rim, tide pools) nearest its player and not at all beyond hearing.
- `tide_surge` in the place of `tide_flood` when it is the king tide that comes, placed at its nearest flooded cell, and `tide_ebb` as it goes out; and `tide_surge` for each step of the last tide on the final bar as that step starts to come, unplaced, the last one `tide_last_db` louder.
- At a turn or a step that was told so, neither of the two again; a step of the last tide still breaks its own soft wave as it arrives ("Telling the last tide"). One that could not be foreseen, or that was on its way already when this peer first saw the tide, SHALL be heard at the turn itself.
- Nothing for the day's tide while the king tide is in, nor in the frame in which it comes or goes.
- `big_splash` once if its player stands in the cave's chamber as the tide comes in, at the turn; and `tide_surge` once for each rise of the hurricane's surge, unplaced, and `tide_ebb` once when it falls to nothing.

Whoever had left the island hears none of its tides, however long that island goes on, and whoever watches a teammate hears those of the island that teammate is on. The step that carries a loose raft off with its riders is heard by them. A tide first seen (a new island) only seeds. Every id SHALL be a one-shot of the standard sound bank, and `tide_surge` SHALL be told from `tide_flood` by a tone of its own.

#### Scenario: The tide turns
- **GIVEN** one player offline standing near the sandbar's band at low tide
- **WHEN** the clock passes the next turn, then the one after
- **THEN** `tide_flood` is played once from the band, six seconds before the turn, then `tide_ebb` once, at its own

#### Scenario: Solo, the bar left behind
- **GIVEN** one offline player who has put out from the final bar with a step of its last tide still to come
- **WHEN** that step comes while they are at sea
- **THEN** no `tide_surge` is heard

#### Scenario: Solo, the king tide
- **GIVEN** one offline player on the sandbar on a run with a king tide, the day's flood due with it
- **WHEN** the clock passes that turn
- **THEN** `tide_surge` is played once, six seconds before it, and no `tide_flood`

#### Scenario: Caught in the chamber
- **GIVEN** a solo player standing in the cave's chamber at low tide
- **WHEN** the tide comes in
- **THEN** `tide_flood` is played as it starts to come, and `big_splash` at the turn

#### Scenario: The last tide
- **GIVEN** a solo player on the final bar
- **WHEN** the last tide takes its first step, then its last
- **THEN** `tide_surge` is played once at its bank level, then once `tide_last_db` louder, each as the water starts and not again as it arrives

#### Scenario: Far inland
- **GIVEN** a solo player beyond the hearing distance of every tidal cell
- **WHEN** the tide turns
- **THEN** nothing is played

### Requirement: Riders are heard
Going into the water, climbing back aboard, being tied down and being let loose SHALL be heard for every rider from where they are, a teammate's softer than the player's own, the splash as they reach the water ("A fall is heard as the body reaches the water"). A rider the vessel's own crash or a swell already splashed SHALL not splash again, nor one who was falling as the vessel came apart, whatever threw them.

#### Scenario: Solo, off the edge
- **GIVEN** one offline player who walks off the raft
- **WHEN** they fall in and climb back
- **THEN** a belly flop is heard, and then somebody dripping on the planks

#### Scenario: Solo, the swell that breaks the raft
- **GIVEN** one offline player who holds on to nothing, on a raft with less left than a swell takes
- **WHEN** the swell lands
- **THEN** one `swell_crash` and one `raft_break` are heard, and neither `big_splash` nor `fall_in`

### Requirement: Fins, mats and the current are heard
Each peer SHALL hear, once each and from where it is: a fin as it comes up (the tiger's with her own sting), its lunge as the shark of the pass is drawn to rush, or its leaving when a rider shooed it; its jaws (`bite_id`) as they are seen to shut on somebody in the water, or at once when that bite is a death with no time on the ground before it, since the end of a run is the end of its sounds; the lookout's whistle for each thing they call early; a mat of sargassum that catches the vessel; and the current as it starts to push the vessel past its warning. A bite on the hull SHALL have the hull's sound and no jaws. Where no pass is drawn the lunge SHALL come just before the pass lands. A shark that was killed, or that finds nobody and no hull to bite, SHALL not be heard to lunge. The tiger, when the small shark that stands for her is killed before the strike, SHALL be heard to leave as one that was shooed.

#### Scenario: Solo, shooed
- **GIVEN** one offline player and a fin beside their raft
- **WHEN** they shoo it before it strikes
- **THEN** it was heard coming up and leaving, and no lunge

#### Scenario: Solo, one shark
- **GIVEN** one offline player on a raft
- **WHEN** a shark comes, circles and bites the hull
- **THEN** one `fin_rise`, one `shark_lunge` and the hull's blow are heard, and no `jaws_snap`

#### Scenario: Solo, the last bite
- **GIVEN** one offline player who bleeds in the water with less health than a bite takes
- **WHEN** a shark bites them and the run ends
- **THEN** one `jaws_snap` is heard, though the HUD goes with the run before the jaws are drawn shut

#### Scenario: Solo, killed in its pass
- **GIVEN** one offline player and a shark that circles their raft
- **WHEN** they kill it before it strikes
- **THEN** it is heard to die, once, and neither to lunge nor to bite

#### Scenario: Solo, the tiger's small shark
- **GIVEN** one offline player on the crossing on which the tiger comes after the raft
- **WHEN** they kill the shark of her pass before it strikes
- **THEN** her sting and one `shark_off` are heard, and neither a lunge nor jaws

#### Scenario: A guest in the water
- **GIVEN** a host on the raft and a guest who bleeds in the water beside it
- **WHEN** a shark bites the guest
- **THEN** each of the two hears one `fin_rise`, one `shark_lunge` and one `jaws_snap`

### Requirement: Every animal has a voice of its own
No creature SHALL play `compass_rattle`, and none that moves near a player SHALL be mute. A strike that a brain does in one tick SHALL be heard from the state it leaves the creature in, but for a shark's: its rush (`lunge_id`) SHALL be heard as it is drawn, and its jaws (`bite_sound_id`) as they are drawn to shut, or `bite_late_s` after its strike when none are seen to. A thief listed in `robbers` SHALL be heard with its own sound in place of `robbed`. A bird colony at rest SHALL be heard by day from where it stands.

#### Scenario: Solo, the shark
- **GIVEN** one offline player with a reef shark circling
- **WHEN** its fin rises, it rushes and it bites
- **THEN** `fin_rise`, `shark_lunge` and `jaws_snap` are heard, once each and in that order

### Requirement: What has no room at sea is heard falling in
When something that did not fit in a rider's bag goes over the side, `drop_plop` SHALL be heard once as it lands in the water, from where it floats, a teammate's softer. Things of one rider's that land together SHALL be one plop. What a rider held as they fell in SHALL be one plop, `plop_after_s` after the fall and never before the splash it made, and what they threw over one as it lands. What floats already when a peer first sees the crossing SHALL NOT be heard. While a fish just landed on the stern line floats astern for lack of room, its line SHALL say so (`landed_over`) and not that it is aboard.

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

### Requirement: A friend who swims is heard
While a teammate swims near this peer's player, the water's stroke SHALL be heard from them every `swim_stride_tiles` of their way, as they are drawn, `swim_db` under `friend_db`: about as loud as their steps. One who is drawn on their feet in the shallows SHALL be heard to wade in its place ("Wading is walked"). One who floats, dives, falls through the air, is dragged, down, dead or away SHALL NOT be heard to swim.

#### Scenario: Solo, nobody else in the water
- **GIVEN** one offline player who swims
- **WHEN** they cross a bay
- **THEN** only their own strokes are heard, as before

#### Scenario: A friend crosses beside
- **GIVEN** two players in the water
- **WHEN** one swims past the other
- **THEN** the other hears a stroke about every 1.2 tiles, and none while they float
