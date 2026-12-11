# Design: la-herencia

## References

- **Shattered Pixel Dungeon** (`Badges.java`, `Rankings.java`, `actors/hero/Talent.java`): hero talents and levels reset every run; only badges and unlocked classes stay. Rejected for skills: §14 chose partial carry-over because first runs are lost early (run-bot novice: 0 of 20 solo).
- **Brogue CE** (`RogueMain.c`) and **DCSS** (`skills.cc`, `skill_menu.cc`): skills are per character and die with it. Borrowed: the cap, so carried skill never replaces a run's own practice; carry stops at level 3 and only practice goes past it.
- **Don't Starve Together** (wiki: Skill Tree, Crafting/Prototyping; `docs/REFERENCE_DST.md` "Skill trees", "Crafting stations"): skill points belong to the account and grow slowly; prototyped recipes are lost when the world resets. Borrowed: progress on the player's own record. Changed: our recipes taught by people stay (§14 "Recipes learned from NPCs: all"), because they are a story beat, not a station.

## Decisions

1. **"Earned this run" is measured from the run's start, computed at the end:** the larger of the carried XP (as the host clamps it) and the background's own start. No start snapshot is needed and a client computes it from its own copy.
2. **The cap is on what is carried, not on the skill.** Carry stops at 60 XP (level 3); a run's practice goes on to the skill's own cap (5 for the background's skill).
3. **One bring message** for keepsakes, XP and recipes: three messages would race the background's own; one reliable message after `request_background` arrives after the background is set, so a Pescador's own start and his carry combine the same on host and client.
4. **The host bounds, it cannot verify.** A client's profile is its own file (same call as los-recuerdos and El Recomendado): the host drops malformed rows, clamps to level 3 and teaches only recipe files. Cheating gives at most level 3 in each skill.
5. **Per-peer counting.** Each peer keeps its own player's skills from its own copy of the host's XP (Practica hears every change).
