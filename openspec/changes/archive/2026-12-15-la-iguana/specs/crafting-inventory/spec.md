# Spec Delta

## ADDED Requirements

### Requirement: Raw iguana
Raw iguana (`iguana_raw`, the iguana's loot) SHALL be a food eaten in 2 s for 20 hunger (and the meal's energy), with the same 30% chance as raw hutía of poison that takes 20 health over 30 s. It weighs 1, stacks by 2, and cooks into cooked iguana (35 hunger, `docs/ITEMS.md`) in 25 s at a fire, so cooking it needs no recipe. The pot takes it as meat, as it takes raw hutía. A solo player catches, cooks and eats it alone.

#### Scenario: Solo, raw or roasted
- **GIVEN** one offline player holding 2 raw iguanas
- **WHEN** they eat one raw, and the other's cooking is read
- **THEN** the first gives 20 hunger with a 30% chance of the poison, and the other cooks into cooked iguana in 25 s at a fire, which gives 35 hunger and never poisons

#### Scenario: Into the pot
- **GIVEN** a pot on a lit fire and one offline player with a raw iguana in hand
- **WHEN** they press
- **THEN** the iguana goes in with the cook tag meat, as raw hutía does
