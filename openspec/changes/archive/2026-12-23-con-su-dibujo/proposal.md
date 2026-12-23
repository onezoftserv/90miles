## Why

The owner asked for a full pass over the art, "looking at each thing by itself" (2026-12-22). The windows that open beside the player were all words:

- The crafting list put what a recipe asks for under the names, so the names ran out after eight rows, and nothing showed what a "Defensas" or a "Mechón" looks like.
- The trade, the locker, the answers, the finds and the domino lock shared one box of fixed height, mostly empty, with the picked row told by its colour alone. The locker's six slots were a list of words, and the domino lock had no dominoes.
- The answers of a talk opened at the other end of the screen from the talk.
- The item card had no picture of the item, and its story ran into its numbers.

## What Changes

- **The crafting list** (bench and raft) has two columns: thirteen names at the left, and at the right what the picked recipe makes and asks for, each beside its picture in a slot that is lit when it is carried and dark when it is short. Every recipe has a picture.
- **The windows of people and things** are as tall as what they say, with a rule under their head, a blue bar under the picked row and the keys apart at the foot. The trade shows what is paid and what comes back as two slots, the locker shows its slots, the domino lock shows dominoes with pips.
- **The answers of a talk** open where the talk's card stood, with the same portrait.
- **The item card** opens with the item's picture beside its name and weight, over a rule; what is told and not counted is in a quiet gray. The raft's prompt and list use the same gray for what the raft is.
- "Esc" and the arrow keys are written short on the drawn keys.

## Impact

- Specs: `inventory-hud`, `npcs-dialogue`, `ui-shell`, `island-generation`, `escape-routes`.
- Code: `CraftList`, `HudHoldPanel` and the panels made from it, `ItemCard`, `StripSlot`, `InputLabels`, a new `DominoFace`. Data: an icon in the recipes and offers that had no item of their own.
- Drawing only: no price, recipe, rule or message changes. The same rows in the same order answer the same keys.
