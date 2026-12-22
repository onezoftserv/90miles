## ADDED Requirements

### Requirement: A copy from the source meets its builds
A copy run from the source, whose version has two numbers, SHALL be let in by a build whose version starts with them, and the other way round, when the stamp of messages and content names is the same. Two builds SHALL still have the same version.

#### Scenario: The owner hosts from the source
- **GIVEN** a host run from the source on 0.1 and a client on build 0.1.863 with the same messages and content
- **WHEN** the client joins
- **THEN** it reaches the lobby

#### Scenario: Two builds
- **GIVEN** a host on 0.1.863 and a client on 0.1.864
- **WHEN** the client joins
- **THEN** its join screen names both versions
