# Design: la-botija

## Context

`docs/ITEMS.md` (Oddities): "Botija. Blow into the emptied fuel jug at a lit fire (20 s): a bass note, morale +5 to players within 5 tiles once a day, +5 more with a Músico or the cassette present; plays no real song. Given to whoever starts the almendrón; also loot in the fishermen's houses (30%) and resort generator (50%). 'En Cuba nada se bota: se reasigna.'" `docs/LORE.md` §8: early *son* groups played bass by blowing into a botija, an earthenware jar; the game's botija is a fuel jug, a stand-in. The escape-routes spec already said starting the almendrón gives the starter a botija, but `el-almendron` (design 9) left it out because the item did not exist, and `el-caserio` and `el-hotel` left it for later.

What exists: item uses are data (`ItemUseData`: action, time, conditions, effects); `EffectData` has a limit (`ONCE_PER_DAY`, claimed per player in the run record since `el-caserio`), a radius and per-effect conditions, but `EffectApplier` lands a meter effect on the actor alone and reads no conditions for it; `ConditionCheck` reads `LIT_FIRE_NEARBY` and a party-scoped `BACKGROUND_PRESENT` over a party it is given. Noises go to the session's `WorldEvents` on the host only. Placed sounds play on each peer from state it holds (`CreatureSounds`, la-bulla), and nothing tells a peer about a noise.

## Goals / Non-Goals

**Goals:** the botija as data; morale for the players round the fire, once a day each, more with a Músico; a note every peer near it hears; its three sources; solo first.

**Non-Goals:** the cassette (not built; its half of the bonus waits for it); a tune (ITEMS.md: "plays no real song"); the botija as one of the Músico's instruments for his Sabor songs (ITEMS.md does not ask it, and a 20 s jug note is not his maracas); a botija left by a spent fuel jug (ITEMS.md names only the car and the loot); wreck and flotsam loot (another thread's tables).

## Reference games

- **Shattered Pixel Dungeon**, `items/scrolls/ScrollOfLullaby.java` `doRead`: a sound that reaches everything in the reader's view, the reader too. **Borrowed:** the note reaches every player near, the one who plays it included. **Rejected:** sleep, and a one-use item: the jug stays.
- **DCSS**, `evoke.cc` `_evoke_horn_of_geryon`: blowing an instrument is a noise (`noisy(15, you.pos())`) the monsters hear. **Borrowed:** the note is a noise on the world's bus, smaller than the guamo's 15 tiles. **Rejected:** the horn's summons.
- **Brogue CE**: no instrument or song among its items (searched `src/brogue` for flutes, horns and music). Nothing borrowed.
- **DST** (wiki "Battle Songs", the Battle Calls page): Wigfrid's songs help the players near her while she keeps singing; the song item is not used up; the same song from several singers stacks. **Borrowed:** an item played for the players round you, never used up. **Rejected:** an inspiration meter (the Músico's Sabor is ours already) and stacking: each listener's morale is once a day, so two jugs at one fire give no more.

## Decisions

**D1. The item is data.** `items/botija.tres`: ODDITY, tag CONTAINER (as the jug), weight 1 (an empty jug; the full `bidon` weighs 4), stack 1, no durability. One use, PLAY ("Tocar"), 20 s, not spent, condition `LIT_FIRE_NEARBY` within 2 tiles (the wild tobacco's reach to a fire). Effects in order: morale +5 to the players nearby within 5 tiles, limit once a day; morale +5 more to the same players, limit once a day, condition a party-scoped `BACKGROUND_PRESENT` `musico`; a noise of 8 tiles with the source `botija`. The noise is never "nothing to do" (UseOutcome tries only meter gains and cures), so a second note the same day still plays: the jug always sounds, the morale comes once. Alternative: refuse the second note as a use that changes nothing; rejected, a jug you blow and that does not sound would read as a bug.

**D2. The players nearby, for a meter effect.** `EffectApplier.apply` expands a METER_ADD whose target is `NEARBY_PLAYERS` into every living player of the actor's session within `radius_tiles` of the actor (the actor included; a body in no session is alone), and applies it to each with its own limit claim (the claim key already names the body). Only METER_ADD is expanded: no other kind used the target, and each keeps its own subject rule. Alternative: `PARTY` (every player of the session); rejected, the fire's circle is the point.

**D3. A meter effect's conditions.** The expansion reads the effect's conditions for each player it would land on, with the players nearby as the party, before that player claims the limit, as `_apply_status` reads a status's conditions; so a player who fails a condition claims nothing and is still owed that day's gain if it later holds. A Músico among the listeners therefore lifts all of them, him included; a Músico 6 tiles off lifts nobody. A plain meter effect (on the actor or a target) still reads no conditions: a content scan found none with conditions, and a test scans every `.tres` so that one given conditions fails until `_add_meter` reads them. Alternative: read them in `_add_meter` for every meter effect; rejected, a delayed effect lands through `apply_now` with no listeners to read a party condition over, so the nearby case would read the wrong party there.

**D4. The note on every screen.** `CreatureSoundTuning.noise_sound_ids` maps a noise source to a bank sound (`botija` to `botija_note`). On the host, the session listens to its own `WorldEvents.noise_made`; for a source the map names it emits `noise_heard(position, source)` and sends it to the other peers (one reliable message, host to peers, no answer); each peer's `CreatureSounds` plays the sound placed from its own player like every world cue (near level, far level, hearing distance). Alternatives: a sound on the use, played by the user's peer alone (the rest of the fire would hear nothing); a synced "playing" field on the player (a synced property for a one-second cue, and the "working on" sync belongs to another thread). The map makes a later sound for the guamo or the car's engine a data edit. The cue node itself still adds no RPC (la-bulla); the message lives on the session, which owns every host-to-peer message.

**D5. The sound.** `botija_note`, generated by `tools/audio/sfx.py` (own work): 1.4 s, a sine at 73.4 Hz with a soft triangle an octave up, slow attack, a little vibrato and a breath of low noise: a hoot, not a tune. Mix tier `cue` (world cues worth noticing).

**D6. Where it is found.** The village's third house, beside its two drums, holds one, always: a drawn island lays what it draws, and a per-glyph chance would change how every drawn island is dressed for one item; the village itself comes on about one coast cay in three, so a village botija still comes on about a third of runs against ITEMS.md's 30% of villages. The generator shed rolls one at 0.5 (`SpawnEntryData.chance`), within 2 tiles of its anchor like the drums. The almendrón's start effects add a GIVE_ITEM `botija` to the starter (`IslandRoutes` applies them at the starter on the host after the parts are spent); a full bag gets none, since the car leaves at once.

**D7. The icon.** Kitbashed from the fuel jug's icon (`bidon.png`): the same jug with its spout open (a dark mouth where the red cap was) and the cap set down beside it, so it reads as the jug with nothing left and its silhouette differs from the full jug's (the item builder refuses two icons with one silhouette); through the item builder with a hand source, black outline.

**D9. The HUD's line.** The effect line (inventory-hud "Effect line") is built "by the rules the host applies", so a nearby gain that needs a condition is said only while it holds now, read over the players near the one holding the botija; and gains of one meter at once are said together ("Ánimo +10" rather than "Ánimo +5 · Ánimo +5", which would read as a bug). A scan found no item whose use gains one meter twice at once, so no other line changes. The item card goes through the same parts with its player, so it shows what the botija is worth to them now. Alternative: a conditional part ("Ánimo +5 con un Músico"); rejected for now, it needs words per condition kind and nothing else asks for it.

**D8. No run-bot rule and no bands.** The bot does not play instruments and morale +5 once a day changes no run's odds enough to measure; the jug weighs 1 in a bag of 12 slots.

## Risks / Trade-offs

- The note's message is one more host-to-peer RPC per botija note; a note takes 20 s of holding, so it is rare. A noise with no mapped sound sends nothing.
- A late joiner hears no old note (the message is a one-shot, like every world cue's first sight).
- The village's count changes (re-pinned in its test); the standard coast cay is untouched.
