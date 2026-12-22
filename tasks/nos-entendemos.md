## 9. Milestone G
closes: Which versions may play together, before v1 is handed out
- [x] `nos-entendemos`: which versions may play together (2026-12-22): the hello names the older releases a build may meet (none in v1), and two copies meet when they are the same release or one names the other. `build.py --meets 0.1.863` writes the name into one build

## 9. Milestone G
closes: With the first release that wants to name an older one
- [x] `nos-entendemos`: the check that says whether a release may name an older one (2026-12-22): `check.py new.zip --with old.zip` plays a whole run between the two, each hosting once, and fails when they deal different islands or set pieces
- [ ] With the first release that wants to name an older one (`docs/v2/steam.md`, "When a release may name an older one"): play the two with that check, and see that it says no when the synced properties, the version of Godot or a list sent by position changed, which it does not compare yet
