## ADDED Requirements

### Requirement: A copy for an Android phone
The build tool SHALL make an Android program from a commit, with the same version as the Windows copy of that commit, a code that grows with each commit of main and is never higher in a copy made off main, and a signature made with a key given from outside. No key SHALL be in the repository. A copy made to be tried SHALL say on screen how fast it goes and the last error, if there was one.

#### Scenario: No key
- **WHEN** the copy is asked for and no key is given
- **THEN** it is refused and says what is missing

#### Scenario: From a branch to main
- **GIVEN** a phone with a copy made from a branch, whose commits reach main as one
- **WHEN** the next copy of main is opened on it
- **THEN** the phone takes it over the old one and the run is still there

### Requirement: The Android program is played
A pull request that touches what only a phone uses SHALL have the program built, installed on an emulated phone and played by fingers: the title, a name written with the phone's keyboard, a run, the back gesture, leaving the app and returning, and going on with the run after the phone ended it. A name not written, a stick that walks nobody, a run that is lost, and any script or engine error SHALL fail it. Other pull requests SHALL NOT wait for it.

#### Scenario: Another kind of change
- **WHEN** a pull request changes an island
- **THEN** no Android program is built
