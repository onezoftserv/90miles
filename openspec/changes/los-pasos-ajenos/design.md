# Design: los-pasos-ajenos

*Los pasos ajenos*: other people's steps.

## Decisions (each with its reason)

- **D1 Steps are read from places, not from states.** A peer knows where everybody is on every frame, and so does a client. Nothing new is sent. A jump of more than a tile and a half in one frame is somebody put somewhere (a landing, a rescue), and makes no step.
- **D2 Only the nearest four are heard.** A raid of two squads would be hail. The sound bank's own shortest gap keeps the four apart.
- **D3 The boots carry 13 tiles, a friend's step 8.** The boots are news: they are heard from beyond the player's lantern and before the soldier sees them. A friend's are company.
- **D4 A friend's step is the same sound as yours, 7 dB lower.** The ground is what tells: rock clacks and brush rustles for everybody. A second set of steps would only be confused with the boots.
- **D5 One boot for every ground.** What a listener in a bush needs is "it is them", at once.
- **D6 The snore waits four seconds, then comes every five to eight.** Nobody snores as they lie down. The pause keeps the listener's time, not the hurried time of a party asleep, or it would snore six times as fast. Each look has its pitch, so two sleepers are two people.
- **D7 A snore is no noise in the rules.** It would be a fair joke for the guard to hear it, and an unfair way to be caught while the screen is black.
- **D8 The crab is the same person.** Their instrument half as high again, so the table knows at once who is telling the joke. Its player hears its steps from where it stands, and not from where they died.

## Reference games

- **Shattered Pixel Dungeon** (`Hero.java`, the walk: `Assets.Sounds.STEP`, `GRASS`, `WATER`, `STURDY` by the ground, each at a pitch a few hundredths off): borrowed for everybody, one step a stride by its ground, never twice the same. Rejected: that only the hero is heard.
- **Dungeon Crawl Stone Soup** (`shout.cc` `noisy()`: a sound has a place and a loudness, and whoever is out of its reach does not hear it): borrowed, the reach by kind of walker. Rejected: steps as noise in the rules, which `StepNoise` already has for the players.
- **Brogue CE** (`Combat.c`: "you hear combat in the distance", told once a turn): borrowed as an idea, that what happens out of sight is told, but not once for each.
- **Don't Starve Together** (wiki "Hound/DST": the pack is heard before it is seen, louder as it comes): borrowed, the boots as a warning that grows.

## Solo

One offline player hears the soldiers, their companions and their own snore. Teammates are simply never there.

## Risks

- **Steps under steps.** A party of four on rock is a lot of clacks. The 7 dB and the distance keep them behind your own, and only four are ever heard.

## What the second reading changed (2026-12-22)

- A friend's step and one's own are the same sound, and a sound plays once in a tenth of a second: two people who walk side by side took each other's steps away. Others' are counted apart (`guard` in `AudioManager.play_sfx`), all of them together, so a crowd is still one step at a time.
- A friend aboard walks on the deck, as oneself, and not on sand.
