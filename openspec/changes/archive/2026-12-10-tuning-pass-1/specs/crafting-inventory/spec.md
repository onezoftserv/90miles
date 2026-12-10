# Spec Delta

## MODIFIED Requirements

### Requirement: Pick-up
Items on the ground SHALL be picked up through the player-movement interaction (nearest interactable within 1 tile, instant unless the pick-up has a harvest hold or the item is concealed: an item whose concealment radius is above 0 takes the secret tuning's concealed pick-up hold, 1.5 s today, secret-cay). A harvest hold is set by the host when it lays the pick-up, from `crafting_tuning.tres` `harvest_hold_s`, by the pick-up's set ("group") or, first, by "group/item id": a lobster out of its trap 5 s, rope cut off a trap 3 s, a plank off the empty raft 3 s and its rope 4 s, driftwood dragged off the far rocks 3 s, a bunch in the sea grape thicket 1.5 s. A set that is not named has no hold: the beach's driftwood, the flotsam line, the seep's cups, the dry grass and everything on the sandbar and the coast cay are a press. The hold travels with the pick-up to every peer (at most 30 s is accepted), so the HUD's ring shows it; a pick-up put back after a squall or at dawn keeps it. A concealed item with a harvest hold takes the longer of the two. The host applies the pick-up; if the inventory cannot take the item it stays on the ground. Items with pick-up disabled cannot be picked up. Pick-up effects of the item apply to the player who took it. With exactly 1 player every hold is worked alone.

#### Scenario: Solo pick-up
- GIVEN one offline player next to driftwood on the ground
- WHEN they press interact
- THEN the driftwood is in their inventory

#### Scenario: Solo pick-up of a concealed item
- **GIVEN** one offline player within 1 tile of the concealed map, with room in their inventory
- **WHEN** they press interact once, then hold it for 1.5 s
- **THEN** the map is still on the ground after the press and in their inventory after the hold

#### Scenario: Solo lobster out of its trap
- **GIVEN** a 1-player reef, offline, the player standing on a trap's lobster with room in their inventory
- **WHEN** they hold interact for 4.5 s, then 0.8 s more
- **THEN** the lobster is still in the trap after 4.5 s and in their inventory after the rest

#### Scenario: Solo first islands have no hold
- **GIVEN** a 1-player sandbar and a 1-player coast cay
- **WHEN** their pick-ups are laid
- **THEN** every pick-up that is not concealed is taken with a press

### Requirement: Using items
An item's use SHALL check every condition of that `ItemUseData`, apply its effects in order and, if it spends a use, take one use (removing the item at 0 uses and adding its remainder item). A failed condition stops the use without spending anything. A coconut opened with a blade (its first use, 2 s) gives thirst +15, hunger +5 and, as a meal, energy +10, and spends one use of the blade; a coconut cracked without one (its third use, 6 s, no condition, on oneself only) gives thirst +10 and nothing else, and spends no tool. A rain cup gives thirst +25. The use's `time_s` belongs to the caller (the UI holds the button); effects apply when the host receives the use.

#### Scenario: Opening a coconut needs a blade
- GIVEN a solo player holding a coconut and no item with the open-coconut capability
- WHEN they try its first use
- THEN nothing happens and they still hold the coconut; with a knife they drink it, gain thirst +15 and hunger +5 and energy +10, the coconut is gone and the knife has one use less

#### Scenario: Drinking a rain cup
- GIVEN a player with thirst 50 holding a rain cup
- WHEN they drink it
- THEN thirst is 75 and the cup is gone

#### Scenario: Solo cracks a coconut with no knife
- **GIVEN** a solo player, offline, at thirst 40 and hunger 40 holding a coconut and no blade
- **WHEN** the coconut's third use reaches the host
- **THEN** thirst is 50, hunger is 40 and the coconut is gone

#### Scenario: Four players and one knife
- **GIVEN** a 4-player party with one knife and a coconut each
- **WHEN** the three players without the knife use their coconut
- **THEN** each gains thirst +10 without waiting for the knife, and the knife's holder gains +15 and a meal
