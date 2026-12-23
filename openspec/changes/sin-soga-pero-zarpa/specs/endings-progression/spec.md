## MODIFIED Requirements

### Requirement: Keepsakes opened by a favour
An `UNLOCK_KEEPSAKE` effect SHALL set the run flag `keepsake_<keepsake id>`. When a run ends, every peer SHALL open in its own profile, for good, each keepsake that a run flag of that form names and that the profile does not hold yet, and name it on the summary like any keepsake opened at that run's end; an id that is no keepsake opens nothing. The keepsake's own unlock still opens it too. The *Nudo del pescador* SHALL open after three crossings on the raft (under the tarp sail and on the Gulf Stream too) or when the party hands Ramón his son's photo. Solo: the one player's profile opens it.

#### Scenario: Solo, the photo opens the knot
- **GIVEN** a 1-player offline run that handed Ramón the photo, on a profile without the knot
- **WHEN** the run ends
- **THEN** the profile holds `nudo_pescador` and the summary names "Nudo del pescador"

#### Scenario: Every player of the party
- **GIVEN** a host and a client whose party handed Ramón the photo (with 1 player it is that player's profile)
- **WHEN** the run ends
- **THEN** both profiles hold the knot

#### Scenario: Solo, under sail
- **GIVEN** a 1-player offline profile with one crossing on the plain raft, one under the tarp sail and four on the turtle
- **WHEN** a run ends that crossed on the Gulf Stream
- **THEN** the profile holds `nudo_pescador`
