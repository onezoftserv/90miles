## ADDED Requirements

### Requirement: Two knocks say a build is done
A finished build SHALL be heard as two knocks from where it stands, by each peer that sees its dust. The raft that has just come to half its work lands in dust too, and SHALL NOT knock: there is as much left to do.

#### Scenario: Solo, half a raft
- **GIVEN** one offline player who works the raft with everything in it
- **WHEN** its work passes the half, and then the whole
- **THEN** it lands in dust both times, and the two knocks are heard the second time alone
