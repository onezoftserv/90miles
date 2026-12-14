## ADDED Requirements

### Requirement: Caridad's beam on the final crossing
While the run flag `caridad_lamp` is set, the final crossing SHALL carry the lighthouse's beam. Every peer SHALL work it out from the run flags it holds (the host's, mirrored to every client and to a joiner), with nothing more sent:
- the Strait's current given to a vessel with less of its own is the Strait's push times the beam factor (data, 0.5): "The Gulf Stream on the final crossing" applies with that push, so riders aboard still cut it, a navigator still cancels it and a vessel with as much current of its own keeps its own; swimmers' routes keep their own;
- the opening of the final crossing gets one more page, after the others and lasting as long as each of them, saying the light behind the vessel holds the course;
- a beam sweeps the sea from beyond its south edge, on the line the vessel sails, back and forth about the north (data: period, sweep and width), pale at every hour, and through a night crossing it glints like the cutter's searchlight. The beam is drawing only.
Without the flag the final crossing is as before, and no other crossing changes. Solo: the same with one player; the flag is the one peer's.

#### Scenario: A lit raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing, with `caridad_lamp` set
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by half the drift the same raft makes in 10 s without the flag

#### Scenario: No lamp, no change
- **GIVEN** the final crossing without `caridad_lamp`
- **WHEN** it starts
- **THEN** the vessel rides the Strait's full current, the opening has its usual pages and no beam shows

#### Scenario: A client sees the same sea
- **GIVEN** a host and a client on the final crossing, the lamp lit on the host earlier in the run
- **WHEN** both work out the vessel's current
- **THEN** both give it half the Strait's push, and both draw the beam

#### Scenario: The opening says so
- **GIVEN** the final crossing with `caridad_lamp` set and an opening of two pages
- **WHEN** the crossing has run for the time of two and a half pages
- **THEN** the opening shows its beam page

#### Scenario: Only the last crossing
- **GIVEN** `caridad_lamp` set and a crossing that is not the run's last
- **WHEN** it runs
- **THEN** its current is its route's own and no beam shows
