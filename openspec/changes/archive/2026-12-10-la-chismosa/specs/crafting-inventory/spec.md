# Spec Delta

## ADDED Requirements

### Requirement: Carried lights and their fuel
An item named by a row of `light_tuning.tres` SHALL be a light. While a living player in play, not swimming, has it in hand in a lit phase (the night), it is lit: the host keeps it so, and spends one use of it for every `fuel_unit_s` seconds lit (times `wet_burn_mult` under a weather that puts fires out). At its last use the unit goes and its remainder item arrives (the chismosa leaves a dry chismosa; the torch leaves nothing). A light that is not in hand, or by day, is not lit and burns nothing. Only the host burns fuel; a client sees the uses through its synced inventory. One offline player carries and burns a light alone.

#### Scenario: Solo burns a chismosa dry
- **GIVEN** one offline player at night with a full chismosa (6 uses) in hand
- **WHEN** 44 s pass, then 1 s more, then 225 s more
- **THEN** it has 6 uses, then 5, then the player carries no chismosa and one dry chismosa, and no light is lit

#### Scenario: Not by day, in the bag or in the water
- **GIVEN** one offline player with a full chismosa
- **WHEN** it is day, or the lamp is not the item in hand, or the player swims
- **THEN** no light is lit and no fuel burns

### Requirement: The bidón
The bidón SHALL be an item with 4 uses and two uses of its own, both with no workbench. With a dry chismosa carried, using it takes the dry chismosa, gives a full one and spends one use. Otherwise, with one driftwood and one rag carried, using it takes both, gives a torch and spends one use. With neither it is refused and nothing is spent. At its last use the bidón is gone.

#### Scenario: Solo fills a dry lamp
- **GIVEN** one offline player with a bidón (4 uses) and a dry chismosa
- **WHEN** they use the bidón
- **THEN** they carry a chismosa with 6 uses, no dry chismosa, and the bidón has 3 uses

#### Scenario: Nothing to fill
- **GIVEN** one offline player with a bidón and nothing else
- **WHEN** they use it
- **THEN** it is refused and the bidón keeps its uses

### Requirement: Setting a light down
A lamp or torch SHALL offer "Poner": the host takes the unit in hand out of the inventory and lays it as a pick-up where the player stands, with the uses it had. Lying there in a lit phase it is lit and burns its own fuel at the same rate; dry, it is replaced by its remainder item. Picking it up gives it back with the uses left. It is refused, changing nothing, where the player stands in water. A client never lays it itself.

#### Scenario: Solo sets a lamp down and takes it back
- **GIVEN** one offline player at night whose chismosa has 4 uses
- **WHEN** they use "Poner", wait 45 s and pick it up
- **THEN** a chismosa lay lit at their feet, and they carry it again with 3 uses

### Requirement: Light recipes and the raft's lamp
The workbench SHALL list *Chismosa* (1 broken bottle, 1 rag, 15 s: a dry chismosa) and *Mechón* (1 driftwood, 1 rag, 1 dry grass, 10 s: a torch). The raft SHALL take the fitting *Farol* (1 chismosa, 1 rope): a beached raft with it is a light in a lit phase that burns no fuel, and at sea rocks and debris do 0.9 of their damage.

#### Scenario: A raft with the farol is lit at night
- **GIVEN** a beached raft whose fittings include the farol
- **WHEN** it is night
- **THEN** a light stands on the raft; without the fitting, or by day, none
