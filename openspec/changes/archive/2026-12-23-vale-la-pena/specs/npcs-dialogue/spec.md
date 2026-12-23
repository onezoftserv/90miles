## ADDED Requirements

### Requirement: What a companion gives
Every companion SHALL give the party something a player can feel, held as data in its companion block, and the same with exactly one player:

- **Papo** aboard SHALL plug the shared deck's oldest open leak 4 s after it opens, with nobody pressing (each later one 4 s after he is done with the last), and the landing's wear on the raft SHALL be ×0.6 (crossing "Lashing wear on arrival"). He still builds and mends twice as fast.
- **Dayana** SHALL give 0.1 health a second to a living player who is up within her 6 tiles, and **Doctor Alfredo** 0.2; the best one near counts, on top of what the player mends by themself and at no cost in food. A resting player gains the night's rest instead, never both. They still heal the night's rest.
- **Ramón** SHALL bring a pescado salao or a coconut, **Yusnavy** a coconut, **Marisol** two, and **Yunior** a driftwood, a coconut, nails, a rag, a coconut or a rope, in turns ("What a companion brings").
- **El Chino**'s patrols that take longer to spot a player, **Tania**'s forecast of the boat and her second found page, **Yusnavy**'s stones and rope, **Tomás**'s routes and **Alfredo**'s plants SHALL stay as they are.

#### Scenario: Solo, Papo and the leak
- **GIVEN** one offline player on a raft with Papo aboard
- **WHEN** debris opens a leak and nobody touches it for 5 s
- **THEN** the leak is plugged

#### Scenario: Solo, a leak without him
- **GIVEN** the same crossing with Papo left ashore
- **WHEN** nobody touches the leak for 5 s
- **THEN** it is still open

#### Scenario: Solo, up beside the nurse
- **GIVEN** one offline player at 50 health, up, hungry, a tile from Dayana
- **WHEN** 20 s pass
- **THEN** they have gained 2 from her, and twenty tiles from her they would have gained nothing from her

### Requirement: What a companion brings
A companion whose block names things it brings SHALL, on the host, toss one of them (as many as its block says, one unless it does) to the nearest living player standing on dry ground within 4 tiles, 45 s after it stands on an island with its badge asking for nothing, or for nothing but a refill of a dry flask, and another each 180 s after that (Marisol 300 s), six an island at the most. The time SHALL not run while it asks for anything else (thirst, hunger, a cure, its health). Every peer SHALL see the thing fly from the companion to the player's feet, where it is a pick-up like any other. The run's claims SHALL remember each one by the island's number and its turn, so an island begun again or a run gone on with gives none of them a second time. The things SHALL come in the block's order, beginning at the island's number. With exactly one player offline it works the same.

#### Scenario: Solo, one as an island begins and another on a long stay
- **GIVEN** one offline player with Yusnavy beside them, his flask full
- **WHEN** 45 s pass, and then 180 s more with him looked after
- **THEN** one coconut flies to the player's feet, then another, and never more than six on that island

#### Scenario: Solo, first things first
- **GIVEN** one offline player with a thirsty Yusnavy, his flask dry
- **WHEN** 50 s pass
- **THEN** he brings nothing, and once he has been given a drink he does

### Requirement: Taking one along does not cost the run
The run bot SHALL be able to travel with companions (`--companions=<id>[:<island>],...`), handing them drinks, food and cures out of its own bag as their badges ask, through the same path a player's hold takes. Over the same seeds, the careful player alone with any one companion from the first island SHALL win within 10 points of the same player with nobody.

#### Scenario: Papo along
- **GIVEN** the careful player alone (`--policies=attentive --sight=11 --party=1`) on seeds 1 to 40
- **WHEN** the table is run with nobody and with `--companions=papo`
- **THEN** the two win rates are within 10 points
