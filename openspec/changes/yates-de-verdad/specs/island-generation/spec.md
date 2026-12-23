# Spec Delta

## MODIFIED Requirements

### Requirement: Three yachts of six
A dive that spends 3 s within 2.5 tiles of the middle of a shut yacht SHALL open it: its goods go into the diver's bag and what does not fit floats up where they dive, on the host. A dive opens one yacht at most; coming up first, or swimming off to another, starts from nothing; swimming on top does nothing. The party's dives add up, and with the third yacht open the sand buries the rest for the stay. Exactly 1 player makes all three dives.

#### Scenario: Three dives alone
- **GIVEN** one offline player with 30 energy or more
- **WHEN** they dive 3.5 s at three yachts in turn
- **THEN** the three are open, their goods are the player's or afloat beside them, the other three are buried, and a fourth dive opens nothing

#### Scenario: Four divers at once
- **GIVEN** four players diving at four yachts in the same three seconds
- **WHEN** the time is up
- **THEN** three yachts are open and three are buried

#### Scenario: A solo diver beside the bow
- **GIVEN** one offline player diving two tiles from the middle of a shut yacht, beside its bow
- **WHEN** they stay down 3 s
- **THEN** its hatch is forced
