## MODIFIED Requirements

### Requirement: A refused dive says why
A dive pressed with too little energy to pay for it, or while a swimmer who ran dry gets their breath back, SHALL say so on the notice row, once a press: how much it takes, or to float without swimming until the breath is back. Nothing is spent. Solo the same.

#### Scenario: Solo, too tired to dive
- **GIVEN** one offline player swimming with 8 energy
- **WHEN** they press dive
- **THEN** they stay up and read that a dive takes more strength than they have

#### Scenario: Solo, still out of breath
- **GIVEN** one offline player who ran out of energy in deep water and has 15 back
- **WHEN** they press dive
- **THEN** they stay up and read to float without swimming until they get their breath

### Requirement: The crafting list says how long the work takes
The highlighted recipe's lines SHALL end, for work of 4 s or more, with how long it takes this player as they are now ("Toma 20 s", "Takes 20 s"), and in the same line what it takes from them, from 5 points up ("Toma 20 s · Energía -10"): their tools, skill, wet hands and strength counted, as the work itself counts them; wet hands that make it longer are named ("Toma 45 s, manos mojás"). To whoever has no energy left it says so under it. A fire or a rain catcher, built where the player stands, says it too; what is built in stages does not. Solo the same.

#### Scenario: Solo, rested and worn out
- **GIVEN** a solo player at the bench with "Torcer soga" highlighted
- **WHEN** they are rested, and then with no energy left
- **THEN** it says "Toma 20 s · Energía -10" and then "Toma 80 s", with "Sin fuerzas: come o descansa." under it

#### Scenario: Solo, the first fire
- **GIVEN** a solo player at the bench whose list has just opened on "Fogata"
- **WHEN** they have no lighter, and then with one in the bag
- **THEN** it says "Toma 30 s" and no energy, since a Fogata costs none, and then nothing about time
