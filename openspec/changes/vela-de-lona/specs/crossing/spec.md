# Spec Delta

## ADDED Requirements

### Requirement: Tarp sail
A raft fitted with a sail (a fitting whose data multiplies `VESSEL_CROSSING_PACE`; the *Vela de lona*, made of 1 tarp, 2 driftwood and 1 rope) SHALL leave with the sail set. While the sail is set and no squall is warned or blowing, the crossing's clock runs at the fitting's factor (1.25), on the host and on every client, so the plan's beats come sooner and the crossing ends sooner. From the squall's warning beat (or from the start, for a squall that came with the riders) to the end of its blow the sail gives nothing. A sail still set when the squall's blow lands rips: it cannot be worked again, the fitting is removed from the raft on every peer (the crossing's result and the next island's raft have no sail) and the vessel takes the rip's hit (10) on top of the squall's. A furled sail is untouched by the blow. A raft without a sail keeps its pace and has no mast. The host decides the sail's state and sends it with the crossing's play state; a client applies only a valid state and never brings a ripped sail back.

#### Scenario: Solo crosses faster under sail
- **GIVEN** one offline rider on a raft with the sail, a 60 s plan and no squall
- **WHEN** 10 s pass
- **THEN** the crossing's clock reads 12.5 s, and the crossing ends after 48 s with the sail still among the raft's fittings

#### Scenario: A set sail rips
- **GIVEN** one offline rider tied down on a raft at 100 with the toldo and the sail, a squall warned at 10 s and hitting at 20 s
- **WHEN** the rider does nothing
- **THEN** the clock runs at 1.25 until the warning and at 1 after it; at the hit the sail is ripped, the raft's fittings are the toldo alone, and its integrity is 60

### Requirement: Furling the sail
The sail SHALL be furled or set by a held action at the mast, a point on the deck: any rider aboard, tied down or not, holds it for the furl time (2 s); the prompt reads "Recoger la vela" for a set sail and "Soltar la vela" for a furled one. A swimmer cannot work it. Solo alternative: a crossing's only rider SHALL also be offered the furl where they stand, above every other job aboard, while the sail is set, a squall is warned and its blow has not landed, and the mast is out of their reach; that hold takes twice as long (4 s). With two or more riders nobody is offered it. Only the host changes the sail.

#### Scenario: Solo furls from the seat
- **GIVEN** one offline rider at the east edge of the deck on a raft with the sail set, a squall warned at 10 s and hitting at 20 s
- **WHEN** the warning has fired and they hold interact for 4 s
- **THEN** the sail is still set at 3.9 s and furled at 4 s; after the blow the sail is furled, still fitted, and the raft took only the squall's 30

#### Scenario: With a mate the mast is the station
- **GIVEN** two riders on that raft after the warning
- **WHEN** one stands at the deck's edge
- **THEN** neither is offered the furl from where they stand; the one who walks to the mast furls it with a 2 s hold

#### Scenario: Set again after the blow
- **GIVEN** one offline rider, tied down, with the sail furled, after the blow has ended
- **WHEN** they hold the mast for 2 s
- **THEN** the sail is set and the clock runs at 1.25 again
