## MODIFIED Requirements

### Requirement: A build names its commit
A build's version SHALL be the project's number followed by the count of commits that led to it, with the commit's short hash when it is neither on main nor on `v1`, the branch where the released v1 is mended. Nobody writes it by hand, and the title shows it. A commit that is on only one of the two SHALL be refused while both say the same number, and a version SHALL lead back to its commit, on `v1` before main.

#### Scenario: The same commit twice
- **WHEN** two machines build the same commit
- **THEN** both copies show the same version

#### Scenario: Part of the history
- **GIVEN** a shallow checkout
- **WHEN** a build is asked for
- **THEN** it is refused and says how to get the rest

#### Scenario: A fix to v1
- **GIVEN** main at 1.5 and a branch `v1` with one commit more than the release 1.0.1650
- **WHEN** that commit is built
- **THEN** its version is 1.0.1651, with no hash

#### Scenario: Two lines with one number
- **GIVEN** a branch `v1` with a fix and a main that went on, both at 1.0
- **WHEN** the last commit of either is built
- **THEN** it is refused and says to raise main's number

#### Scenario: A player's report
- **GIVEN** a report that begins with 1.0.1650
- **WHEN** `build.py --which 1.0.1650` runs
- **THEN** it says the commit that copy was made of

## ADDED Requirements

### Requirement: A fix is tried against the copies players have
When the Build is asked for a copy that names older versions, it SHALL make each of them again from its commit and fail unless the new copy, opened over the older one's saves, reads the same profile and goes on with its kept run, and the two copies play a whole co-op run together, each hosting once.

#### Scenario: The player's own computer
- **GIVEN** exactly 1 player, offline, with an older copy that landed a run, spent points in Recuerdos and was closed in the middle of another
- **WHEN** they open the new copy
- **THEN** everything the older one read in the profile is read the same, and the title offers the run and goes on with it

#### Scenario: A friend who did not update
- **GIVEN** a new copy that names the older version
- **WHEN** one of them hosts and the other joins
- **THEN** they play every island to the shore, whichever hosts

#### Scenario: A first copy
- **WHEN** the Build runs with its box empty
- **THEN** no older copy is made, and the new one names nobody
