## ADDED Requirements

### Requirement: The three cards on every peer
Where the lent raft floats, where the bird's nest and her gulls are and how far inland the raft lies SHALL be worked out by each peer from the run's number and the island, and never sent. Which card is on, or that none is, is the host's word (the card in the state of "The held raft on every peer"): as the party lands each peer lays the first that has room only when a raft was beached and the run was not yet marked `balsa:vino`; a joiner, or whoever lands again after a capture, lays nothing until that state comes. The host SHALL add to it whether the first words were said and since when; for the loan, whether they are out, waiting for a bite or on their way in, since when, and who sits with them; for the bird, how many things are in the nest, which gulls were told and where she is; for the bushes, how many tiles are left, how many were made by hand, whether the rollers are under it and who is pushing. It goes whole on every change, and to a joiner or a player who comes back, with everything where it stands and no line. The host alone counts the hands that push, from who holds, is within reach, on their feet and free; it takes a thing for the nest out of the bag of whoever holds and puts the fish on the sand. A hand counted SHALL stop counting when its player lets go, walks off, goes down or drops off the network. With exactly 1 player, offline, nothing is sent.

#### Scenario: Somebody joins half way down
- **GIVEN** a raft 5 tiles from its site on rollers, with the host pushing
- **WHEN** a client joins
- **THEN** they see it there and moving, read "Balsa en seco: faltan 5 pasos" on the goal row, and can push too

#### Scenario: Somebody joins after it is over
- **GIVEN** a run whose bird moved to her nest a minute ago
- **WHEN** a client joins
- **THEN** they see the raft free with no bird on it, and her in the nest

#### Scenario: A pair becomes one
- **GIVEN** a host and a client pushing by hand
- **WHEN** the client's connection is lost
- **THEN** the raft stops where it was, and the host reads that it takes two

#### Scenario: Two at the nest
- **GIVEN** two things in the nest, and a host and a client who each hold with one more
- **WHEN** the host's hold ends first
- **THEN** the nest has three, she flies, and the client keeps theirs

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player
- **WHEN** they go through each of the three cards
- **THEN** everything applies and nothing was sent to anyone
