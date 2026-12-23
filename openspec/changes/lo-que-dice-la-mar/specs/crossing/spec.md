## ADDED Requirements

### Requirement: A call its reader can obey
A call on the crossing HUD's line row, and what the cutter's pass says, SHALL ask only what its reader can do where they are and what helps them there. Where the reader is comes from the crossing itself, never from the route's name: on a shared deck, on a board of their own, in the water with their vessel still afloat, or in the water with nothing to climb on.
- A squall's near call SHALL tell a loose rider to tie down only on a shared vessel whose route a squall throws riders from; on a board, which has no rope, it says that it will knock them off and to climb right back on; on a vessel no squall throws riders from, that nobody goes in; in the water, what it says today. One that asks nothing of its reader SHALL be said once, for the line's time.
- The cutter's warning and its call SHALL name the rope only on a shared deck, where a rider tied down is not seen; on a board they say to paddle for the dark; in the water, to keep the head low, and once it has seen the vessel, to climb aboard and paddle for the dark; a rider whose own board is gone is told that it saw the others. No line of either cutter SHALL tell anybody to get down on the deck, which hides nobody.
- A fin, the boss's included, SHALL be called to a rider in the water without the order to shoo it: to climb aboard with a vessel beside them, and with none that it leaves alone who does not bleed and is not worn out.
- A swell SHALL NOT be called to a rider in the water, whom it does not sweep.
- A rider who goes in as their vessel breaks for good SHALL be told to swim, not to climb back up, with what they dropped if they dropped anything. A living carrier (the turtle) dives, and is not said to break.
Each peer reads its own row from what it already has; nothing more is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a board under a squall
- **GIVEN** exactly one offline player on a board whose squall hits at 20 s
- **WHEN** the near call comes
- **THEN** the row says it will knock them off and to climb right back on, names no rope, and following it puts them back on the board

#### Scenario: Solo on the fishing boat
- **GIVEN** one offline player aboard the fishing boat, whose route no squall throws riders from
- **WHEN** the near call comes
- **THEN** the row says it throws nobody in, for the line's time, and no longer

#### Scenario: Solo, a fin with the raft beside them
- **GIVEN** one offline player in the water beside an intact raft and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! ¡Súbete, rápido!"

#### Scenario: Solo, the raft breaks under them
- **GIVEN** one offline player with empty hands aboard a raft with no tubes
- **WHEN** a hit breaks it
- **THEN** the row reads "¡Se partió! A nadar.", and with something in their hand it adds that it floats

#### Scenario: Solo, the turtle dives under them
- **GIVEN** one offline player with empty hands on La Vieja's back
- **WHEN** a hit ends her strength
- **THEN** the row reads "¡La Vieja se zambulló! A nadar.", and nothing says that she broke

#### Scenario: Two boards, one gone
- **GIVEN** two riders on a board each, one of whose boards has snapped
- **WHEN** the cutter sees the other
- **THEN** the one on a board is told to paddle for the dark, and the one in the water that it saw the others, with no order to paddle or climb

#### Scenario: A deck and a swimmer read the same light
- **GIVEN** two riders of one raft, one aboard and one in the water, as the cutter shows from the west
- **WHEN** each reads their own row
- **THEN** the one aboard is told to tie down or paddle for the dark, and the other to keep their head low

### Requirement: The raft's lamp at sea
In a phase every light is lit in (the night), a raft fitted with the *Farol* SHALL carry its light onto the crossing: every peer stands the raft lamp's own light on the deck while the raft floats, and the dark leaves its pool clear as any lit light's. While it burns the host SHALL call each rock and debris the tuning's `lamp_lead_s` (1.5 s) before its usual warning, with the same mark at the sea's north edge, and send it with the calls of a lookout. The lamp and a lookout SHALL NOT add up: the longer lead holds. A fin, a swell and a squall are called no sooner for it, by day it changes nothing, and a raft that broke has no lamp. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock by night
- **GIVEN** exactly one offline player on a raft with the *Farol*, at night, and a rock in the raft's lane at 30 s
- **WHEN** the crossing reaches 23.5 s
- **THEN** the row names the rock, 1.5 s sooner than on a raft without the lamp

#### Scenario: Solo, by day
- **GIVEN** the same raft and rock by day
- **WHEN** the crossing reaches 23.5 s
- **THEN** nothing is called until 25 s and the deck has no light

#### Scenario: Somebody is on watch too
- **GIVEN** the same raft at night with its rider the lookout
- **WHEN** the rock is called
- **THEN** it is called 2 s sooner, the lookout's lead, not 3.5 s

#### Scenario: Solo, the lookout goes to the paddle
- **GIVEN** exactly one offline player on watch at the bow of a raft with the *Farol*, at night, who has just heard a rock called
- **WHEN** they leave the bow to paddle
- **THEN** the call stays on the row, though the lamp alone would have called it half a second later

#### Scenario: Both peers
- **GIVEN** a host and a client on a raft with the *Farol* at night
- **WHEN** a rock is called early by the lamp
- **THEN** both hold it as called early, and both have the lamp's light on the deck

## MODIFIED Requirements

### Requirement: The tow
When a crossing starts and the run holds a boatman's tow flag, the host SHALL spend the flag and change that crossing's plan before any peer receives it: the plan's length loses the boatman file's `tow_cut` share from its start, every beat that fell in that stretch never comes, and every later beat comes that much sooner. A squall and its warning keep their own times, and a moved beat that would fall inside the squall's blow is dropped. The cut SHALL NOT leave the crossing shorter than the file's `tow_min_left_s` (20 s): a crossing too short for the whole share loses as much of it as leaves that floor. One already at the floor or under it keeps its length and instead loses its worst beat: the shark pass, else the first debris, else the first rock that is not the reef line. A moved beat that would come sooner than a danger's own lead (`hazard_lead_s`, 5 s; a swell's own `lead_s`, 6 s) is dropped, so everything left is called whole; the reef line always stays, at its place before the end. Whoever sells a tow or a push SHALL sell one that shortens the crossing it is sold for. Without the flag the plan is unchanged. Clients never roll or change a plan. A lone player's crossing is towed by the same rule.

#### Scenario: Solo is towed over the first stretch
- **GIVEN** one offline player who fixed the motor, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts with `tow_cut` 0.35
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the tow flag is spent

#### Scenario: A short crossing loses its worst beat
- **GIVEN** a plan 20 s long with a shark pass and two rocks
- **WHEN** it is towed with `tow_min_left_s` 20
- **THEN** it is still 20 s long and has no shark pass

#### Scenario: One tow
- **GIVEN** the tow was spent on a crossing
- **WHEN** the next crossing starts
- **THEN** its plan is as rolled

#### Scenario: No tow
- **GIVEN** a run that never fixed the motor
- **WHEN** a crossing starts
- **THEN** its plan is as rolled

#### Scenario: Solo, cut to the floor
- **GIVEN** one offline player whose crossing was rolled 40 s long
- **WHEN** it is towed with `tow_cut` 0.6 and `tow_min_left_s` 20
- **THEN** it is 20 s long, not 16

#### Scenario: Solo, a middling crossing is cut too
- **GIVEN** one offline player whose crossing was rolled 80 s long with a shark pass and two rocks
- **WHEN** it is towed with `tow_cut` 0.6 and `tow_min_left_s` 20
- **THEN** it is 32 s long

#### Scenario: Every crossing the smugglers sell is shorter
- **GIVEN** any route's crossing as the game rolls it from an island the smugglers, the bale's owners or Yoyo sell a tow on
- **WHEN** it is towed
- **THEN** it is shorter by the file's share, or is 20 s long, no beat comes in its first 5 s, no swell in its first 6 s, and the reef line still lies before its end

### Requirement: The Strait
The host SHALL build the final crossing's plan as the Strait: a last stretch put in before the reef line, which stays last; a squall when the sky brought none and its warning fits; at least two shark passes; and the cutter's last pass in the last stretch. The HUD SHALL open the final crossing with a line naming what comes. A squall the crossing rolled SHALL keep its own time and its warning's, wherever a tow or the motor left the reef line: the sky brings it, and the last stretch moves the reef line and not the sky. Every other crossing SHALL be left as rolled.

#### Scenario: A lone balsero answers every beat
- **GIVEN** one offline player on the final crossing's raft
- **WHEN** they tie down for the squall and the cutter's sweep and shoo each fin
- **THEN** the crossing ends with the raft whole, nobody caught, and the party lands

#### Scenario: The Strait's plan
- **GIVEN** a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 150 s, holds a squall, two shark passes and the cutter's last pass, and its reef line comes last

#### Scenario: Solo, towed into the Strait under a squall
- **GIVEN** exactly one offline player on the final crossing with a squall rolled for 62 s, and a tow that cut the crossing to 48 s
- **WHEN** the host builds the Strait
- **THEN** the crossing lasts 78 s and the squall still comes at 62 s, 60 s after its warning, not at 92 s

### Requirement: The cutter closes the coast
The host SHALL add one cutter beat to the plan of a crossing that closes an act its tuning lists (the coast), in a window no other beat shares, clear of a squall's blow. When no window fits, no cutter SHALL come, and if a squall was the reason the riders SHALL be told the cutter stayed in port. A squall is the reason only on a crossing long enough for the cutter without it: where a tow or the motor left no room, no cutter comes and nothing is said.

#### Scenario: The crossing out of the coast meets the cutter
- **GIVEN** a party on the coast cay, the last island of act 1
- **WHEN** it launches for the first reef
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window

#### Scenario: Other crossings do not
- **GIVEN** a party on the sandbar or on a reef inside act 2
- **WHEN** it launches
- **THEN** the plan holds no cutter beat

#### Scenario: Solo, a tow too short for the cutter
- **GIVEN** exactly one offline player on the coast cay whose crossing a tow cut to 32 s, with a squall rolled for 70 s
- **WHEN** it launches
- **THEN** no cutter comes, and no line says that one stayed in port

### Requirement: The outboard
A raft fitting that sets `VESSEL_MOTOR_SHARE` (the *Fuera de borda*: 1 outboard and 2 rope, 20 s at the raft) SHALL push the raft over the first stretch of its crossing: when a crossing starts with it, the host cuts that crossing's plan by the fitting's share (0.35) by the rule of "The tow" (its stretch never comes, every later beat comes that much sooner, a squall keeps its time, and the cut leaves no less than the crossing tuning's `motor_min_left_s`, 20 s), before any peer receives it. Then the motor is spent: the fitting is not on the crossing's raft, its result or the next island's raft. A tow and a motor on the same crossing both cut it, the tow first. An outboard brought within reach of the raft's fitting job goes into it as a heavy find does (player-movement "Delivering a heavy find"). Clients never roll or change a plan. One offline player's crossing is pushed by the same rule.

#### Scenario: Solo, the motor pushes the first stretch
- **GIVEN** one offline player whose raft has the *Fuera de borda*, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the crossing's raft has no motor

#### Scenario: The motor is spent
- **GIVEN** a raft that crossed with the *Fuera de borda*
- **WHEN** it is beached on the next island and launched again
- **THEN** it has no motor and that crossing's plan is as rolled

#### Scenario: The tow and the motor
- **GIVEN** a run holding the boatman's tow flag and a raft with the *Fuera de borda*, and a rolled plan 200 s long
- **WHEN** the crossing starts
- **THEN** the plan is 200 × 0.65 × 0.65 = 84.5 s long and the tow flag is spent

### Requirement: A danger's call comes first
On the crossing HUD's line row a danger that was called and has not landed SHALL come before every other line but the break of the raft and its floating again: before the crossing's opening pages, the cutter's loudhailer and how its pass ended, the held or swept word of a swell, a sargassum mat, a lookout's early call and the news. The dangers are a squall's near call, a fin or the boss's, a swell, a waterspout, a leak as it opens, and the cutter's light and its sighting. The newest call has the row for the line's time (3 s, data); past it, the called danger that lands soonest has it. The squall's near call SHALL stay until the reader is tied down or it hits, a swell's until it lands (a reader who holds on or is tied reads the wording for that, "Golpe de mar"), a fin's until it is shooed or strikes; a reader in the water, or on a vessel no squall throws riders from, reads the squall's once, and one in the water is called no swell ("A call its reader can obey"). A squall's far call (30 s ahead) asks nothing yet: it comes after the dangers and before the rest. A squall that hits sooner than its near call's lead is called as the crossing starts. The opening pages SHALL wait while a danger has the row and then show for their whole time. Each peer reads its own row from what it already has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, still loose
- **GIVEN** a 1-player raft crossing whose squall hits at 20 s
- **WHEN** 17 s have passed and the player is not tied
- **THEN** "¡Amárrate, que ahí viene!" still shows, and it leaves as soon as they tie down

#### Scenario: Solo, launched under a squall in the Gulf Stream
- **GIVEN** a 1-player raft crossing in the Gulf Stream whose squall hits at 10 s
- **WHEN** the crossing starts
- **THEN** "¡Amárrate, que ahí viene!" shows from the start, and the Stream's opening shows after the squall for its 6 s

#### Scenario: Solo, a fin while a mat floats by
- **GIVEN** a 1-player raft crossing with a sargassum mat at 20 s and a shark pass at 22 s
- **WHEN** the crossing reaches 17 s
- **THEN** the fin's line has the row and keeps it until the fin is shooed or strikes

#### Scenario: Four riders, one tied
- **GIVEN** four riders on a raft, 5 s before a squall, one of them tied down
- **WHEN** each reads their own row
- **THEN** the loose ones read "¡Amárrate, que ahí viene!" and the tied one does not

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it, 1.5 s when the raft's lamp has) until it lands or it would no longer hit: "¡Piedra al frente! ¡Rema pa' la derecha!" ("Rock ahead! Paddle right!"), and "¡Palos al frente!" for debris, naming the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock a tile west
- **GIVEN** one offline rider on a raft with a rock one tile west of its course at 20 s
- **WHEN** the crossing reaches 15 s
- **THEN** the row reads "¡Piedra al frente! ¡Rema pa' la derecha!", and it leaves once the raft is far enough east that the current will not bring it back in time

#### Scenario: Solo, it goes by
- **GIVEN** one offline rider and a rock that passes a tile clear of the raft
- **WHEN** it crosses the sea
- **THEN** the row says nothing of it

#### Scenario: The reef line
- **GIVEN** two rocks at the same time, one just east of the course and one farther west
- **WHEN** they are called
- **THEN** the way named clears both

#### Scenario: Solo, it hit
- **GIVEN** one offline rider who did not paddle
- **WHEN** the rock lands
- **THEN** the row says a rock hit and that the next one is dodged by paddling

### Requirement: The lookout's earlier warnings
While there is a lookout, the whole party SHALL be warned of each rolled beat 2 s sooner (`vigia_lead_s`):
- a shark pass's fin, its shark and its shoo point show 7 s before the strike instead of 5, and the fin's line shows from then;
- a rock or debris is called 2 s before it shows at the sea's north edge: a mark at that edge in its lane until the hazard itself is on the sea, and, when it is on the vessel's course, its call that much sooner ("What lies on the course is called");
- the squall's two lines show 2 s sooner (32 s and 12 s before its hit).
When a lookout takes the watch the warning line reads "Vigía en la proa: se ve más lejos." for its usual time, unless a warning is on it. Flotsam is never called early. A beat that was called early stays called if the watch then ends. The host decides which beats were called early and sends them with the crossing's state, so every peer shows the same marks and lines. Hits, lanes, timings of the beats themselves and every other crossing rule are unchanged, and with no lookout every warning comes at its usual time, but for what the raft's lamp shows by night ("The raft's lamp at sea"). The lines are data in `crossing_text.tres`.

With exactly 1 player the one rider's watch gives the same 2 s.

#### Scenario: A rock called early
- **GIVEN** a raft crossing with a lookout and a rock due on the line at 20 s
- **WHEN** the crossing reaches 13 s
- **THEN** a mark shows at the north edge in the rock's lane and the warning line reads "¡Piedra al frente!" and the way to paddle, and at 15 s the rock itself shows and the mark goes

#### Scenario: The squall's lines
- **GIVEN** a raft crossing with a lookout and a squall's hit at 40 s
- **WHEN** the crossing reaches 8 s, and then 28 s
- **THEN** the far line shows, and then the near line

#### Scenario: Both peers
- **GIVEN** a host and a client on a raft, the client's rider the lookout, and a shark pass 9 s away
- **WHEN** the fin shows
- **THEN** it shows on both peers more than 5.5 s before the strike, and both hold that it was seen early

#### Scenario: No lookout
- **GIVEN** a 1-player raft crossing with the rider at their starting spot and a shark pass at 20 s
- **WHEN** the crossing reaches 14.8 s, and then 15.1 s
- **THEN** no fin shows, and then it shows

#### Scenario: Solo on watch
- **GIVEN** a 1-player raft crossing with the rider the lookout and a shark pass at 20 s
- **WHEN** the crossing reaches 12.9 s, and then 13.1 s
- **THEN** no fin shows, and then it shows

### Requirement: Caridad's beam on the final crossing
While the run flag `caridad_lamp` is set, the final crossing SHALL carry the lighthouse's beam. Every peer SHALL work it out from the run flags it holds (the host's, mirrored to every client and to a joiner), with nothing more sent:
- the current the vessel rides, the Strait's or its own when that is as strong or stronger ("The Gulf Stream on the final crossing"), is pushed by the beam factor (data, 0.5): riders aboard still cut it and a navigator still cancels it; swimmers' routes keep their own;
- the opening of the final crossing gets one more page, after the others and lasting as long as each of them, saying the light behind the vessel holds the course, on every crossing whose current it eases and on no other;
- a beam sweeps the sea from beyond its south edge, on the line the vessel sails, back and forth about the north (data: period, sweep and width), pale at every hour, and through a night crossing it glints like the cutter's searchlight. The beam is drawing only.
Without the flag the final crossing is as before, and no other crossing changes. Solo: the same with one player; the flag is the one peer's.

#### Scenario: A lit raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing, with `caridad_lamp` set
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by half the drift the same raft makes in 10 s without the flag

#### Scenario: No lamp, no change
- **GIVEN** the final crossing without `caridad_lamp`
- **WHEN** it starts
- **THEN** the vessel rides the Strait's full current, the opening has its usual pages and no beam shows

#### Scenario: A client sees the same sea
- **GIVEN** a host and a client on the final crossing, the lamp lit on the host earlier in the run
- **WHEN** both work out the vessel's current
- **THEN** both give it half the Strait's push, and both draw the beam

#### Scenario: The opening says so
- **GIVEN** the final crossing with `caridad_lamp` set and an opening of two pages
- **WHEN** the crossing has run for the time of two and a half pages
- **THEN** the opening shows its beam page

#### Scenario: Only the last crossing
- **GIVEN** `caridad_lamp` set and a crossing that is not the run's last
- **WHEN** it runs
- **THEN** its current is its route's own and no beam shows

#### Scenario: Solo, a route with a current of its own
- **GIVEN** one offline player on the final crossing by the Gulf Stream route (2 tiles/s of its own), with `caridad_lamp` set
- **WHEN** the crossing runs
- **THEN** the current pushes the vessel by 1 tile/s, and the opening shows its beam page

### Requirement: Golpe de mar
A swell SHALL be called the tuning's lead (6 s; a lookout adds the vigía's lead) before it lands: the riders' HUD line names its side and a crest is drawn moving in from that side to the deck. While it is coming, a rider aboard and untied is offered a hold at the lashings (the shared deck's centre; a board's own middle, for its rider) above the other jobs in reach; they hold on while interact stays held within reach and let go when it comes up. While they hold on, their line says not to let go until it passes; letting go brings the call back. A rider tied down reads that they will hold as they are, and is not offered to untie from the call until the swell lands. When the swell lands, the host shoves the vessel the tuning's distance (2.5 tiles) away from the swell's side within the paddling limit; throws into the water every rider aboard who is neither tied down nor holding on (for at least the tuning's minimum); and takes the tuning's hit (12, less the run's Experiencia level's share as every hit on the shared raft) from a shared vessel only if no rider aboard held on or was tied. On a board route each board whose rider did not hold on takes the board hit (8). The host sends who holds on and each landed swell's swept riders with the play state. Every number is data (`swell_tuning.tres`). Solo: one rider's own hold saves themselves and the raft. Party: each rider saves themselves, and one rider holding on or tied saves the raft; no rider needs another.

#### Scenario: Solo holds on
- **GIVEN** one offline rider at the lashings on a raft at 100 and a swell from the west landing at 20 s
- **WHEN** they hold interact from 18 s until it has landed
- **THEN** they are aboard, the raft is at 100 and it has been shoved east

#### Scenario: Solo does not
- **GIVEN** the same raft and a swell from the east
- **WHEN** the rider does nothing
- **THEN** they are in the water, the raft is at 88 and it has been shoved west

#### Scenario: Letting go early does not count
- **GIVEN** a rider who held on from 16 s and let go at 18 s
- **WHEN** the swell lands at 20 s
- **THEN** they are in the water and the raft took the hit

#### Scenario: A tied rider is safe
- **GIVEN** one rider tied down
- **WHEN** the swell lands
- **THEN** they are still tied, the raft took no hit and it has been shoved

#### Scenario: One hand saves the raft
- **GIVEN** two riders, one holding on at the lashings and one at the paddle
- **WHEN** the swell lands
- **THEN** the first is aboard, the second is in the water and the raft took no hit

#### Scenario: Boards
- **GIVEN** two riders on boards, one holding on
- **WHEN** the swell lands
- **THEN** the other rider is in the water and only their board took the board hit

#### Scenario: Solo, told to keep holding
- **GIVEN** one offline rider at the lashings and a called swell
- **WHEN** they hold interact
- **THEN** the row reads "¡No te sueltes hasta que pase!" until the swell lands, or the call again if they let go

#### Scenario: Solo, tied, holds the key all the same
- **GIVEN** one offline rider tied down and a called swell
- **WHEN** they hold interact at the lashings
- **THEN** they stay tied, the swell passes over them and the raft takes no hit

#### Scenario: Solo, eased by Experiencia
- **GIVEN** one offline rider on a raft at 100, at Experiencia level 8 (40 % less to every hit), who does nothing
- **WHEN** the swell lands
- **THEN** the raft is at 92.8

### Requirement: What the sea takes
When a rider goes from a deck into the water on a crossing, the host SHALL take the item in that rider's hand (the whole stack of their held slot) out of their inventory and set it afloat, unless the hand is empty or the item never drops (a keepsake, an item whose data sets `kept_overboard`, or gear the rider is wearing, whose slot may still be the selected one). The floating thing lies astern of the rider's deck in the lane they fell in, falls slowly further astern, and after the tuning's float time (6 s) sinks and is lost. A swimmer who comes within the touch distance takes it back with the uses and freshness it had; a rider aboard takes it with a short hold while it floats within reach of the deck. Riders who start a crossing in the water drop nothing. What a rider is given on a crossing and has no room for (an encounter's gift, a landed fish, fish pulled from a mat, what an item leaves when it is spent: crafting-inventory "A remainder with no room") SHALL float the same way beside their deck, theirs to take back by the same rules, and nothing given SHALL be lost unseen. The host owns the floating things and the inventories and sends what floats with the crossing's play state; a client draws only valid rows. Every number is data (`overboard_tuning.tres`). Solo: the lone rider chases it by swimming or climbs back and lets it go; no rule needs a second rider.

#### Scenario: Solo falls in and the item floats astern
- **GIVEN** one offline rider on a raft holding a rope
- **WHEN** they are thrown into the water
- **THEN** the rope is gone from their inventory, one thing floats astern of the deck in the lane they fell in, and their line says it slipped their hand

#### Scenario: Solo climbs back and it sinks
- **GIVEN** that rope afloat
- **WHEN** 6 s pass without the swimmer touching it
- **THEN** nothing floats, the rope is not in the inventory, and the line says the sea took it

#### Scenario: Solo chases it
- **GIVEN** a machete with 7 uses left afloat
- **WHEN** the swimmer reaches it
- **THEN** the machete is back in their inventory with 7 uses left and nothing floats

#### Scenario: The knife and keepsakes stay
- **GIVEN** one offline rider holding the knife
- **WHEN** they fall in
- **THEN** the knife is still in their inventory and nothing floats

#### Scenario: A mate fishes it out
- **GIVEN** two riders on a raft, one at the stern, the other falling in beside them with a rope in hand
- **WHEN** the one aboard holds interact on the floating rope for the fish-out hold
- **THEN** the rope is in that rider's inventory

#### Scenario: A worn life vest stays on
- **GIVEN** one offline rider wearing the life vest, with its slot still selected
- **WHEN** they are thrown into the water
- **THEN** the vest is still worn and nothing floats; carried in hand and not worn, it floats astern like anything else

#### Scenario: Solo, a gift and a full bag
- **GIVEN** one offline rider on a raft with every slot full
- **WHEN** they free the turtle
- **THEN** her net floats astern of the deck, and once they make room a hold on it puts it in the bag

### Requirement: The sargassum mat
A crossing MAY carry a sargassum mat down a lane, five tiles wide. Where it meets the vessel it SHALL open no leak and take no integrity; paddling SHALL be halved for 12 s, and the first rider aboard with room SHALL pull two raw fish from it; what does not fit in their bag, or all of it when nobody aboard has room, SHALL float beside the deck ("What the sea takes"). It SHALL cut no swimmer. The riders SHALL name it while it floats ahead.

#### Scenario: A lone rider is caught and fed
- **GIVEN** one offline player on a raft in a mat's lane
- **WHEN** the mat arrives
- **THEN** the raft is intact, paddling is half as fast for 12 s, and the player holds two more raw fish

### Requirement: Stern line
A crossing on a shared deck SHALL have a hand line at its stern, aboard at the start. A rider aboard and untied who carries an item with the line-fishing capability pays it out with a held action (1 s); it then trails until the crossing ends or it parts. The host rolls 1 or 2 bites a crossing (the tuning's range), apart from each other and from the crossing's ends, without taking a draw from the crossing's own generator. A bite while the line trails is called on every rider's HUD and waits the bite window (6 s) for a rider to take the line; otherwise the fish is gone and the line still trails. A bite while the line is aboard passes unseen. With a fish on, a rider holding interact at the line reels and one who lets go eases; the fish rests and runs in turn, starting with a rest. Reeling during a rest brings the fish in; reeling during a run brings nothing in and loads the line; easing unloads it, and during a run the fish takes a little back. A line loaded to the top parts: the fish is lost, the line item loses the tuning's uses and the line is aboard again. A fish brought all the way in is landed: the tuning's catch (2 raw fish) goes to the rider who landed it and the line item loses 1 use. A fight longer than the tuning's limit is lost. A fish that does not fit in the bag floats beside the deck ("What the sea takes"). Each level of Pesca SHALL shorten the pay-out hold and bring the fish in by as much as it speeds fishing ashore. Boards and swimmers have no line. The host owns the line's state and sends it with the play state; every number is data (`troll_tuning.tres`). Solo: one rider pays out, reels and eases alone; the trailing line needs no hand.

#### Scenario: Solo lands a fish
- **GIVEN** one offline rider on a raft with a fishing line, the line paid out, and a bite at 10 s
- **WHEN** they take the line, hold interact while the fish rests and let go while it runs
- **THEN** the fish is landed, 2 raw fish are in their inventory, the fishing line has 1 use less and the line still trails

#### Scenario: Solo reels through the runs
- **GIVEN** the same bite
- **WHEN** they hold interact without letting go
- **THEN** the line parts, no fish arrives, the fishing line has 3 uses less and the line is aboard

#### Scenario: Nobody answers
- **GIVEN** the line trailing and a bite
- **WHEN** 6 s pass with no rider at the line
- **THEN** the fish is gone and the line still trails

#### Scenario: No line, no fishing
- **GIVEN** a rider who carries nothing that line-fishes
- **WHEN** they stand at the stern
- **THEN** the line is not offered to them

#### Scenario: Solo, a practised fisher
- **GIVEN** one offline rider with Pesca 3, told that he fishes that much faster, and one with none
- **WHEN** each pays out the line and lands a fish
- **THEN** the first does both in less time

### Requirement: Encounters at sea
On a raft crossing left from the coast cay (the journey's island 2) or later, each encounter in the crossing tuning (a castaway on a wrecked raft, a turtle tangled in a net, a dolphin pod, another raft) SHALL rarely drift down a lane by its own chance. Each SHALL name in its data the first island of the journey it may be met leaving; the ramp's stage, which is 0 on both opening islands, SHALL only add to its chance. A rider who takes it SHALL help it: every rider's Ánimo SHALL rise and that rider SHALL receive its gift (a thing from the castaway's wreck, the turtle's tangled net), which floats beside the deck when it does not fit in the bag ("What the sea takes"). An encounter that drifts past the vessel untaken SHALL lower every rider's Ánimo. The crossing SHALL show a line for either outcome, and clients SHALL mirror the host's outcome.

#### Scenario: A lone rider pulls the castaway aboard
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway
- **WHEN** they take the castaway from the deck
- **THEN** their Ánimo rises, they carry one more item, and the line says the castaway is aboard

#### Scenario: A lone rider leaves the castaway behind
- **GIVEN** the same crossing
- **WHEN** the castaway drifts past the vessel untaken
- **THEN** the rider's Ánimo falls and the line says the castaway fell behind

#### Scenario: A lone rider frees a tangled turtle
- **GIVEN** one offline player on a raft crossing whose plan holds a turtle in a net
- **WHEN** they take her from the deck
- **THEN** their Ánimo rises and they carry the tangled net

#### Scenario: A lone rider reaches out to a passing pod
- **GIVEN** one offline player on a raft crossing whose plan holds a dolphin pod
- **WHEN** they take it from the deck
- **THEN** their Ánimo rises and they carry nothing more

#### Scenario: Never off the sandbar
- **GIVEN** a crossing left from the sandbar
- **WHEN** its plan is rolled
- **THEN** it holds no castaway

#### Scenario: Solo, the second crossing can meet somebody
- **GIVEN** one offline player leaving the coast cay by raft, in a run whose seed deals that crossing a castaway
- **WHEN** they launch
- **THEN** the castaway drifts by, as on any later crossing, and nobody drifted by on the crossing before it
