# Proposal: el-alisio

## Why

`tarp-sail` made the trade wind (`brisa`) a weather that only follows a squall, and left "the trade wind in the phase roll by chain" for later (its tasks 4.2; `TASKS.md` under `tarp-sail`: "the trade wind on the phase roll by chain"). Three things were missing for it:

- **Nothing reads the chain.** `WeatherData` has carried `family_weights` ("chain family -> roll weight override; the only weather-weight table") and `chain_families` since the data model, and `WeatherCycle._weight` reads neither, so the phase roll is the same on the sandbar, the coast cay and the open reef. `docs/REFERENCE_DST.md` ("Seasons") asks for weather that follows where the party is through exactly these weights.
- **The roll is not repeatable.** The shared sky draws its phase rolls from an unseeded generator. That was harmless while calm was the only rolled state; a second state would make every run's mornings, and every shell test that crosses a reef, change from one run to the next, while the squall pressure is already repeatable by seed.
- **The sail's window is invisible.** The trade wind is a clear weather, so the HUD's weather window shows nothing while it blows. The sea's faster pace is the only tell. A wind that opens a route by surprise on a morning needs to say so.

## What Changes

- **The phase roll weighs by chain** (`WeatherCycle`): after `allowed_phases`, a weather with `chain_families` rolls only on those families, and `family_weights[family]` replaces `roll_weight` where it names the family. The family is the island the run is on: the host's `WeatherCycle.family_source`, wired by the shell to `IslandTravel.chain_family()` (the current island's `layout.chain_family`). With no source (standalone skies, the title, a client, which never rolls) every weather rolls at its `roll_weight` and one limited to chains rolls on none, so nothing shipped changes outside a run. `WeatherCycle.chance_of` takes the family too; the crossing's own squall chance keeps reading it with none.
- **Phase rolls repeat with the run seed**: once a run starts (`WorldSky.start_at` → `WeatherCycle.seed_rolls(run_seed)`), each phase roll draws from dice of its own, seeded by the SHA-256 of the run seed, the day, the phase and the islands reached (`WeatherCycle.roll_seed`). A cycle built with its own generator and never given a run seed keeps drawing from it.
- **The trade wind comes up some mornings on open water** (`weather/brisa.tres`): trigger `PHASE_ROLL`, `roll_weight` 0, `family_weights` {reef: 1, coast: 0.25}, `allowed_phases` [day]. Against calm's 3 it comes with a quarter of the reef's mornings, about 1 in 13 on the coast cay, and never on the first sandbar's roll; it rises at 08:00 and blows its 180 s (until 14:00), then calm. It still follows every squall, with the same effects (sails work, heat ×1, clear).
- **The window names the sail's wind** (`RunHud.refresh_weather`, `RunHud.wind_name`): while a weather in which sails work blows and no squall or forecast is shown, the weather window reads its name ("Brisa" / "Trade wind"). The rule reads `WeatherData.sails_work`, so a new wind needs no script.
- **Words**: the brisa's description and hint, the tarp sail's description and the reef chain's tarp-sail hint say the breeze also comes up some mornings out on the reef.

## Solo

Exactly one offline player is the host, so the one player's reef mornings are rolled the same way as a party's: some mornings the trade wind rises, the window reads "Brisa", and a raft with the sail fitted launches as the tarp sail with one rider. Nothing needs a teammate. `test_el_alisio_solo.gd` plays a reef morning through the real shell with one offline player and checks that the sandbar's mornings never bring it.

## Out of scope

- A wind on the dawn, dusk or night rolls, or a wind with a direction other than east.
- A wind sound on the island (the wind loop plays at sea and in squalls; `el-ambiente`'s bank would need a level for it).
- Weights for chains not built yet (mangrove, rock, lighthouse, storm, shipwreck, final): each can name the brisa in its own entry when it is built.
- Drawing the palms leaning (`Tell.PALMS_LEAN` is still read by nothing).
