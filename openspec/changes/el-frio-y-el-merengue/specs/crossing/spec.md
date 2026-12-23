## ADDED Requirements

### Requirement: The fridge fills in a squall
In the moment a squall hits a raft that has the Russian fridge aboard and tied down, before the raft takes that hit and before anybody is thrown in, every living rider aboard SHALL get two cups of rain (data) in the bag; a cup that does not fit is drunk there and then. An untied rider has the cups and then falls in. The row says so once a crossing. A rider who was already in the water, or down, gets none. Loose, it goes over in that same moment ("Tied, held or gone") and gives nothing. A raft that leaves when the squall is already blowing gets it when that squall's own hit lands (`running_squall_grace_s`, 10 s in), and not before. Ashore it catches nothing, and it keeps no food. The fridge has no use by hand. With exactly 1 player, offline, that rider gets two.

#### Scenario: Solo, a squall with a fridge
- **GIVEN** one offline rider tied down, the fridge tied down, and an empty bag
- **WHEN** a squall hits
- **THEN** they have 2 rain cups, the raft took the squall's hit as always, and the row says "El refrigerador se llenó de lluvia. Sigue sin enfriar, pero ya brinda."

#### Scenario: Solo, a full bag
- **GIVEN** the same rider with no room in the bag and 60 of thirst
- **WHEN** the squall hits
- **THEN** their thirst is what two cups leave it at, and the bag is as it was

#### Scenario: Solo, not tied
- **GIVEN** the same rider standing with no rope on them
- **WHEN** the squall hits
- **THEN** they are in the water with 2 rain cups in the bag

#### Scenario: Four aboard
- **GIVEN** a host and three clients aboard, one of them in the water
- **WHEN** the squall hits
- **THEN** the three aboard have two cups each, and nobody else

#### Scenario: Solo, loose
- **GIVEN** one offline rider and the fridge with no rope on it
- **WHEN** a squall hits
- **THEN** the row says "Se fue el refrigerador. Allá abajo sí va a enfriar.", and there are no cups

### Requirement: What a fridge does to a landing
A raft that comes ashore with the Russian fridge aboard SHALL lose 10 more of integrity (data) to the landing than it would without it ("Lashing wear on arrival", "Lashings that hold"), whatever the players' Experiencia. That ten SHALL never take a raft from 30 or more to under 30, the least a launch asks, and SHALL take nothing from one that lands under 30 anyway. The first such landing of a run SHALL be told to every player who rode, as a page of its own on the notice row, before the fork's line where there is a fork ahead. A raft that comes in tow pays nothing for it and nothing is said: nobody rode it. A run put down on that island keeps the raft as it landed. A fridge that lies on the beach, is sold or was lost at sea costs nothing. With exactly 1 player, offline, the same.

#### Scenario: Solo, on the coast cay
- **GIVEN** one offline player whose raft ends the first crossing at 80 of 100 with the fridge aboard
- **WHEN** they land on island 2
- **THEN** the raft is at 40, and the row says "El refrigerador cayó de pie. La balsa, no tanto: se aflojó más de la cuenta."

#### Scenario: Solo, it does not finish the raft
- **GIVEN** a raft that set out at 80 of 100 and ends its crossing from island 5 at 80 with the fridge aboard, and another run's that ends it at 48
- **WHEN** each lands
- **THEN** the first is at 30, not 25, and can be launched, and the second is at 3, as it would be without a fridge

#### Scenario: Solo, told once
- **GIVEN** one offline player who has landed on island 2 with the fridge and read what it does
- **WHEN** they land on island 3 with it
- **THEN** the raft has lost ten more, and the first page of the row is the fork's

#### Scenario: Solo, sold in time
- **GIVEN** one offline player who gave the fridge to the balseros on island 3
- **WHEN** they land on island 4
- **THEN** the raft wore as any raft does

### Requirement: The cake goes tier by tier
The plaster cake SHALL have three tiers when Felo lays it. Every squall that hits a raft with the cake aboard and tied down takes one, with that tier's own line on the row, down to none; one that was already blowing as the raft left counts once, as its own hit lands. Loose, it is lost whole. How many are left SHALL be part of the thing's own state: run flags kept with the run and cleared as Felo lays it, so every peer, a joiner and a run gone on with have the same cake. With none left it is still a thing: it rides, is wanted by whoever would take it, and is landed with. Rain ashore takes none. It has no use by hand. With exactly 1 player, offline, the same.

#### Scenario: Solo, two squalls in a run
- **GIVEN** one offline player whose cake meets a squall on the crossing from island 3 and another on the Strait, tied down
- **WHEN** they land
- **THEN** it has one tier, and the row said "Se le fue un piso al cake. Quedan dos, y sigue siendo una boda." and then "Otro piso menos. Ya es el cake que toca por la libreta."

#### Scenario: Solo, put down in between
- **GIVEN** the same player, who put the run down on island 4 with two tiers left
- **WHEN** they go on with it
- **THEN** the cake beside the raft has two tiers

#### Scenario: Solo, rain on the beach
- **GIVEN** the cake beside the raft on island 2 and a squall over the island
- **WHEN** it has passed
- **THEN** the cake has the tiers it had
