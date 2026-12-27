# Proposal: la-cama-de-verdad

## Why
Islands 3 to 6 were played as two friends in real time. The family's bed on the storm key could not be slept in: the same hold that lies a player down got them up at once. The hint to lie down through the hurricane was hidden by the hurricane's own bar, so four minutes went by with nothing to do. With a friend on the ground under the same roof the goal row still said to stay put. A talk stayed open while crabs, and then lightning, took a third of somebody's health. And water could not be handed to a friend dying of thirst, because their bag was full.

## What Changes
- The hold that lies a player down in a bed no longer gets them up; a press of its own does.
- While the hurricane blows, the hint to lie down steps under its bar.
- A friend to raise comes before the hurricane's goals while it is only announced, and while it blows when the friend is under cover and the drink is already in the bag.
- A hit ends a talk.
- A thirsty friend with no room for a cup drinks it from the hand that offers it, thrown or handed.

## Capabilities

### Modified Capabilities
- `survival-meters`: what gets somebody out of the bed.
- `ui-shell`: the hint in the hurricane, and a fallen friend in it.
- `npcs-dialogue`: a hit ends a talk.
- `coop-networking`: a full bag and a cup of water.

## Impact
`rest_keeper.gd`, `objective.gd`, `npc_talk_panel.gd`, `hand_over.gd`, `coop_session.gd` (one new call from the host, `show_sipped`), `change_floats.gd`, one new line in `hud_text.tres`. No number changes.
