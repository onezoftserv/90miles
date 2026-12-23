## MODIFIED Requirements

### Requirement: The other balseros on every peer
The host SHALL decide where the camp stands, who is in it, the mates' trips, the pile and the robbery, and tell every peer; a client's hold on the pile is completed on the host. A joiner SHALL get the camp as it stands (its mates at their spots, the one out gathering where the host has it with what is left of its walk, its goods, robbed or not) with no line read. With one offline player nothing is sent.

#### Scenario: A client robs the camp
- **GIVEN** a host and a client on an island with the camp
- **WHEN** the client completes the hold on the pile
- **THEN** the client's bag holds the goods, both players lose 20 Ánimo and the pile is gone on both screens

#### Scenario: Solo sends nothing
- **GIVEN** one offline player on an island with the camp
- **WHEN** a mate walks and the pile is robbed
- **THEN** it all happens locally with no other peer
