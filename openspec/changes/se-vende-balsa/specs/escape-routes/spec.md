## ADDED Requirements

### Requirement: A raft left behind is for sale on the next island
When the party crosses to the next island by another way and the raft of the island it leaves neither sailed nor landed in tow ("A boat tows the raft"), because that way tows nothing, because somebody had the raft, or because the boat did not end the crossing whole, that raft SHALL be for sale on the next island it stands on, as it was left: its fittings, and its integrity less the wear of a landing there ("Lashing wear on arrival" of `crossing`), never below 10 (data). A raft half built, or one that sailed, is not left behind, and neither is one lost to a capture, whether the party is sent back or released further on: it is gone, as today. The man who sells it SHALL stand there from the landing whenever the party lands on that island with no raft, and not when it lands with one; the secret cay is passed over, and the raft waits for the island after it. A party sent back that reaches that island again with none finds him there again; once it was sold he does not come back for it. Only the last raft left counts, and leaving another begins the story anew, with what was told of the one before forgotten. What was in its box, on its stove and tied to it is lost, as today. It happens in every kind of run and from the first trip on, as often as a raft is left. With exactly 1 player, offline, the same.

#### Scenario: Solo leaves with the dolphins
- **GIVEN** one offline player on the mangrove with a raft at 90 of 100 and a sail on it
- **WHEN** they leave with the dolphins and land on the reef after it
- **THEN** a man on that beach sells a raft with a sail, at 90 less the wear of that landing

#### Scenario: Solo, in tow is not left
- **GIVEN** the same player, who leaves in the mended skiff
- **WHEN** they land with the raft astern
- **THEN** their raft is beached, and nobody sells anything

#### Scenario: Solo, the boat broke
- **GIVEN** one offline player towing a raft with a sail, whose boat breaks on a rock
- **WHEN** they swim ashore on the next island
- **THEN** a man on that beach sells their raft with its sail

#### Scenario: Solo, caught is not left
- **GIVEN** one offline player caught on island 3 with their raft on the beach, whose release sets them down on island 4
- **WHEN** they stand on island 4
- **THEN** nobody sells anything

#### Scenario: Solo, sent back and here again
- **GIVEN** one offline player who found their raft for sale on island 4, did not buy it, and was caught there and sent back to island 3
- **WHEN** they land on island 4 again without a raft
- **THEN** the man is there with the same raft, for its whole price

#### Scenario: A split party brings another raft
- **GIVEN** two players of whom one leaves on a turtle and the other sails a raft, with a second raft built and left on that beach
- **WHEN** they land with the raft that sailed
- **THEN** nobody sells anything

#### Scenario: Solo, half built is not left
- **GIVEN** one offline player who put four planks in the site and left with the dolphins
- **WHEN** they land
- **THEN** nobody sells anything

#### Scenario: Solo, the cay with no name
- **GIVEN** one offline player who left a raft and reaches the secret cay without one
- **WHEN** they stand on it, and then land on the island after it with no raft
- **THEN** the man is not on the secret cay, and is on the island after it

### Requirement: Buying your own raft
The raft SHALL be sold for goods worth 10 (data) by their trade value, five coconuts, paid as the seller of "The man who sells your raft" (`npcs-dialogue`) is paid: in as many goes as it takes, by any player, with no change and nothing given back. Its integrity SHALL be told before anything is given. When it is paid, the raft SHALL lie on the island's own place for one, with its fittings and its integrity, and can be mended, fitted and launched as any other; what lay in the site lies on the sand beside it first, the kit of the last bar too. While the island's raft is built he sells nothing. With exactly 1 player, offline, the same.

#### Scenario: Solo buys it
- **GIVEN** one offline player on a reef with no raft, 2 planks in the site and 5 coconuts in hand
- **WHEN** they give the five
- **THEN** their own raft lies on the site with its sail, the 2 planks lie beside it, and the man folds his sign

#### Scenario: Solo on the last bar
- **GIVEN** one offline player who lands on the last bar with no raft, where the kit lies in the site, and whose own raft is for sale at 25 of 100
- **WHEN** they pay for it
- **THEN** the raft lies on the site at 25, the kit lies beside it, and its wood and rope mend it

#### Scenario: Solo builds their own
- **GIVEN** one offline player who finishes a raft on that island with the man still there
- **WHEN** they talk to him
- **THEN** the row is dimmed and says "Ya tienes una. Con dos no se cruza más rápido."

### Requirement: A raft for sale and a run put down
Going on with a run that was put down on that island SHALL find it as at the landing, and never better than it was left. A raft that was not paid for is for sale from the start, and what was given in part counts for nothing. One that was paid for on that stay stays paid: it lies on its place no sounder than when the run was put down, and the goods are gone; and if it had already sailed, or broken, none is laid, the man is gone, and the site is as the landing leaves it, with the last bar's kit. A raft bought on an earlier island lays nothing here. The same holds for a party's run. With exactly 1 player, offline, the same.

#### Scenario: Solo, paid and put down
- **GIVEN** one offline player who paid for the raft, mended it to 80 and put the run down
- **WHEN** they go on with it
- **THEN** the raft lies on its place no sounder than it was sold, the man is gone, and the coconuts are too

#### Scenario: Solo, put down at sea
- **GIVEN** one offline player who bought the raft on the last bar, sailed it and closed the game at sea
- **WHEN** they go on with the run
- **THEN** they are on the last bar with no raft and the kit in the site, and nobody sells anything

#### Scenario: Solo, bought once, left again
- **GIVEN** one offline player who bought the raft on island 3, left it there with the dolphins, and put the run down on island 4 with the man in sight
- **WHEN** they go on with it
- **THEN** the raft is for sale on island 4 and not laid free
