# Proposal: mono-y-pomo

## Why

`caras-conocidas` gave Papo, Dayana and El Chino heads of their own, and left their clothes and things for later (follow-up 5.2). El Chino is the Havana hustler who sold *las tarjetas* in the park, but he still wears the generic tee and shorts every NPC wears. Papo's need is his flask: it sinks the party's Ánimo when it runs dry (`pomo_vacio`), the badge says "El pomo vacío", and his dented flask is what lies on the empty chair in *Los que llegamos*. But on screen he carries nothing. The composer already has an item layer for "the signature item (Papo's flask, one day)" (caras-conocidas D1), and nothing has used it yet.

## What Changes

- **El Chino's tracksuit.** `outfit_tracksuit` is a new outfit part: the soldiers' uniform cut (long sleeves, long trousers, shoes) recoloured into the clothing key ramp, with white trim and white sneakers. On him it reads as a purple tracksuit set under his pink cap. The tool makes it from the tracked `outfit_uniform.png` with a colour map (a new `recolours` list in `tools/art/companions.json`). So it needs no pack, and it keeps the uniform's mask, poses and rim pixel for pixel.
- **Papo's flask.** `item_flask_papo` is the first part on the item layer: a small metal flask with a dark cap, hung at his left hip. The tool draws it from rows of palette keys like his head, and it rises with the step like the belt it hangs from. It shows in every pose: standing, seated on the deck, swimming, downed and dead.
- **The looks.** `el_chino.tres` wears the tracksuit, and `papo.tres` carries the flask. Nobody else wears either.

## Capabilities

### Modified Capabilities
- `art-pass`: ADDED "A companion's own clothes and signature item".

## Impact

- Data: `assets/art/characters/parts/outfit_tracksuit.{png,tres}` and `item_flask_papo.{png,tres}` with their licence lines; `scenes/npc/looks/el_chino.tres` and `papo.tres`.
- Tool: `tools/art/companions.py` accepts `item_…` parts and builds `recolours`. It refuses a map key that is not a colour of the source, a value off the master palette, a colour mapped to itself, and a result that breaks the pose invariant. It writes nothing when any entry is refused.
- Code: one doc comment in `NpcLookData`. No rule, meter or message changes. Every peer composes the same look from the same files, so nothing is synced.
- Tests: `test_mono_y_pomo.gd` (looks, every pose, his colours, no olive, nobody else, the hip) and `test_mono_y_pomo_solo.gd` (1 player, offline, through the shell: Papo with his flask standing, in the talk panel and after he joins; El Chino in his tracksuit standing and after he joins). `test_look_parts.gd` lists the two parts. `tools/art/test_companions.py` gets `ItemTest` and `RecolourTest`.

## Out of scope

- Heads, clothes or items for companions not built yet (caras-conocidas 5.3).
- The flask on the empty chair in *Los que llegamos*, which stays in that ending's words.
- A flask that looks empty when it is dry. The badge and Ánimo already say so, and an empty flask looks the same from outside.
