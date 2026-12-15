# Proposal: el-concurso

## Why

`docs/ISLANDS.md` lists seventeen set pieces. Set piece 11 is the radio contest: "Rock cave | El loco's radio picks up a Miami station giving away a prize to "the first balsero who calls"; the VHF is the only way". `docs/CONTENT_MANIFEST.md` still lists `radio_contest` among the set pieces to build. `el-canal-68` brought the Miami fisherman onto the Strait and left a follow-up in `TASKS.md`: "the drone … and the radio contest (set piece 11) can set the same flags once built". `el-dron` built the drone as a third flag. The VHF (`docs/ITEMS.md`) is found in the fishing village. It gives one call and reaches nobody short of the Keys. El Loco already says why his cave is the place for it: "¿La Florida? De noche se oye clarita. Se oye una música... y uno vendiendo colchones."

## What Changes

- **The show** (`set_pieces/radio_contest.tres`): it airs on the rocky key, in both its looks (the colony and the quarry), because both keep the radio cave. It airs on one stay in two, on dice of its own. On that stay El Loco's radio comes alive at night: from 21:00, and starting no later than 01:00, at the first moment someone is on the island. It airs once for 150 s, with music at the cave. Everyone on the island reads: "¡El radio de El Loco, sin pilas y to', cogió una emisora de Miami! «¡Premio pa'l primer balsero que llame!» El que tenga un radio de mano, que corra pa' la cueva."
- **The call**: while it is on air, a player who carries the VHF and stands at the radio in the cave holds "Llamar a la emisora" for 3 s. El Loco's antenna wire carries the call. The VHF is spent (its one call). Every player within 6 tiles of the caller gains +15 Ánimo. The host sets the run flag `pescador_concurso`, and every player reads its line: «¡Ganó el balsero del cayo! ¡Se lleva un colchón ortopédico!», and the boats on channel 68 are asked on the air to look out for them. Then the radio goes quiet.
- **Too late**: if nobody calls before the show ends, everyone on the island reads "«¡Ya tenemos ganador: una señora de Hialeah!» Ni balsera era. La señal se fue como vino." Nothing else changes.
- **The fisherman**: `pescador_concurso` is the Strait's fourth fisherman flag. A party that won the contest meets the Miami fisherman on the final crossing, as the radio, the lamp and the drone bring him (`el-canal-68`, `el-dron`).
- **Drawn and heard**: while the show is on air, the radio's dial glows in the cave mouth and notes rise from it. Both are drawn above the night, so they show in the dark. A new loop of our own (a small speaker's music over static, no song quoted, no station named, nobody speaking) is heard by distance and from its side.
- **Data, not code**: the prize is the set piece's one choice (`llamar`). It takes the VHF, sets the flag and gives Ánimo to the players nearby, all as effects. When the show may start is the piece's clock trigger, read the way `el-apagon` reads its own.
- **Run bot**: no rule (it never calls). Runs with the show and without it are measured as the same runs.
- Docs: `docs/ISLANDS.md` (set piece 11 built as), `docs/CHARACTERS.md` (the fisherman, El Loco), `docs/CONTENT_MANIFEST.md`, `TASKS.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: the radio contest at El Loco's cave.
- `crossing`: the Miami fisherman's fourth flag.
- `content-data`: the contest's data, the fisherman's flags and their lines.
- `coop-networking`: the contest on every peer.
- `audio`: the contest's music.

## Impact

- Data: `set_pieces/radio_contest.tres` and `concurso_tuning.tres` are new. `estrecho_tuning.tres` gains a fourth flag. `hud_text.tres` gains the prompt, two lines and the flag line. `sound_bank.tres` and `tools/audio` gain the loop.
- Code: `ConcursoKeeper`, `ConcursoRadio`, `ConcursoView` and `ConcursoTuning` are new, in `game/scripts/world/`. The island's furnish (`SandbarIsland`) changes. The run bot gains a report line.
- Tests: unit tests cover the data, the dice, the clock, the call's rules and the prize. A solo test plays one player through the shell on the rocky key. A co-op test covers a host and a client, the client's call, and a joiner during the show.
- No island's rows, rolls or draws change: the show has dice of its own and lays nothing.
- Archive order: `el-dron` before this change. This change's MODIFIED requirements (the fisherman, his data, the flag lines) are written over `el-dron`'s versions.
