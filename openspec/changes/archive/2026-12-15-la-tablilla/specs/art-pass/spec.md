# Spec Delta

## ADDED Requirements

### Requirement: A companion's status drawn on its figure
A companion status MAY name an overlay frame. While the status holds, every peer SHALL draw that frame over the companion's standing figure, flipped and laid down with it, and SHALL stop drawing it when the status ends. A companion's standing figure before it joins SHALL show the overlays of its initial statuses. Dayana's broken ankle (`tobillo`) SHALL draw her splint. Drawing only: no rule changes. Solo alternative: none needed.

#### Scenario: Solo, the splint comes off with the cure
- **GIVEN** exactly one offline player who meets Dayana standing with her broken ankle
- **WHEN** she joins, and later the player splints her ankle with aloe and a rag
- **THEN** her standing figure and then her companion figure show the splint, and after the cure it is gone

#### Scenario: A client sees the same
- **GIVEN** a host and a client, and Dayana with her broken ankle in the party
- **WHEN** the host cures her
- **THEN** the client's figure of her shows the splint before and not after

#### Scenario: The splint sits on her leg
- **WHEN** the splint frame is laid over her standing frame
- **THEN** every pixel it draws is in the bottom rows of her legs and touches her figure, every colour is in the master palette, and its edges are black

### Requirement: Status overlays from a recipe
Companion status overlays SHALL be built from a text recipe of master palette colours by the companions' art tool, which needs no pack, and every run SHALL write the same bytes.

#### Scenario: The recipe rebuilds the splint
- **WHEN** the tool runs twice from the recipe
- **THEN** both runs write the tracked splint byte for byte, and a colour outside the master palette writes nothing
