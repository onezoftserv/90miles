# Design: lo-pasao-se-ve

## Reference games

- **Shattered Pixel Dungeon** (`ItemSlot.java`: `DEGRADED`, `UPGRADED`, `WARNING`): the slot colours its numbers, and the number itself says the same ("+1", "-1"). Borrowed: the colour never stands alone.
- **Brogue CE** (`Items.c`) and **DCSS**: food there does not turn in the pack in a way a slot could show. Nothing to borrow.
- **Don't Starve Together** ([Spoilage](https://dontstarve.wiki.gg/wiki/Spoilage)): the slot of a food shows its stage behind the icon, so a pack is read at a glance. Borrowed: every stack shows its stage without being picked. Rejected: a coloured ground, which is the very thing some players cannot read.

## Decisions

**D1. One wisp, two wisps.** The count tells the stage, so it reads without colour and in any light. They sit in the top right corner, the only free one: the key, the count and the worn mark have the others.

**D2. Marks are not dimmed.** A slot dims when its use would be refused. A full player still wants to know what to eat first tomorrow.

**D3. What was looked at and left.** The strip and the HUD were looked at as a player with no red or no green cones sees them. The meters have words, numbers and arrows; the clock and the crossing have words and numbers; the tide has pips and an arrow; the spot eye fills; the creatures' signs have shapes and move; the raft's arrow is yellow and a teammate's blue, which both kinds of player tell apart; unknown plants have names. Only the food and the cure stood on colour alone.
