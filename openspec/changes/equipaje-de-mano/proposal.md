> v2. The fifth of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

Twelve slots are enough for one of everything, so nobody ever leaves a thing behind. With six, the first beach already asks: the rope or the coconuts?

Taking half the bag away would be a tax and nothing else. But everybody who has ever flown with a relative knows the way round a baggage limit: you put it on. Here too. Whatever you wear is clothes and not luggage, and it comes with a pocket, so gloves, a hat, a pair of tire sandals and a life vest are four slots more, and you cross the Straits dressed like somebody going to a wedding in the snow. The other way round is the bundle, which has always been in the game and which nobody needs until now: four things in a rag, and the rag counts as one.

## What Changes

- **Six slots and not twelve.** The weight limit stays.
- **What you wear does not count, and has a pocket.** Each thing put on gives back its own slot and one more. The military belt has two already and keeps those. The strip never has more than fourteen.
- **The bundle is taught** the first time something does not fit: a rag, a rope, four things in one slot. Its recipe is not new. And once there is a raft, so is its locker, which is checked luggage and no carry-on.
- **Each garment has its line** the first time it is worn in the run, because the game does not draw it on you.
- **A squall that takes your hat takes the pocket**, and says so beforehand.
- **Friends have a bag each**, so four people carry twenty-four stacks between them, and who carries what is the conversation.
- **Solo:** the same six, and nothing in the game asks for more than five different things at once.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Equipaje de mano", "What is worn is not luggage".

## Impact

- New: `game/resources/medidas/equipaje.tres`.
- Changed: `scripts/components/inventory.gd` (the pockets of what is worn, the cap), `scripts/components/equipo.gd` (a hat that goes while the bag shrinks), `scripts/run/run_save_keeper.gd` (what is worn goes into the bag first), `scenes/ui/run_hud.gd`, `scenes/ui/worn_watch.gd` and `scenes/ui/inventory_strip.gd` (lines), the item card, `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Value over a held file: `slot_count` of `resources/crafting_tuning.tres`. Bodies already born with twelve are cut by `Inventory.fit_base()`, of `las-medidas`.
- A run without this medida changes in nothing, but for one fault mended for the belt too: a kept run whose worn thing lay past the last ordinary slot. The loop that blows a hat off is mended as well, though without the medida no hat has a pocket.
- Documents: `docs/GAME_DESIGN.md` §6 and §14, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`.
- About 540 lines: 110 of code, 260 of tests, 170 of texts, data and documents. One pull request.
