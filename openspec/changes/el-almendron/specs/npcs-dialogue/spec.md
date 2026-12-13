# Spec Delta

## ADDED Requirements

### Requirement: Boarding lines
A companion that boards a route SHALL call out the next line of its dialogue state `board_<route id>` when its dialogue has one, before its body leaves the island, so every peer sees it. Tomás has `board_almendron` ("¿En almendrón? Eso es otra cosa: los carros americanos no se hunden, los hunden."), and Marisol two lines of her own.

#### Scenario: Solo with Tomás
- **GIVEN** a 1-player run, offline, with Tomás joined on his reef cay, both beside the ready almendrón
- **WHEN** the player starts it
- **THEN** Tomás rides along and calls out his almendrón line
