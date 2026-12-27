## ADDED Requirements

### Requirement: Who needs help is told until it is read
The line that somebody or something met on a crossing is out there (a castaway, a turtle in a net, a shoal of fish, another raft) SHALL be due from when it comes into sight (5 s before it is alongside) until it has been on the reader's row for its own line time, for as long as it is still on the sea and nobody has taken it. While the row says something else it waits; cut short it comes back whole, and after 2.5 s (data) on the row it counts as read and does not come back. It SHALL come right after the dangers of "A danger's call comes first", and, when it is of who needs help (the castaway, the turtle; "Who needs help goes before a danger already told"), before one of them that was told for its line's time already and lands later than a rock's lead (5 s, data), as a waterspout is called half a minute ahead; and before how a swell went, the crossing's opening pages, which wait for it, the cutter's hails and how its pass ended, a sargassum mat and the rest; while the cutter is after the vessel it SHALL wait. Each peer reads its own row from what it already has; nothing is sent, and the crossing does not change. With exactly 1 player, offline, the same.

#### Scenario: Solo, a fin over the castaway's call
- **GIVEN** one offline rider on a raft with a castaway due alongside at 30 s and a fin that strikes at 28 s
- **WHEN** the crossing runs
- **THEN** the fin has the row until it strikes, and then the castaway's call is up for at least 2.5 s, once, while he is still out there

#### Scenario: Solo, a waterspout still far
- **GIVEN** one offline rider on a raft with a castaway due alongside at 30 s and a waterspout that lands at 40 s, called since 20 s
- **WHEN** the castaway comes into sight
- **THEN** his call is read while the waterspout is still far, and the waterspout has the row again for its last 5 s

#### Scenario: Solo, he is aboard already
- **GIVEN** one offline rider who pulled the castaway up while the row called a danger
- **WHEN** the danger has passed
- **THEN** the row says how he came aboard, and never that he is out there

#### Scenario: Solo, under the sweep
- **GIVEN** one offline rider lying flat under the cutter's sweep, with a castaway coming into sight
- **WHEN** the loudhailer goes on
- **THEN** the row says that he is out there and then goes back to the loudhailer, and with the cutter in chase it says nothing of him

#### Scenario: Solo, as the last crossing opens
- **GIVEN** one offline rider whose final crossing opens as a castaway comes into sight
- **WHEN** both have something to say
- **THEN** the castaway's call is up for its time and the opening's page comes back whole after it

### Requirement: A squall that is far waits its turn
A squall's far call SHALL name the squall in every one of its ways. It SHALL wait while a danger, the crossing's opening pages or the cutter's words have the row (its call, its hails, its chase and how its pass ended), and then show for its line's time, from its beginning if it was cut short, once: its moment is the first in which it was due, though a watch taken at the bow or left brings the calls forward or back. Once the squall's near call may speak, the far one SHALL NOT. The near call waits for nobody. Each peer reads its own row; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a squall behind the cutter
- **GIVEN** one offline rider whose cutter sweeps from 30 s to 40 s and whose squall hits at 64 s
- **WHEN** the far call falls due at 34 s
- **THEN** the row keeps to the loudhailer and to how the light went by, and then says "Raya negra en el horizonte: turbonada, y viene pa'cá." for its whole time

#### Scenario: Solo, no time left for the far call
- **GIVEN** the same rider with a squall that hits 8 s after the cutter has gone
- **WHEN** the cutter leaves the row
- **THEN** the near call is what they read, and the far one never shows

### Requirement: Whose words are on the row
What comes out of a cutter's loudhailer (its hails, what it calls in its chase and at the arrest, the American one's too) SHALL be on the crossing's line row in quotation marks, «...» in Spanish and "..." in English, each line still within the row's lines in both sizes of the letters. What the riders themselves say of a cutter (the warning, its side, that it saw them, how it went by, that they lost it, that it stayed in port) SHALL NOT be. The marks are put in one place, as the line is shown, and are not in the data. With exactly 1 player, offline, the same.

#### Scenario: Solo, the light goes by
- **GIVEN** one offline rider tied down under the sweep of either cutter
- **WHEN** the loudhailer speaks and then the light passes
- **THEN** the hail is in quotation marks, and "Siguieron de largo. Nadie nos vio: esos regañan al mar entero, por si acaso." or its like has none

### Requirement: A side called stays called
The way out named for a waterspout, to a rider aboard, and for a rock, debris or a waterspout, to one in the water, SHALL stay the one named, until the other way has become shorter by 2 tiles (data in code, the rocks' own), so letting go of the paddle or one stroke back never turns it round. It is forgotten when that thing has gone or the swimmer is out of its lane, and asked anew if they come back into it. For the swimmer a side with no sea left is never named. With exactly 1 player, offline, the same.

#### Scenario: Solo, paddling from a waterspout
- **GIVEN** one offline rider on a raft told to paddle right, away from a waterspout
- **WHEN** the current takes the raft a little left of its middle
- **THEN** the row still says right, and says left only once the raft is more than a tile past the middle

#### Scenario: Solo, swimming from a rock
- **GIVEN** one offline player in the water told to swim right of a rock dead ahead
- **WHEN** they drift a little to the left of its middle
- **THEN** the row still says right until they are out of its lane or it has passed

### Requirement: The Strait with the course held
When somebody aboard holds the vessel's course as the final crossing opens (a navigator, or the party's position known), the first page of its opening SHALL say that the course holds and that sharks, and a squall where one is to come, are what is left, and SHALL NOT say that the current drags them east. Each way of the opening has such a first page, in its own voice and in both languages, the fisherman's opening too; its second page is the same as ever. The page of Caridad's lamp is not shown then. A client waits for the host's word on the course before it opens. With exactly 1 player, offline, the same: the lone player is their own navigator.

#### Scenario: Solo, a navigator on the last stretch
- **GIVEN** one offline player with a compass and charts aboard a raft on the final crossing, with a squall in its plan
- **WHEN** it opens
- **THEN** the row reads "El Estrecho. La corriente hala, y el rumbo 'tá agarrao. Quedan tiburones, y casi siempre turbonada.", and then the usual page about the last patrol and Florida

#### Scenario: Solo, with nobody to hold it
- **GIVEN** the same player with no compass
- **WHEN** the final crossing opens
- **THEN** the first page says that the current drags them east

### Requirement: The Stream has five ways for whoever holds the course
The Gulf Stream's line for the navigator whose course is held as a crossing opens SHALL have at least five ways, so that a run's crossings and the first one of the next run each begin with another. Each says that the Stream goes east and that staying aboard is what holds the course. With exactly 1 player, offline, the same.

#### Scenario: Solo, two runs with a navigator
- **GIVEN** one offline player who crosses the Stream three times a run with a compass and charts
- **WHEN** the first Stream crossing of their second run opens
- **THEN** its line is none of the three they read in the run before

### Requirement: With somebody out there nobody jokes
While somebody or something met on the crossing is on the sea, and while how it ended is still to be read, nobody aboard SHALL say a line over their head about what floats by. The empty raft that passes meanwhile stays seen, not told. A rider in the water SHALL NOT read that the ropes took part of the hit that threw them in: their row says to climb aboard. Each peer reads its own row; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, an empty raft beside a castaway
- **GIVEN** one offline rider on a raft with a castaway alongside and an empty raft drifting past
- **WHEN** the empty raft comes into sight
- **THEN** they say nothing of it, and with nobody in the water they would

#### Scenario: Solo, thrown in with the ropes tight
- **GIVEN** one offline rider, not tied down, on a raft with its ropes tight
- **WHEN** a squall throws them into the water
- **THEN** their row says to climb aboard, and not that the rope held

## MODIFIED Requirements

### Requirement: Crossing HUD and telegraphs
Each peer in a crossing SHALL draw, top-centre below the day phase and clear of the sign note's place, a progress strip from the departure island to the next (the vessel at the elapsed share) and the vessel's integrity out of its maximum. Short lines show: 30 s and 10 s before a squall hit, when a fin appears (naming its side, and to go there and hold the key to shoo it), and when a leak opens; which of them has the row is "A danger's call comes first". Hazards, flotsam, leaks and fins are drawn where the host's state puts them. While a note is up on the rider's HUD (secret-cay "Note on the HUD until the reading panel") the strip and its line SHALL stand under it, however many rows it takes, and go back when it leaves. Drawing never changes the crossing. A solo player sees the same.

#### Scenario: Solo reads the strip
- **GIVEN** a 1-player 60 s raft crossing whose raft took a squall while the player was tied
- **WHEN** the crossing reaches 30 s
- **THEN** the strip shows the raft halfway and the integrity reads 70 of 100

#### Scenario: The squall counts down
- **GIVEN** a 1-player raft crossing whose squall hits at 70 s
- **WHEN** the crossing reaches 40 s and then 60 s
- **THEN** "Raya negra en el horizonte: turbonada, y viene pa'cá." shows at 40 s and "¡Amárrate, que ahí viene!" at 60 s

#### Scenario: A fin and a leak are called out
- **GIVEN** a 1-player raft crossing whose shark pass strikes on the west side at 30 s and whose raft takes debris at 40 s
- **WHEN** the crossing reaches 25 s and then 40 s
- **THEN** "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!" shows at 25 s and "¡Un hueco! Tápalo." at 40 s

#### Scenario: Solo, a note from ashore
- **GIVEN** a solo rider, offline, whose HUD shows a note of two rows about the island they left
- **WHEN** the crossing's line calls a squall
- **THEN** the note, the strip and the line are all read whole, one under the other

### Requirement: A call its reader can obey
A call on the crossing HUD's line row, and what the cutter's pass says, SHALL ask only what its reader can do where they are and what helps them there. Where the reader is comes from the crossing itself, never from the route's name: on a shared deck, on a board of their own, in the water with their vessel still afloat, or in the water with nothing to climb on.
- A squall's near call SHALL tell a loose rider to tie down only on a shared vessel whose route a squall throws riders from; on a board, which has no rope, it says that it will knock them off and to climb right back on; on a vessel no squall throws riders from, that nobody goes in; in the water, what it says today. One that asks nothing of its reader SHALL be said once, for the line's time.
- The cutter's warning and its call SHALL name the rope only on a shared deck, where a rider tied down is not seen; on a board they say to paddle; in the water, to keep the head low, and once it has seen the vessel, to climb aboard and paddle; in fog they say to everybody only that it cannot see ("Nobody hides from a cutter that sees nothing"); a rider whose own board is gone is told that it saw the others. Where to paddle SHALL hold at any hour: the other way while only its side is known, out of the light once there is one, and never to a dark that is only there at night. No line of either cutter SHALL tell anybody to get down on the deck, which hides nobody.
- A fin, the boss's included, SHALL be called to a rider in the water without the order to shoo it: to climb aboard with a vessel beside them, with none that it leaves alone who does not bleed and is not worn out, or, to one who bleeds or is worn out, that it smells them (it takes one such swimmer a pass, so it promises nobody that it is them).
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
- **THEN** the one on a board is told to paddle out of the light, and the one in the water that it saw the others, with no order to paddle or climb

#### Scenario: A deck and a swimmer read the same light
- **GIVEN** two riders of one raft, one aboard and one in the water, as the cutter shows from the west
- **WHEN** each reads their own row
- **THEN** the one aboard is told to tie down or paddle the other way, and the other to keep their head low

#### Scenario: Solo, bleeding in the water
- **GIVEN** one offline player swimming with nothing to climb on, bleeding, and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! Huele sangre o cansancio, y tú hueles a eso."

#### Scenario: Solo, a cutter at noon
- **GIVEN** one offline player on a board, by day, whose crossing meets the cutter
- **WHEN** it is warned, called from the west and has seen them
- **THEN** the row says to paddle out of its light, to paddle the other way, and to paddle out of the light, fast, and never names the dark

### Requirement: Free hands are told a job
A rider who has stood aboard, untied, on their feet, holding nothing down and not on watch, with nothing on their line row for `job_quiet_s` (8 s), SHALL read on that row one job nobody is at, for `job_show_s` (5 s): the paddle, if they have a vessel afloat to paddle, the watch at the bow, the hand line at the stern if they carry something that line-fishes and the line is aboard, or the ropes while one is slack. The watch SHALL be named only while something is still to come that a lookout calls sooner (a rock or debris, a fin, a squall or a swell) and whose usual call is further off than the time this line shows and the watch takes to stand; what floats by, a mat, a waterspout and the cutter are told at the same moment with a lookout or without one, and do not count. The hand line SHALL be named only while a fish may still bite once this line has been read and the hook is out. Each job is named at most once a crossing, and no more in that sitting of the game once the reader has done it. Riders in even places of the crew are told of the paddle first, then the bow, then the line; those in odd places the other way round. The first two hear of the ropes last, the third and the fourth first. Every other line comes before it, and it leaves when the job is taken. While it names the bow, a ring opens round the bow's mark on that rider's screen. Each peer does this for itself; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a quiet sea
- **GIVEN** one offline rider with a fishing line on a raft crossing whose only beat is a rock in its last seconds, wide of the raft
- **WHEN** 80 s pass and they do nothing
- **THEN** the row has named the paddle, the watch, the line and the ropes, once each

#### Scenario: Solo, a fin interrupts
- **GIVEN** one offline rider reading of the paddle
- **WHEN** a fin is called
- **THEN** the fin's line has the row

#### Scenario: Solo, already a lookout
- **GIVEN** one offline rider who has stood watch on an earlier crossing of this sitting
- **WHEN** the next crossing is quiet
- **THEN** the watch is not named again

#### Scenario: Two idle friends
- **GIVEN** four riders with fishing lines and a quiet sea
- **WHEN** the first two have been idle for 8 s
- **THEN** the first reads of the paddle and the second of the line

#### Scenario: The third and the fourth
- **GIVEN** the same four riders
- **WHEN** the last two have been idle for 8 s
- **THEN** both read of the ropes

#### Scenario: Solo, nothing left to see
- **GIVEN** one offline rider with free hands whose crossing's last rock is on the sea already
- **WHEN** they stand idle until land
- **THEN** the row never sends them to the bow

#### Scenario: Solo, the last minute of a crossing
- **GIVEN** one offline rider with a fishing line and free hands, who has read of every other job, so close to land that no fish would bite any more
- **WHEN** they stand idle until land
- **THEN** the row never sends them to the line

### Requirement: Caridad's beam on the final crossing
While the run flag `caridad_lamp` is set, the final crossing SHALL carry the lighthouse's beam. Every peer SHALL work it out from the run flags it holds (the host's, mirrored to every client and to a joiner), with nothing more sent:
- the current the vessel rides, the Strait's or its own when that is as strong or stronger ("The Gulf Stream on the final crossing"), is pushed by the beam factor (data, 0.5): riders aboard still cut it and a navigator still cancels it; swimmers' routes keep their own;
- the opening of the final crossing gets one more page, after the others and lasting as long as each of them, saying the light behind the vessel holds the course, on every crossing whose current it eases and on no other: with the course held from the start nothing pulls the vessel, and the page is not shown ("The Strait with the course held");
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

#### Scenario: Solo, a navigator needs no easing
- **GIVEN** one offline navigator who holds the course on the final crossing, with `caridad_lamp` set
- **WHEN** the opening runs
- **THEN** it has its two pages, none of them about the light behind, and the beam still sweeps the sea
