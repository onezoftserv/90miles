## ADDED Requirements

### Requirement: What can be made, in the libreta
Ashore, the libreta page SHALL list, under what people asked, "Pa' armar donde estés" ("To make where you stand") with the ground recipes this peer's player knows, and "Pa' hacer en un banco" ("To make at a workbench") with those the bench's list offers. A recipe is listed when its list order is under 100, or when the bag holds something it uses. Each line names the recipe, what comes out when its name does not say it, have/need of each input, its tools, and what has to be in hand. What can be made now goes first and is ticked. A recipe tied to a weather is listed only in it. At sea both blocks are absent. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, an empty bag
- **GIVEN** one offline player ashore carrying nothing
- **WHEN** they open the libreta
- **THEN** the ground's list reads "· Fogatica: 0/2 Madera de la costa, 0/1 Yesca." and the bench's names the fire, the rain catcher and the two ropes

#### Scenario: Solo, the bag brings the rest
- **GIVEN** that player with a rope in the bag
- **WHEN** they open the libreta
- **THEN** the nasa is listed with the wood it lacks and "1/1 Soga en la mano", and once the wood is carried it goes first, ticked

#### Scenario: At sea
- **GIVEN** a player on a crossing
- **WHEN** they open the libreta
- **THEN** neither list is there
