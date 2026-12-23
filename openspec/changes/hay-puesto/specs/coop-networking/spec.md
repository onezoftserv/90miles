## ADDED Requirements

### Requirement: The passenger on every peer
Who waits at each arrow and where he is going SHALL be worked out by each peer from the run's number, and never sent; whether he sits or stands, from the heading it already has. That he is aboard SHALL be the host's to say: with the crossing's play state, on change and with each resync, goes who he is and what his job stands at: for the pig, whether he is nervous, since when, who is scratching and how many times he has squealed; for the man who knows, his last call; for the groom, the side he paddles on. A joiner or a rider who comes back SHALL have it with the crossing, and what was said before is told to nobody as new. The host alone SHALL place the pig's moments, take a rider's hold, roll a guess, move the vessel and grade the trip; anything malformed in what is received SHALL change nothing.

A hold on the pig SHALL end when its rider lets go, goes away, falls in, is tied or drops off the network. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client scratches
- **GIVEN** a host and a client on one raft, the host at the paddle and the pig nervous
- **WHEN** the client holds at the pig for 1.5 s
- **THEN** both see him with one eye closed, both read his owner's line, only the client's Ánimo rises by 2, and nobody's falls

#### Scenario: Somebody joins at sea
- **GIVEN** a crossing with the pig aboard who has squealed once
- **WHEN** a player joins the run
- **THEN** they see the pig and his owner where the host has them, and neither the squeal nor its line comes again

#### Scenario: The rider who was scratching drops
- **GIVEN** a client who is holding at the pig
- **WHEN** their connection is lost
- **THEN** the pig is still nervous, the point is free, and the host can hold there

#### Scenario: Two rafts
- **GIVEN** a party of three who leave in two vessels by the passenger's heading
- **WHEN** the second leaves a minute after the first
- **THEN** he is aboard the first alone, and only its result names him

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player with the groom aboard
- **WHEN** they cross
- **THEN** everything is as with friends and nothing was sent to anyone
