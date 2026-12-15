## ADDED Requirements

### Requirement: Keepsakes opened by a favour
An `UNLOCK_KEEPSAKE` effect SHALL set the run flag `keepsake_<keepsake id>`. When a run ends, every peer SHALL open in its own profile, for good, each keepsake that a run flag of that form names and that the profile does not hold yet, and name it on the summary like any keepsake opened at that run's end; an id that is no keepsake opens nothing. The keepsake's own unlock still opens it too. The *Nudo del pescador* SHALL open after three raft crossings or when the party hands Ramón his son's photo. Solo: the one player's profile opens it.

#### Scenario: Solo, the photo opens the knot
- **GIVEN** a 1-player offline run that handed Ramón the photo, on a profile without the knot
- **WHEN** the run ends
- **THEN** the profile holds `nudo_pescador` and the summary names "Nudo del pescador"

#### Scenario: Every player of the party
- **GIVEN** a host and a client whose party handed Ramón the photo (with 1 player it is that player's profile)
- **WHEN** the run ends
- **THEN** both profiles hold the knot

### Requirement: Ramón in the endings
Ramón's ending roles SHALL be data on his NPC: when he arrives with the party, a line on the beach of *Todos* and of *El Niño* (whose scene gains a `beach` slot after its first page) and at the pier of *Los que llegamos*; when he died, a line at the empty chair of *Los que llegamos*, and when he was left behind, another there; in *Devuelto*, while he is alive with the party (`companion_ramon_alive`), a line on the cutter's deck (a new `deck` slot after the deck page): "Al guardacostas Ramón no tiene que presentarse. «Otra vez tú, viejo». «Otra vez yo». Y le enseña la foto, por si acaso."; and in *Los que llegamos*, when the party rode his boat (`rode_with_ramon`) and he never came along (no `ramon_photo`), the mention at the pier. A slot nobody fills adds no page. Solo: a lone player who lands with him gets *Todos*.

#### Scenario: Solo, Todos with him
- **GIVEN** one offline player who lands with Ramón and lost nobody
- **WHEN** the ending is picked
- **THEN** it is *Todos* and its beach holds Ramón's line

#### Scenario: Rode his boat, never came
- **GIVEN** a run that rode La Esperanza and never handed over the photo, ending in *Los que llegamos*
- **WHEN** its pages are made
- **THEN** the pier holds the mention, and no other Ramón line shows

#### Scenario: Left on the last cay
- **GIVEN** a run whose party joined Ramón and landed without him, having lost him
- **WHEN** its pages are made
- **THEN** the ending is *Los que llegamos* and the empty chair holds his left-behind line
