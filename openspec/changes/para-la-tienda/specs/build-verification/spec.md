## ADDED Requirements

### Requirement: The copy for Google Play
`tools/build/build.py --for android-store` SHALL write one signed App Bundle of the last commit, with the version and code an APK of that commit has, for phones of 64 and of 32 bits. It SHALL refuse a bundle that lacks a library, does not fit memory pages of 16 KB, asks for a permission that the export settings do not, is a debug copy or is signed by nobody. The owner's key SHALL be read only by a run started by hand, and no key SHALL be in the repository.

#### Scenario: A pull request changes the export settings
- **WHEN** the workflow makes the bundle with a key thrown away afterwards
- **THEN** the bundle passes the same reading as one for the store, and the owner's key was not read

#### Scenario: A library brings a permission
- **GIVEN** a library whose manifest asks to read the phone's state
- **WHEN** the bundle is made
- **THEN** the build stops and names that permission

### Requirement: A copy for old phones
`tools/build/build.py --for android-32` SHALL write the APK for a phone whose Android is of 32 bits, with the same package, version and key as the one of 64 bits, so that the two are one game to a player.

#### Scenario: A cheap phone
- **GIVEN** exactly 1 player with a phone that refuses the copy of 64 bits
- **WHEN** they install the one of 32 bits
- **THEN** it is the same version, and plays alone with no network
