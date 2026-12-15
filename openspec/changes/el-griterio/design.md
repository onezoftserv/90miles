# el-griterio: design

## D1. One more reader per peer

`WorldSounds` follows `CreatureSounds` (la-bulla D1): a node under the HUD that steps each frame, reads state this peer already holds, and seeds on first sight. It reads: the crossing this peer rides (`Crossing.swell.coming()` and `landed`, the plan's beat for its side); `CoopSession.call_shown`, which every peer already gets from `NpcKeeper.call_out` and the companions; `BoatmanKeeper.fixed_of` for each boatman on the island; each `RitePoint`'s synced `flowers` and `cross_planted`; `LightKeeper.smoke` and its `flared`; and `TradeKeeper.answered`, which fires only on the peer that asked. No RPC is added and no keeper is edited.

## D2. Voices on the data

A person's voice and pitch are on their `NpcData`, and a creature's bark on its `CreatureData`, so a new person or dog never needs a script edit. The gull colony and the fisherman's dog already had a stirred swarm sound field (noisy-nests, perro-flaco) with nothing in it; they now name one.

## D3. Placement and levels

Placement is la-bulla's (`CreatureSoundTuning.placement`): bank level near, fading to the far level at 22 tiles, nothing beyond. The swell is not placed by distance (it is the sea around the raft) but is panned 0.6 toward its side. Trade sounds are not placed: they answer this peer's own panel. A flare plays the crackle 3 dB up. Bank levels come from `tools/audio/mix.py --apply`.

## D4. The sounds

`swell_call` is a rising roar of filtered noise, `swell_crash` a heavy burst that falls away; `voice_call` four short formant syllables; `motor_catch` a pull cord, two coughs and a chug; `dog_bark` two barks; `gull_scream` three overlapping falling cries; `rite_bell` a soft bell on G with its partials; `smoke_crackle` dry pops over hiss; `trade_done` two coin clinks.

## Reference games

- **Shattered Pixel Dungeon**: shopkeepers and NPCs speak in text only; a sale plays a coin sound (`Assets.Sounds.GOLD`). Borrowed: a short coin clink when a trade goes through. Rejected: nothing else to take for voices.
- **DCSS**: monster shouts are message-log text (`shout` types like bark, scream, roar), with sound files as an optional layer keyed to text. Borrowed: one shout kind per creature as data. Rejected: keying on text.
- **Brogue CE**: has no sound; nothing borrowed.
- **Don't Starve Together**: characters "speak" in a mumbled instrument voice pitched per character, not words, and hounds announce themselves with barks before they arrive. Borrowed: one mumbled voice, pitched per person, so nothing needs translating; the swell's call before it lands, like the hound warning. Rejected: a voice line for every speech bubble (too much on a crowded cay).
