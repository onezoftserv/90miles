# Proposal: la-botija

## Why

`docs/ITEMS.md` lists the botija, the emptied fuel jug the old *son* groups' bass stands in for (`docs/LORE.md` §8): blown at a lit fire it gives a bass note and a little morale to whoever sits round it, once a day. The escape-routes spec already says starting the almendrón gives the starter one, and the village houses and the resort's generator shed were drawn with a place for it, but the item was never made (`el-almendron` design 9, `el-caserio` and `el-hotel` "left for later"). It is the last loose end those three changes left, and the party's only way to lift morale together at a fire.

## What Changes

- **The botija** (`items/botija.tres`): a fuel jug with nothing left in it. Its use is *Tocar* (play): 20 s beside a lit fire (within 2 tiles), never spent. When it ends, every player within 5 tiles of the one who blew it gains 5 Ánimo (morale), once a day each, and 5 more when a Músico is among them, also once a day; the note is a noise of 8 tiles on the world's bus (the patrol and the creatures hear it as any other noise), so blowing it again the same day still sounds. Without a lit fire close by it refuses with the fire line. ITEMS.md's "+5 more with the cassette present" waits for the cassette, which is not built.
- **A meter effect for the players nearby**: an effect that adds to a meter with the target "players nearby" lands on every living player within its radius of the one who used it (that player included), each claiming its own limit; its conditions are read for each of them, with those players as the party (so "a Músico present" means among them). No shipped effect used that target for a meter before.
- **A noise with a sound is heard on every screen**: the creature cues' tuning maps noise sources to sounds; the host tells every peer the place and source of each noise that has one, and each peer plays it placed by distance and side, as the world cues are. The botija's note is the first (`botija_note`, a generated low hoot, own work).
- **Where it is found**: one lies in the third fisherman's house of the village (with the drums), the generator shed at the resort holds one half the time, and whoever starts the almendrón is handed the emptied jug (the escape-routes spec already says so). It is never in wreck or flotsam loot (those tables belong to another thread).
- An item icon (kitbashed from the fuel jug's), the docs' rows, TASKS.md.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: adds the botija and the meter effect for the players nearby.
- `audio`: adds the noise heard on every screen.
- `island-generation`: "The fishing village" holds the botija in its third house; "What the hotel holds instead of the family" puts a botija in the generator shed half the time.
- `escape-routes`: "Almendrón route": starting the car hands the starter the emptied jug, the botija.
- `inventory-hud`: "Effect line": gains of one meter at once are said together, and a gain for the players nearby that needs a condition (the Músico's 5) is said only while it holds.

## Impact

- Data: `items/botija.tres` (new), `pois/planta_electrica.tres` (a loot row at 0.5), `islands/variants/coast_cay_caserio.tres` (one glyph in the third house), `routes/almendron.tres` (a GIVE_ITEM start effect), `creature_sounds.tres` (the noise sound map), `sound_bank.tres` (the note).
- Code: `EffectApplier` (meter effects for the players nearby, their conditions), `EffectLine` (the Músico's 5 only beside him, gains of one meter summed), `CreatureSoundTuning` and `CreatureSounds` (noise sounds), `CoopSession` (one host-to-peers message per noise that has a sound).
- Art and sound: `assets/art/items/botija.png` through the item builder; `assets/audio/sfx/botija_note.wav` through `tools/audio/sfx.py`, with its mix tier, licence and credits lines.
- Tests: item, effect, sources, solo through the shell, host and client; re-pinned counts for the village, the hotel's shed, the sound bank and the item art.
- Docs: `docs/ITEMS.md`, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/LORE.md` (status table), `TASKS.md`.
