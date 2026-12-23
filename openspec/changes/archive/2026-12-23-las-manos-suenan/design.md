# Design: las-manos-suenan

*Las manos suenan*: hands make sound. Whoever has lived beside a Cuban workshop knows what is being fixed next door without looking.

## Decisions (each with its reason)

- **D1 Two kinds of work.** Work that throws chips already has its rows in `WorkFx` (a sprite that shakes, chips, a tick). Repairs only needed rows of their own there: a hammer, a saw. What throws no chips (bailing, ropes, a net) has a row in `HandSoundTuning`, by the same prompt ids, with a sound to start, one to repeat and one for the end.
- **D2 The end is only heard when it ends.** A hold let go half way has no last sound. Each peer works that out by itself: a hold that vanishes within a fifth of a second of its time was finished. A teammate's comes over the network and is given more.
- **D3 Teammates are heard working.** The row the host already sends of a teammate's hold (`WorkShown`) is enough, a little softer than one's own. Nothing new is sent.
- **D4 The bag is read, not told.** A tool that was on its last use and is nowhere in the bag broke. No message says so and none is added. A thing set down or given is remembered for a second, so it is never taken for a broken one.
- **D5 A fish has two sounds.** The slap of a fish on sand is the best news of a hungry afternoon, and it waits for the fish to be in the bag. The try that brings up nothing has a small deflating joke, the same for all four ways of failing.
- **D6 A full bag says no.** The words are already on the prompt. The sound is for the press that does nothing, so nobody presses four times.
- **D7 Diving is everybody's.** A body that goes under vanishes from the screen, and it is a rule (sharks, lightning, the patrol). A teammate should hear it.
- **D8 Repairs stop eating.** A carrier that was fed and a boat that was repaired were the same line of code, so nailing a plank munched. `RouteData.care_is_repair` already told them apart.
- **D9 Work that is not labour stays without chips.** The grave's cross, a talk, a chest: the wobble's own tests say so, and the chest has its lid here.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java`: `Assets.Sounds.MINE` on a wall, and quieter on a boulder; `Food.java`: `Assets.Sounds.EAT`; `Potion.java`: `Assets.Sounds.DRINK`; `Item.java`: `Assets.Sounds.ITEM` when a thing changes hands): borrowed, one plain sound a verb, varied a little each time. Rejected: the same sound for picking up and handing over, since with friends it matters which.
- **Brogue CE** (`Items.c`, a pack too full to pick a thing up says so in the log): borrowed, that a refusal is always told; here by ear, as the words are on the prompt already.
- **Dungeon Crawl Stone Soup** (`player.cc`: `door_open_creak`, a door that says how loudly it opened): borrowed as an idea, that what hands do has a loudness others hear. Rejected: making these sounds noise in the rules. A hammer that woke crabs would be a new rule, not a sound.
- **Don't Starve Together** (wiki "Durability"): a tool that reaches the end breaks and is gone. Borrowed: it is announced. (wiki "Fishing Rod"): the line's own sounds say when to pull. Already ours at sea (`las-tomas`, `la-balsa-suena`); on the shore the catch is a hold, so only its end speaks.

## Solo

A lone player hears their own hands, which is most of this change, with no server and no second peer. A teammate's work, dive or gift is simply never there.

## Risks

- **Too much of it.** A hammer that repeats every half second is tier "soft", with four takes and a spread of pitch.
- **A last sound by guess.** A hold interrupted in its last fifth of a second is heard as finished. The wrong sound once is cheaper than a new message.

## What the second reading changed (2026-12-22)

- Who was already asleep or under water as a player joins does not lie down or dive again: a player's first two seconds only seed (`settle_s`).
- A tool on its last use that goes into the raft's locker or the dug pit, to the guards, or overboard is not broken. The windows say when they are open (`HudHoldPanel.OPEN_GROUP`); a tool wears in too many places (a swing, a hold, a recipe, a light, the stern line) to ask each.
- The dominoes lock opened again starts from nought, and nobody turned it back: its dials are only compared while it is open.
