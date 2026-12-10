# Spec Delta

## ADDED Requirements

### Requirement: Cooling food
Coconut water and fruit SHALL lower Calor when eaten or drunk, by the amount their item file states, at once, through the ordinary item-use path: a coconut opened with a blade 20 (for whoever drinks it), a coconut cracked on a rock 10, a guanábana 12, a mango 10, sea grapes 4. Calor never goes below 0. A lowering of Calor counts as a change when a use is checked for doing nothing (crafting-inventory "A use that changes nothing is refused"): a fruit SHALL be usable for its cooling alone while the player has at least 1 Calor to lose, and SHALL still be refused, spending nothing, when it would change no meter and Calor is 0. Solo the same; a lone player cools themself.

#### Scenario: Solo drinks a coconut in the sun
- **GIVEN** one offline player with a knife, a coconut, thirst 50 and Calor 60
- **WHEN** they drink the coconut
- **THEN** Calor is 40 and thirst is 65

#### Scenario: Solo eats a mango only to cool down
- **GIVEN** one offline player with thirst, hunger and energy full, Calor 50 and a mango
- **WHEN** they eat it
- **THEN** the use is accepted and Calor is 40

#### Scenario: Solo has nothing to gain
- **GIVEN** the same player with Calor 0
- **WHEN** they try to eat the mango
- **THEN** the use is refused and the mango stays

#### Scenario: Calor stops at 0
- **GIVEN** one offline player with hunger 50 and Calor 5
- **WHEN** they eat a mango
- **THEN** Calor is 0
