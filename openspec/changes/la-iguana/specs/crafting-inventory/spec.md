# Spec Delta

## ADDED Requirements

### Requirement: Raw iguana
Raw iguana (`iguana_raw`, the iguana's loot) SHALL be a food eaten in 2 s for 20 hunger (and the meal's energy), with the same 30% chance as raw hutía of a sick spell of 30 s. It weighs 1, stacks by 2, and becomes cooked iguana (35 hunger, `docs/ITEMS.md`) after 25 s at a fire, so cooking it needs no recipe. The pot takes it as meat, as it takes raw hutía. A solo player catches, cooks and eats it alone.

#### Scenario: Solo, raw or roasted
- **GIVEN** one offline player with hunger 40 holding 2 raw iguanas, beside a lit fire
- **WHEN** they eat one raw and leave the other at the fire for 25 s
- **THEN** hunger is 60 after the first, and the second has become cooked iguana, which gives 35 hunger with no sick spell

#### Scenario: Into the pot
- **GIVEN** a pot on a lit fire and one offline player with a raw iguana in hand
- **WHEN** they press
- **THEN** the iguana goes in with the cook tag meat, as raw hutía does
