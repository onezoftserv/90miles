## ADDED Requirements

### Requirement: Drowning is named in time
A rider in the water whose strength lasts 8 s or less (`drown_lead_s`, at the rate the water takes it from them there, with what they float on) SHALL read so on the crossing's danger line: "¡Súbete ya, que sin fuerza te ahogas!", before any other line, while there is a deck or a board to climb; and "Casi sin fuerza. En cero, te ahogas." when there is none, as one call among the others, the newest first. At 0 strength, while the water takes their health, the line SHALL say before anything else that they are drowning ("¡Te ahogas! ¡Súbete!", or "¡Te ahogas! ¡Agárrate de lo que sea!" with nothing to climb); only a rider who carries the wood to float the broken raft again reads how to do that first. A worn life vest drowns nobody and says nothing, and nobody who is down reads any of it. Each rider reads their own, on their own peer. With exactly 1 player, offline, the same.

#### Scenario: Solo, running out
- **GIVEN** a lone rider in the water beside their raft whose strength lasts 7 s
- **WHEN** the crossing's line is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", with time to climb twice over

#### Scenario: Solo, no deck left
- **GIVEN** the same rider with no wood, thrown in with 10 energy as the raft breaks
- **WHEN** the line is drawn
- **THEN** it says "¡Te ahogas! ¡Agárrate de lo que sea!" and not that the raft broke

#### Scenario: A client's own strength
- **GIVEN** a host aboard and a client in the water with 0 energy
- **WHEN** both read their line
- **THEN** the client reads that they are drowning, and the host does not

## MODIFIED Requirements

### Requirement: Falling in
A rider who falls in (thrown by a squall, by the raft breaking or by going on walking off the edge of the deck, "The deck's edge") SHALL lose 10 energy and swim alongside the vessel, and while the vessel is afloat SHALL read that they are in the water and that swimming takes their strength ("¡Al agua! Súbete, que nadando se te va la fuerza."), also when they had nothing in their hands to lose; when the sea took something, once the line that names it has gone; a break has a line of its own ("A broken raft floats once more"). Every second in the water costs 3 energy times the route's swim drain factor, moving or not. A swimmer at 0 energy floats and loses 10 health a second until pulled or climbed aboard, or dead. Solo rules (last stand) apply to a lone swimmer.

#### Scenario: Thrown in costs energy
- GIVEN a raft rider at energy 80 who is not tied down
- WHEN a squall throws them in and they stay in the water 5 s
- THEN their energy is 80 - 10 - 15 = 55

#### Scenario: Solo, falling with empty hands
- GIVEN a lone rider aboard with nothing in the hand
- WHEN they are thrown in
- THEN the crossing's line says "¡Al agua! Súbete, que nadando se te va la fuerza." for a line's time

#### Scenario: Solo, falling with something in the hand
- GIVEN a lone rider aboard with pliers in the hand
- WHEN they are thrown in
- THEN the line says that what they held floats, by its name, and after it "¡Al agua! Súbete, que nadando se te va la fuerza."

#### Scenario: A swimmers' route pays no fall-in cost
- GIVEN a swimmers' route
- WHEN its riders start the crossing in the water
- THEN nobody pays the 10 energy, only the per-second drain

#### Scenario: Solo swimmer finishes a swim crossing
- GIVEN a 1-player run whose player starts binoculars-and-swim at energy 100 on its 60 s crossing with swim drain factor 0.4
- WHEN the crossing runs to its end
- THEN the player is alive with energy 28 and the crossing ends at 60 s

### Requirement: A broken raft floats once more
While a raft's shared deck lies broken (not a boat, a board or a swimmers' route), a rider in the water who is alive and carries `refloat_count` (2) of `refloat_item` (driftwood) SHALL be offered "Reflotar la balsa" at the sunk deck. Holding interact for `refloat_hold_s` (4 s) makes the host take the 2 pieces and float the raft again at `refloat_integrity` (20, never above its maximum): its deck is back under the riders with its toldo's shade and no leaks, nobody clings to its tubes any more, and riders climb aboard as usual. A raft floats again once a crossing; a second break is final. Driftwood a swimmer takes from the flotsam counts. When the raft breaks and can float again, the crossing's line says how ("¡Se desbarató la balsa! Con 2 maderas se reflota, una vez na' más.") for twice a warning line's time, or for one to whoever is about to drown and has not the wood ("Drowning is named in time"); a rider alone who has not the wood reads instead how much they lack and to swim ("¡Se desbarató la balsa! Te falta madera pa' reflotarla (2). ¡A nadar!"); when it floats, the line says so ("¡Flota otra vez! Súbete, que no aguanta mucho."). Clients float the raft when the host's vessel value comes back above 0, and a joiner's snapshot carries whether the raft was floated already. Values live in `crossing_tuning.tres`. Solo: the lone rider floats the raft with their own wood and climbs back alone.

#### Scenario: Solo rider floats the raft
- GIVEN a 1-player run whose raft broke at sea, its rider in the water carrying 3 driftwood
- WHEN the rider holds interact for 4 s at the sunk deck
- THEN the raft floats at integrity 20, the rider carries 1 driftwood, the deck stands again, and a 3 s hold at its edge brings the rider aboard

#### Scenario: Not enough wood
- GIVEN a broken raft whose only rider in the water carries 1 driftwood
- WHEN the rider holds interact at the sunk deck
- THEN no re-float is offered, the raft stays broken and the rider keeps the piece, and the line at the break said "Te falta madera pa' reflotarla (1)"

#### Scenario: Wood from the sea
- GIVEN a broken raft whose rider in the water carries 1 driftwood
- WHEN a driftwood piece drifts by and the swimmer touches it, and then holds interact for 4 s at the deck
- THEN the swimmer took the piece and the raft floats again

#### Scenario: Only a raft
- GIVEN a broken fishing boat, a swimmers' route and a sunk board, each with a rider carrying 2 driftwood
- WHEN the crossing runs on
- THEN none of them is offered a re-float

#### Scenario: Both peers see it
- GIVEN a host and a client whose raft broke at sea, the client in the water with 2 driftwood
- WHEN the client holds interact for 4 s at the sunk deck
- THEN the host floats the raft at 20 and takes the client's wood, and the client shows the deck back and the raft floated once

#### Scenario: A joiner after a second break
- GIVEN a raft floated once that broke again
- WHEN a player joins mid-crossing
- THEN the joiner's raft is broken, floated once already, and offers no re-float

### Requirement: A danger's call comes first
On the crossing HUD's line row a danger that was called and has not landed SHALL come before every other line but the break of the raft and its floating again, and but the reader's own strength when it is the more pressing ("Drowning is named in time"): that they are drowning, and, with a deck to climb, that they are about to, come before all of them, but for whoever carries the wood that floats the raft again. The dangers come before the crossing's opening pages, the cutter's loudhailer and how its pass ended, the held or swept word of a swell, a sargassum mat, a lookout's early call and the news. They are a squall's near call, a fin or the boss's, a swell, a waterspout, a leak as it opens, the strength that runs out of a swimmer with no deck left, and the cutter's light and its sighting. The newest call has the row for the line's time (3 s, data); past it, the called danger that lands soonest has it. The squall's near call SHALL stay until the reader is tied down or it hits, a swell's until it lands (a reader who holds on or is tied reads the wording for that, "Golpe de mar"), a fin's until it is shooed or strikes; a reader in the water, or on a vessel no squall throws riders from, reads the squall's once, and one in the water is called no swell ("A call its reader can obey"). A squall's far call (30 s ahead) asks nothing yet: it comes after the dangers and before the rest. A squall that hits sooner than its near call's lead is called as the crossing starts. The opening pages SHALL wait while a danger has the row and then show for their whole time. Each peer reads its own row from what it already has; nothing is sent. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, a fin and no strength
- **GIVEN** a lone rider in the water beside their raft with a shark's pass called and 7 s of strength left
- **WHEN** the row is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", which answers the fin too

#### Scenario: Four riders, one tied
- **GIVEN** four riders on a raft, 5 s before a squall, one of them tied down
- **WHEN** each reads their own row
- **THEN** the loose ones read "¡Amárrate, que ahí viene!" and the tied one does not
