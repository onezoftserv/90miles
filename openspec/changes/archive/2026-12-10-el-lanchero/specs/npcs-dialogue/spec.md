# Spec Delta

## ADDED Requirements

### Requirement: The boatman's dead motor
A standing NPC with a boatman file SHALL ask for parts. The file lists the item ids he accepts and how many parts fix his motor. When he is stood the host SHALL scatter the file's light parts over his island as pick-ups, each at least the file's distance from him, on cells picked from the run seed, so that the job can be done with nothing from any other island. A player who has met him and carries accepted parts hands them over with the hold; the host takes them from its own copy of that inventory and never more than the motor still needs. A heavy find of an accepted kind lying within his heavy reach SHALL be taken at the same talk and count as the file's worth in parts. When the parts given reach the number needed the motor runs, the run's tow flag is set and his lines change. The favour is the party's and is done once. One offline player does it alone with the light parts; the heavy finds are never required.

#### Scenario: Solo fixes the motor with what lies on his island
- **GIVEN** one offline player on Yoyo's island who has heard his ask and picked up 3 of the 4 scattered parts
- **WHEN** they hold interact on him
- **THEN** the 3 parts are gone, the motor runs and the run flag `lanchero_tow` is set

#### Scenario: Part of the job
- **GIVEN** the same player carrying 1 part
- **WHEN** they hold interact on him
- **THEN** he has 1 of 3, the flag is not set and his prompt is offered again when they carry another

#### Scenario: A heavy find counts for two
- **GIVEN** a wreck battery lying 2 tiles from him and a player carrying 1 spark plug
- **WHEN** they hold interact on him
- **THEN** the battery and the spark plug are gone and the motor runs

#### Scenario: A client hands over parts
- **GIVEN** a host and a client whose player carries 3 parts
- **WHEN** the client's player holds interact on him
- **THEN** the host removes the parts and every peer sees the motor fixed

### Requirement: He leaves at dusk
The boatman SHALL leave his island when dusk starts, or at once if it is already dusk or night, but never sooner than his file's minimum stay after he was stood. When the time left falls to his file's hurry time he calls once, shown over him on every peer. When he leaves, his body is removed on every peer, a notice says so, and he does not return on that island for the rest of the run. If he was given some parts but not enough, something for the trouble (his file's item) is left where he stood. Parts not handed over stay with the players. He leaves on the same clock for one player as for four.

#### Scenario: Solo runs out of time
- **GIVEN** one offline player who gave him 1 part, with 61 s to dusk and his minimum stay over
- **WHEN** 1 s passes, and then 60 more
- **THEN** he calls once to hurry at the first; after the rest he is gone, a rope lies where he stood and the tow flag is not set

#### Scenario: Landing at dusk
- **GIVEN** the party lands on his island at night
- **WHEN** 149 s pass
- **THEN** he is still there; one second later he leaves
