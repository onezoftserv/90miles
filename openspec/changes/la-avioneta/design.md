# Design: la-avioneta

## Context

What exists: `DroneKeeper` (a sky event as a session child, flown on every peer from the host's word), `SetPieceSites` (a set piece's place filters and its own dice), `CutterPass` and `CrossingCutter` (the cutter's beat, sweep, chase and ram), `CutterTuning.radio_flags` (a report ashore that brings the cutter to the next crossing), `CaptureScene` (a dialogue file played by the whole captured party).

## Reference games

- **DCSS**, `beam.cc`, `BEAM_SENTINEL_MARK`: a mark that hurts nobody and tells everything where you are. **Borrowed:** being seen does no harm at the time and is paid for elsewhere. **Rejected:** a mark that wears off; the plane's report waits for the next launch.
- **Shattered Pixel Dungeon**, `levels/traps/AlarmTrap.java`, `activate()`: one spot that calls everything. **Borrowed:** a notice with a known caller. **Rejected:** calling anything to the island: what comes is met at sea.
- **Brogue CE**, `Time.c`, `currentStealthRange()`: how far you are noticed depends on what you are doing. **Borrowed:** the plane reads the game's own hiding (crouched in scrub, a roof, mangrove, a dive), so nothing new is learned to avoid it. **Rejected:** a changing range.
- **DST** (wiki "Hound/DST"): a timed threat always announced by a sound that grows. **Borrowed:** the engine is heard well before the plane is overhead, and that is the whole warning. **Rejected:** a wave that must be fought.

## Decisions

**D1. Being seen is a trade.** The drone (`el-dron`) has a free yes; the plane does not. What it gives (three water pouches and two rations for one player) is about a day of food and water on islands where the reefs run dry; what it costs is the cutter, which a careful party slips by tying down. So a thirsty party walks into the open and a well-fed one hides, and both are right. The line on arrival says both halves, so nobody has to learn it by being caught.

**D2. Where and when.** Bands mid and far, from island 3, chance 0.2, once a run (the run flag `avioneta_vino`): about half the runs meet it. Never on the last island: the Strait has a last cutter of its own. By day only, 60 to 120 s after the landing at the soonest: a party that lands at night has until the morning. Weather with `patrols_in_port`, or that disables sight, grounds it, so a new weather that blinds lookouts (fog) works with no change here. It waits for a drone to leave.

**D3. Straight passes, not a circle.** It flies along a row, east or west, 9 tiles a second, 90 tiles either side of its point, and is over a player for about a second and a half. A side-on sprite then needs no turned drawings, and the way it goes away and comes back is itself the suspense. The host starts each pass and tells every client; every peer flies the same line from the same values.

**D4. What it sees.** `PlayerBody.stealth_state` is VISIBLE, out on the island, under no shelter; or a lit fire. Fires count because smoke is what a plane looks for, and so that hiding has a cost for a party that cooks. Half a second within 7 tiles: the edge of its sight is forgiving.

**D5. The drop.** Once it has seen someone its next pass is a drop, over the nearest cell to them that a player can walk to from the landing (`RouteFinds.cells`); the host lays the box's items there as it lands. Pick-ups, not a container: they work with everything that already exists (birds that steal, crabs that eat, four players sharing).

**D6. Drawing and sound.** The plane 64 px above its point over everything but the rain, its shadow on the ground, its wings rocking when it has seen someone (how a real pilot says "I see you"). Its engine is a loop on the effects bus, as the drone's: turning the ambience down must not hide a warning.

**D7. The American cutter is the same cutter.** Same window, sweep, chase and ram, so what a player learned from Rodríguez holds; its own lines, hull and scene. The beat says whose it is (`extra` + 4), so a client, a joiner and the drawing all read it from the plan and nothing else is sent. If Rodríguez would come too, only the American does.

**D8. The capture.** The American cutter cannot let the party go: that is the point of the character. She feeds them and they lose the crossing. She takes no fire sources, which is kinder than Rodríguez's outcome, and nobody can plead: a check the player always fails would be a lie. The hand-over at sea keeps one place where every capture ends, the island before.

**D9. The run bot** neither hides nor seeks it; its passes and sightings are reported. Careful solo, seeds 1 to 10 of the shipped journey, the plane pinned on every island it may stand on against pinned off: 7 of 10 reach the end either way. It was seen in 7 of the 10 (in 3 the bot was sheltered both times); seeds 7 and 9 were better for the box, seed 2 lost where it had won. The American cutter took no bot. At its real chance of one stay in five the effect is smaller still, so nothing was tuned.

**D10. The drone stays.** The old note asked for the drone to be reworked into the plane. They do different jobs (a friend at the Strait, a trade in the middle), so both stand.

## Risks

- A player who never reads the line is seen, fed and then surprised at sea. The crossing opens by saying who is looking for them.
- Numbers are provisional until a playtest.
