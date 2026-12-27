## ADDED Requirements

### Requirement: Whoever goes down lets go of the work
A player who goes down (alone, into a last stand), is taken captive or dies SHALL let go of any build, mend or fitting they were working, as of a craft at the bench. What was done of it SHALL stay done and what was put in SHALL stay in, on every peer. It SHALL NOT go on again by itself when they are up: one press by them or by anybody else goes on with it.

#### Scenario: Solo, a last stand beside the raft
- **GIVEN** one offline player three seconds into the 10 s mend of a raft
- **WHEN** they fall into a last stand beside it and lie there for 10 s
- **THEN** the mend stands at three seconds, and the raft is as worn as it was
- **AND** on their feet again with a drink, one press finishes it in the seven that are left

#### Scenario: A friend takes it up
- **GIVEN** a player who goes down with a fitting half done
- **WHEN** a friend beside the raft presses interact on it
- **THEN** it goes on from the half

### Requirement: What carries a player turns nobody round
The side a player faces, for what they set down and for a flare they throw, SHALL be the way they last walked or swam by themselves (down before they ever did). What carries them SHALL NOT change it: the push of the weather on whoever stands in it, the current under one with no strength left to swim, a friend who drags them. Nor does it count as a step for the apuntes: whoever stands still in the wind can watch an animal from there.

#### Scenario: Solo in the hurricane
- **GIVEN** one offline player out in the hurricane, whose wind blows to the left, who walked right and stands still
- **WHEN** they set a stack down
- **THEN** it lies on their right, where they look

#### Scenario: Solo, adrift
- **GIVEN** one offline player who swam left to a beach 4 tiles off with a flare, and whose energy ran out in deep water, where the current goes right
- **WHEN** they throw the flare
- **THEN** it lands on the beach they look at

#### Scenario: Dragged
- **GIVEN** a player who walked right, went down and was dragged to the left by a friend
- **WHEN** they are up again and set a stack down
- **THEN** it lies on their right

### Requirement: What a bench placed lands on every peer
A client that saw a build placed at a bench under way SHALL see what it became land squashed in the ring of dust and spring back, as the host does ("A finished build puffs and lands"), when the structure reaches it while the dust lasts. One who joins later SHALL see it stand.

#### Scenario: A guest by the rain catcher
- **GIVEN** a host and a client who watches the host's player build a rain catcher
- **WHEN** it is done
- **THEN** on both screens a ring of dust opens and the catcher lands in it

#### Scenario: Solo
- **GIVEN** one offline player who finishes a rain catcher
- **WHEN** it is done
- **THEN** it lands in its dust at once

## MODIFIED Requirements

### Requirement: Thrown flare
The flare SHALL be a one-use item whose use throws it: the host takes it from the thrower and puts a burning flare where it lands, which is the farthest point that is not water on the line from the thrower `radius_tiles` along the way they last walked or swam by themselves (down before they ever did); with no such point it lands at the thrower's feet when they stand on dry ground, and when they do not the throw is refused, the flare stays with them and they read "Pa' ese lao cae al agua y se apaga. Acércate a tierra.". It burns `duration_s` (times `wet_burn_mult` as fast under a weather that puts fires out) and then goes. No more than `max_burning` burn at once; one more is refused, stays with the thrower and says so. The client sends only the use; every peer shows the flare where the host put it. One offline player throws it alone.

#### Scenario: Solo throws a flare along the beach
- **GIVEN** one offline player facing east on a beach with 14 dry tiles ahead, carrying one flare
- **WHEN** they use it
- **THEN** they carry none, a flare burns 7 tiles east of them, and after 40 s it is gone

#### Scenario: The sea ahead
- **GIVEN** the same player 2.5 tiles from the water's edge, facing it
- **WHEN** they throw
- **THEN** the flare lands on the last dry point before the water

#### Scenario: A client throws
- **GIVEN** a host and a client whose player carries a flare
- **WHEN** the client uses it
- **THEN** the host works out the landing, and both peers show the flare burning there

#### Scenario: Solo, a swimmer facing the sea
- **GIVEN** one offline player swimming with one flare, no dry ground within 7 tiles the way they face
- **WHEN** they throw it, then turn to the beach and throw it again
- **THEN** the first throw is refused with its line and the flare is still in the bag; the second lands on the beach and burns
