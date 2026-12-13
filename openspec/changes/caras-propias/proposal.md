# Proposal: caras-propias

## Why

`caras-conocidas` gave Papo, Dayana and El Chino heads of their own and clothing apart from the player slots. The other six companions still wear the people pack's generic heads, and five of them wear clothing that the slot rule of that change would refuse:

- **Yusnavy** (a 31-year-old pitcher) and **Tomás** (80, three crossings) wear `hair_cap`, the soldiers' olive patrol cap, so from a distance both read as a guard landing on the cay.
- **Marisol** and **Yunior** share `hair_2`, and **Tania** wears `hair_6`: a 24-year-old from Cienfuegos and a 12-year-old boy have the same hair.
- **Alfredo**, a 67-year-old doctor, wears `hair_0`, the dark spiky hair of a young player.
- **Clothing:** Marisol is drawn in the verde slot's own greens (`#99e550`, `#37946e`), Tomás's highlight is azul's base (`#5b6ee1`), Yunior's base is azul's highlight (`#639bff`), Alfredo's highlight is amarillo's white (`#ffffff`), and Tania's ramp is El Chino's, colour for colour.

`docs/CHARACTERS.md` gives each of them a trade, an age and a voice. On the island, in the talk panel (the standing frame is the portrait), seated on a deck and swimming, a player should know each one at a glance and never take them for a teammate, a soldier or another companion.

## What Changes

- **Six heads of their own** on the hair layer, drawn by the existing `tools/art/companions.py` from `tools/art/companions.json`, with no pack and no tool change:
  - `hair_yusnavy`: a navy ballplayer's cap with a white button and dark sideburns.
  - `hair_tania`: a big curly puff with a yellow band and gold studs.
  - `hair_marisol`: an orange headwrap with a yellow stripe, knotted on top.
  - `hair_alfredo`: white hair combed back from a receding hairline, and wire glasses.
  - `hair_tomas`: a wide *yarey* straw hat with a dark band, and white sideburns.
  - `hair_yunior`: a short black crop with tufts on top, their bleached tips grown out over dark roots.
- **Clothing apart from the slots** for five of them: Tania in charcoal, Marisol in pink, Alfredo in pale blue-grey, Tomás in dark green and Yunior in sky blue. Yusnavy keeps his orange. All nine companions now pass the slot rule against the four slots, the soldiers' olive and each other.
- **Data only in the game.** Six `LookPart` `.tres` beside their PNGs in `assets/art/characters/parts/`, and the six look files in `scenes/npc/looks/` point at them. No script changes. `LookComposer` finds a part by id, and `NpcLookData.frame_of` and `pose_frame_of` draw the new heads in every pose.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `art-pass`: every companion, not only the first three, wears a head of their own, and the clothing rule holds for all nine.

## Solo

Drawing only: no rule, meter or message changes, and nothing needs a teammate. One offline player meets Yunior on his coast cay drawn with his own head, and sees the same figure in the talk panel. `test_caras_propias.gd` checks the looks and plays that meeting through the real shell.

## Out of scope

- **A smaller body for Yunior.** A body sheet of his own needs pose rules per body. The lying rule moves rows 0 to 17 as the head block, so a body shortened below the head loses its chin there. That is its own change (follow-up 5.1).
- **Marisol's belly.** Seven months pregnant is a body shape, not a head (follow-up 5.2).
- **Choosing these parts in the lobby.** *Tu pinta* lists its own hairs, and a test keeps these out.

## Impact

- Art: `tools/art/companions.json`, six new part PNGs with their `.tres` and `.import` files, and the licence block in `assets/art/characters/parts/License.txt`.
- Data: the six NPC look files.
- Tests: `test_caras_propias.gd` (new), the shipped-part list in `test_look_parts.gd`, and the recipe list in `tools/art/test_companions.py`.
- Docs: `docs/CHARACTERS.md` and `TASKS.md`.
