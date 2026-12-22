## Why

`docs/ISLANDS.md` (§6 and set piece 17) and `docs/CHARACTERS.md` (Ramón, El Viejo Tomás) promise a short exchange about the old dry-feet rule at the piling, with its lines already written. `el-fallo` built the board's reading and left the run flag `pilote_leido` as the hook. Nothing reads it: a player who swims out to the board with Tomás ashore never hears him claim the piling.

## What Changes

- **The exchange.** Once a player has read the piling's board, and stands within earshot (8 tiles) of Tomás or Ramón on that island, the two trade three lines over their heads, seen by every peer, once a run:
  - Tomás: "En el noventa y cinco era tocar tierra y ya. Pies secos." The reader: "Abuelo, eso se acabó en el dos mil diecisiete." Tomás: "¿Y entonces pa' qué me apuran? Yo me quedo en mi pilote."
  - Ramón, when Tomás is not on the island: "Antes, con un pie ahí arriba ya eras americano." The reader: "¿Y ahora?" Ramón: "Ahora eres un tipo parado en un pilote."
- **Ramón counts where he stands.** He waits on the last island of every run, in the party or not, so most runs with the piling can hear him.
- **It waits.** Tomás asks to stay on the bar and does not walk, and Ramón waits near the landing, so neither is beside the board: the exchange plays when the reader comes back within earshot. On each screen it also waits for the sign note, a talk or a menu to close.
- **Data.** A POI's sign may name who talks about it, in order (`PoiData.sign_talk_npcs`); the lines are the state `call_sign_<poi id>` of each one's own talk file, with the player's line among them. The content check reports a name with no such lines.
- **Solo:** the lone player is the reader and says the middle line. Nothing needs a teammate.

Out of scope: any effect on Ánimo, on Tomás's wish to stay or on the endings; the other companions; the buoy (it has no piling).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `npcs-dialogue`: ADDED "Talk about a sign that was read".
- `content-data`: ADDED "Who talks about a POI's sign".
- `coop-networking`: ADDED "A sign's exchange on every peer".

## Impact

- **Code:** new `scripts/npc/sign_talk_keeper.gd` (an `NpcRole`), made by `npc_keeper.gd`; `island_sign.gd` gains the signal `was_read`; `poi_data.gd` the field; `content_validator.gd` its check.
- **Data:** `pois/el_pilote.tres`, `dialogue/tomas_talk.tres`, `dialogue/ramon_talk.tres`.
- **Docs:** `ISLANDS.md`, `CHARACTERS.md`, `TASKS.md`.
- **Tests:** `test_pies_secos.gd`, `test_pies_secos_solo.gd` (1 player, offline), `test_pies_secos_net.gd` (host and client).
- **Balance:** none. No die, meter or island text changes, and the run bot reads no sign.
