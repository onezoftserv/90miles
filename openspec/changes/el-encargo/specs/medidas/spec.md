## ADDED Requirements

### Requirement: El encargo
With El encargo a run SHALL have one box, from before anybody stands on the first island: on the raft's own bar, 12 to 18 steps of dry walk from the raft site (data), so that it has to be brought once. It SHALL be a heavy find ("Heavy loads"): dragged by one player at 0.3 of walking speed, a tile and a half behind them and not half a tile (data), carried by two at walking speed, never in a bag, never through water, worth nothing to anybody who buys. Its prompt SHALL name it. The first time in a run that a player takes hold of it, the notice row on their screen SHALL say what is written on it. Nobody can open it: no press, tool, person or creature does, and nothing in the game says outright what is in it before the last page.

It SHALL have the raft's one place after Felo's thing and before anything else ("Delivering a heavy find" of `player-movement`), and the launch prompt SHALL name what goes and what stays, as it does with Felo's thing. The prompt of every way off, the raft's or not, SHALL say «Se queda la caja de tu tía. Eso duele.» whenever the box would not go with it, wherever on the island it lies.

Until somebody first takes hold of it on an island where it was not laid beside the raft, it SHALL cluck on its own every 20 seconds (data), heard from where it lies and written for whoever has sounds in writing, for the players only: no creature minds it. While it is dragged or carried it SHALL cluck every 10 seconds, and that is a noise of 8 tiles (data) to whatever hears noises: the patrol boat in sight within that distance, the gulls, the fishermen's dogs. Soldiers ashore do not hear it.

Its stamp SHALL ask for the box: it is given for a landing in which the box comes ashore with the party ("What was in the box"). A landing without it gives none, and the summary's totals say so («El encargo (sin la caja)»). In a run with El encargo no player's libreta SHALL open on the promise about the aunt's flan: it is left out before each player's is picked, so friends still open on different ones. It goes with every other medida. With exactly 1 player, offline, one player drags it alone.

#### Scenario: Solo, on the first beach
- **GIVEN** one offline player who sets out with El encargo
- **WHEN** they follow the clucking and take hold of the box
- **THEN** the row says "En la tapa dice: «Pa' tu primo. No la abras.» Y algo cacareó.", it says so only this once, and the box stops clucking on its own on that island

#### Scenario: Solo, on the twin bars
- **GIVEN** the same run with the twin bars for its first island
- **WHEN** the island is built
- **THEN** the box lies on the raft's own bar, 12 to 18 dry steps from the raft site

#### Scenario: Solo, a battery and one place
- **GIVEN** one offline player with a built raft, the box 2 tiles from it and a battery right beside it
- **WHEN** they stand at the raft
- **THEN** the prompt says "Va en la balsa, y sin soga: la caja de tu tía." and "Se queda en la playa: Batería de camión.", and it is the box that rides

#### Scenario: Solo, on the way out without it
- **GIVEN** one offline player at the floating car, with the box 20 tiles away
- **WHEN** they read its prompt
- **THEN** it says that your aunt's box stays, and that it stings

#### Scenario: Solo, near the patrol boat
- **GIVEN** one offline player who drags the box 6 tiles from a patrol boat in sight on its lap
- **WHEN** it clucks
- **THEN** the boat raises an alert for the noise at that place, as with any noise of 8 tiles

#### Scenario: Two carry it
- **GIVEN** a host and a guest, one on either side of the box
- **WHEN** both take hold and walk
- **THEN** both go at walking speed, and both screens show and hear it cluck

#### Scenario: A guest who comes halfway
- **GIVEN** a party on island 3 with the box beside the raft
- **WHEN** a friend joins
- **THEN** they see it where it lies

### Requirement: The box that gets there first
Whenever the party stands on another island of the chain and the box did not come with them, it SHALL be on that island: left on the sand, swept off the deck, gone with a raft that broke up, taken with them by the cutter, or left behind by a way off that takes no raft. There is one, always, and no way to lose it before the last crossing.

It SHALL lie at its far place: dry ground with nothing standing on it, the farthest there is whose dry way to the raft site is of 30 to 45 steps, never on a zone's own ground nor in the reach of a nest, that of La venganza del cangrejo included, which does not move for it. The way is measured at high tide, the king tide's where the island can have one, without a storm's surge. Where no place fits, in this order: the farthest under 30 steps that keeps the other rules; the farthest on a zone's ground, still out of every nest's reach; any free cell with a dry way to the raft site, off the raft's berth and off the spot it is worked from. On the last island, bar or buoy, it lies instead on a free cell of the ground the sea takes last, the farthest from the raft site, never at the mast. It is loose, whatever rope it had. As the party lands, the row on each screen SHALL say that it is there and which way it lies from where that player stands, north, south, east or west, by the larger of the two distances and by east or west when they are equal; and it clucks as "El encargo" says.

On the last island, when nobody of the party has a rope in the bag, one SHALL lie on the sand beside the box, however it got there (with Temporada ciclónica two, one of them for the raft), and the row SHALL say so: the last crossing always has a squall, which takes whatever is loose.

If it was left on purpose, every living player SHALL lose 10 Ánimo (data) at the first landing after it, the secret cay's too, once for each time it was left, and the row says so. It was left on purpose when it stayed on the sand of the island the party went from while no cutter had them, whether or not the raft had room. A box that lay where it would have gone in tow is not left: if the boat that towed does not end its crossing whole, it is lost at sea. A loss at sea or a capture costs no Ánimo.

A box that rode to the secret cay lies by the raft there, as any find, and one left there was left; one that did not ride is not on the cay but on the island after. Island 1 begun again after a capture has it where it was at the start, which is not getting anywhere by itself, and the row says nothing; any other island begun again, or built anew because the party was let go where it had been, has it at its far place. Let go on the island where they were caught, the party finds it where it lay when they were taken, or beside the raft if it was aboard. When two rafts come ashore, the box comes ashore with its own or not at all.

A run put down and gone on with SHALL have it where the landing had put it, however far it was dragged since. Nobody loses Ánimo for it a second time, the row only says where it is, and the lid is not read again. With exactly 1 player, offline, the same.

#### Scenario: Solo, left on the sand
- **GIVEN** one offline player at 60 Ánimo who drags the box away from the raft and launches
- **WHEN** they land on the next island
- **THEN** they are at 50, the row says "Dejaste la caja en la arena. Ahora sí que pesa." and then which way it lies, and it is there

#### Scenario: Solo, by the almendrón
- **GIVEN** one offline player who leaves island 3 in the floating car, with the box beside the raft
- **WHEN** they land on island 4
- **THEN** the box is on island 4, 30 to 45 dry steps from the raft site, and they have 10 Ánimo less

#### Scenario: Solo, the raft breaks up
- **GIVEN** one offline player whose raft goes to 0 with the box aboard and who swims ashore
- **WHEN** they stand on the island
- **THEN** the box is there before them, and it cost them no Ánimo

#### Scenario: Solo, the tow that failed
- **GIVEN** one offline player who leaves in a boat that tows the raft, with the box beside the raft
- **WHEN** the boat breaks up and they swim ashore
- **THEN** the box is at its far place, the row says only which way, and they lost no Ánimo for it

#### Scenario: Solo, on the last bar with an empty bag
- **GIVEN** one offline player whose box a squall took on the way to island 6 and who has no rope
- **WHEN** they land there
- **THEN** the box lies on ground the sea takes last with a rope beside it, and with that rope on it at sea it comes through the squall and the stamp is given

#### Scenario: Solo, on the buoy
- **GIVEN** one offline player whose last island is the buoy and whose box did not ride
- **WHEN** they land
- **THEN** it lies on the deck near the middle, and whoever sets out for it before the second step of the tide brings it to the raft dry

#### Scenario: Solo, by the secret cay
- **GIVEN** one offline player whose raft breaks up on the way to the secret cay
- **WHEN** they go on from the cay to the next island
- **THEN** there was no box on the cay, and there is one on the island

#### Scenario: Solo, put down after leaving it
- **GIVEN** one offline player who landed at 60 Ánimo having left the box behind, and so is at 50
- **WHEN** they close the game and go on, twice
- **THEN** they are at 50, and the box is at its far place

#### Scenario: Solo, let go in a daily
- **GIVEN** one offline Médico in a day's trip, caught ashore on island 3 with the box 10 steps from the raft
- **WHEN** Rodríguez lets them go on that island
- **THEN** the box is where it was, there is one, and it cost no Ánimo

#### Scenario: Everywhere it can lie
- **GIVEN** 400 islands of each family and of each drawing, with their raft sites
- **WHEN** the box is laid on each as if it had come by itself
- **THEN** each has one place for it, and a walker who never touches water gets from it to the raft at high tide

#### Scenario: Two rafts
- **GIVEN** a party of four that leaves an island on two rafts, with the box on the first, which breaks up
- **WHEN** both crossings end on the same island
- **THEN** the box waits at its far place, there is one, and nobody lost Ánimo

### Requirement: The box at sea
On the deck the box SHALL be as Felo's thing is ("The big thing on the deck" and "Tied, held or gone" of `crossing`, "The big thing on every peer" of `coop-networking`): the same place, the same rope of 1.5 s, the same choice in a swell between the thing and the raft, the same loss of a loose one, the same way ashore beside a raft in tow. It differs in this. It has no use of its own, so its point offers only the rope and the hold. What it loses it does not lose for good ("The box that gets there first"). Its rope holds for one crossing: as the raft comes ashore with the box, the rope goes back into the bag of whoever tied it, or on the sand beside the box when it does not fit or they are not there, and is not drawn on it ashore, so on each crossing somebody ties it again and it costs nothing but the seconds. Its rope and Felo's thing's are two, and neither touches the other's. Nothing else that is said, written, bought or drawn of Felo's thing SHALL be of the box: no line of "The big thing in the libreta", no buyer, no news, no picture at the end. No searchlight, cutter or shark makes anything of it. A squall takes a loose one, and hits the raft as it does without a box.

Once in each crossing that it rides, with nothing called, it SHALL cluck. On the third of them in the run the row SHALL say with it one line for what is inside, which hints and does not tell; the same for every rider. With exactly 1 player, offline: the lone rider ties it in a quiet moment, or in a swell chooses.

#### Scenario: Solo, tied
- **GIVEN** one offline rider with a rope and the box loose on the deck
- **WHEN** they hold at it for 1.5 s, cross a swell and a squall at the lashings and come ashore
- **THEN** the box is ashore beside the raft, the raft took what it takes without a box, and the rope is in their bag

#### Scenario: Solo, no rope
- **GIVEN** one offline rider with no rope and a swell called
- **WHEN** they hold on at the lashings
- **THEN** the box goes, the row says "Se fue la caja. Cacareando, pero flotando.", and it is on the next island

#### Scenario: Solo, with Felo's thing on the sand
- **GIVEN** one offline player who dragged the barber's chair to the raft, with the box beside it
- **WHEN** they launch
- **THEN** the chair rides, the prompt had said that the box stays and stings, and they land with 10 Ánimo less and the box ahead of them

#### Scenario: Solo, the chair keeps its rope
- **GIVEN** one offline player who rode with the chair tied down and left the box behind
- **WHEN** they launch again with the chair
- **THEN** the chair is still tied

#### Scenario: Solo, in tow
- **GIVEN** one offline player who leaves island 3 in a boat that tows the raft, with the box beside the raft
- **WHEN** they land on island 4
- **THEN** the box lies by the raft there, and they lost no Ánimo

#### Scenario: Solo, a hint
- **GIVEN** one offline rider on the third crossing with the box aboard, on a number that deals `gallo`
- **WHEN** nothing is called and it clucks
- **THEN** the row says "Son las cinco de la mañana en algún lado: la caja cantó.", and it is said on no other crossing
