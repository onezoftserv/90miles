# Design: la-habladera

*La habladera* is the talk that never stops: on the porch, in the queue, on the raft.

## Decisions (each with its reason)

- **D1 Instruments, not voices.** Voices are v3's (owner, 2026-12-22). An instrument needs no language, so one set of files says the Spanish and the English, and it is a joke by itself: the official is a tuba.
- **D2 A note a syllable, made from the text.** The other way was to record a few mumbled phrases a person. They repeat (the audit's first complaint), they do not fit a line of three words and one of thirty, and a press on the key would have to cut them. Notes from the text always fit, always end with the line, and say a question like a question.
- **D3 Vowels are the takes.** A plunger over a trombone says "ua", "ue", "ui" by where it opens. So each instrument is rendered five times, its mouth open on each vowel, and `Habladera` picks the take by the letter. The bank already held takes (`las-tomas`); a voice asks for one by number.
- **D4 A pentatonic.** Notes picked freely over the island's music clash. Five notes from the person's own, major, or minor for the sore moods, never do for long, and a sentence that ends on its first note sounds finished.
- **D5 No dice.** The tune comes from a hash of the line, so a line is said the same way each time, on every peer, and a test can say what it should be.
- **D6 About eight notes a second.** The panel shows 40 letters a second, which is some 17 syllables: a mosquito. A note at least five letters after the last is as fast as somebody quick talks.
- **D7 The panel says it all, a head says eight notes.** `el-griterio` turned down a voice for every bubble: "too much on a crowded cay". So over a head only the start and the ending are said, three people at most at once, quieter the further they are, and the player's own complaints 2 dB under the rest.
- **D8 The mood was already written.** Every line has carried an emotion since the first dialogue file, for the v3 grunts. It now moves the tune: 252 lines are marked as jokes, and about half of the jokes end in a short laugh. Not all: who laughs at every joke of their own is tiresome.
- **D9 A volume of its own.** Many people like this kind of talk and some cannot stand it, and lowering the effects to be rid of it would hide the warnings. "Voces" goes to 0 %. The v3 voices will use the same bus.
- **D10 The cast.** By character, and so that two who meet do not sound alike: the president of the Comité on the corneta china everybody hears three doors down; the inspector on a pompous bassoon and the doctor on the same one, higher and kinder; the black market on a saxophone; the grandmother and the old fisherman on harmonicas; the boy on an ocarina; El Loco and the lady of the cay on a comb and paper; the captain on a tuba, because he quotes the rules, and the mechanic on a lower one because he is big. The drowned man says nothing.
- **D11 Synthesised apart from the band.** `habla.py` borrows nothing from `band.py`, so a change to the music's trumpet does not make every person's files stale.

## Reference games

- **Don't Starve Together** (wiki "Characters/DST", "Wilson", "Wendy"): each character is "voiced" by an instrument, and its developers name two older ideas behind it, a cartoon schoolteacher heard as a trombone and a musical tale where each animal is an instrument. Borrowed: the idea, and that somebody may say nothing. Rejected: its pairings (none of its characters' instruments is given to a player here), and a voice that is one long mumble whatever the line says: ours follows the text.
- **Shattered Pixel Dungeon** (`Ghost.java`: `Sample.INSTANCE.play(Assets.Sounds.GHOST)` as it speaks; `Imp.java`, `RatKing.java`: `yell(...)`, text alone): one sound for one speaker. Rejected as too little for 30 people.
- **Brogue CE** and **Dungeon Crawl Stone Soup** (`reference/`): speech is text in the log. DCSS's shouts are data by kind of creature, which `el-griterio` borrowed; the instrument on `NpcData` and `CreatureData` goes on from there.

## Solo

Everything here is heard by one offline player: the panel, the calls, their own lines. Quick calls are for company, and need no other peer to be tested.

## Risks

- **Nobody has listened yet.** What is measured: every syllable's loudness, length, clean start and end, and that an "i" is brighter than a "u" on each instrument. The owner gets a clip with the change.
- **It may tire.** The volume is one answer; `call_notes`, `most_at_once` and `bubble_db` are the others, all in `habladera_tuning.tres`.
