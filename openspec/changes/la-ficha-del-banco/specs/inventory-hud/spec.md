## ADDED Requirements

### Requirement: The list says what a recipe is for
While the crafting list is open, at a bench or at a raft, it SHALL show the highlighted recipe's description whole, in the player's language, in a window beside the list that follows the highlight. Every recipe SHALL have a description in Spanish and in English that fits the screen at either letter size. Drawing only. The same with exactly 1 player, offline.

#### Scenario: Solo, moving through the list
- **GIVEN** one offline player with the bench's list open
- **WHEN** they move the highlight from the fire to the snare
- **THEN** the window beside the list changes from the fire's words to the snare's, which name the hutía

#### Scenario: Large letters
- **GIVEN** the letters set to large
- **WHEN** the recipe with the longest words is highlighted
- **THEN** they are shown whole, beside the list and inside the screen
