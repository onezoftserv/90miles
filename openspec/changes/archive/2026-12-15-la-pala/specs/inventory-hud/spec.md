# Spec Delta

## MODIFIED Requirements

### Requirement: Ground craft and feed prompts
The interact prompt SHALL show a ground craft like any other interactable: "[E] Armar Fogatica" (verb `ground_craft` from `hud_text.tres`, the recipe's name as the target), with the hold ring filling over the recipe's time for that player, only while the local player could make it where they stand and nothing else is in reach. A ground recipe that names its own verb (`ground_prompt_id`) SHALL show that verb instead: the shovel-oar's pit reads "[E] Cavar Hueco". Over a fire burning low, a player carrying the feed item is shown "[E] Echarle leña a la candela" (verb and label `feed_fire`) in place of the put-out prompt. Both are computed on the local peer from the inventory the host synced, so a client shows them without a message of their own. A solo player's own HUD shows both.

#### Scenario: Solo sees the ground prompt
- **GIVEN** one offline player carrying 2 driftwood and 1 dry grass on open beach
- **WHEN** nothing else is within 1 tile
- **THEN** the prompt's target is the ground craft, named "Fogatica", and its hold is 12 s

#### Scenario: A client's own prompt
- **GIVEN** a client whose player was given the fogatica's inputs by the host
- **WHEN** the inventory reaches the client
- **THEN** the client's ground craft is offered to its own player

#### Scenario: A recipe's own verb
- **GIVEN** one offline player on open sand with the shovel-oar in hand
- **WHEN** nothing else is within 1 tile
- **THEN** the prompt reads "[E] Cavar Hueco" and its hold is 8 s
