## Why

#666 taught the bars to say why they move and the offer to lie down to say what it pays. It went in on 2026-12-23 before its last corrections: three reviews had found some thirty rare cases in which the offer promised what the night did not give, or a word named the smaller of two causes. The worst: with an empty stomach before dawn "[R] Acostarte a dormir (Energía +60)" gave 10 and took 20 Salud without a word.

The same day `a-solas` made whoever is alone in a run a fifth thirstier, and the arrows beside Sed were still measured against a party's rest. The Mecánico and El Recomendado, alone, got the two arrows of a fast fall with the first minute of sun and kept them for good, in the shade and asleep, with no word beside them.

## What Changes

- **The offer is worked out by the rest's own rules** (`RestForecast`), from one change of pace to the next: a stomach that empties, a wound, rotten food, a sunk Ánimo, a fire that the rain or the last bar's flood puts out, the tide where one lies, the storm that a siesta waits out, a song, a job left at the bench, a background that empties its own stomach. Hunger has its words: "(Energía +10, Salud -20 de hambre)".
- **On a friend's screen**, which knows less than the host's, it says the worst it can be, never more than the host's.
- **The word beside a bar is the cause that takes the most**, with three new ones: "música", "sal" for sea water drunk, "tóxico" for a poison that dries. No job is blamed for a thirst or a tiredness that it does not cost, nor the insects for the player's own blows. One friend down and one fire at noon have an arrow to say their word beside.
- **Sed's arrows follow the rest of whoever is alone in the run**, and a party's from the moment somebody joins.
- **A dive refused** to a swimmer who is still getting their breath back says so.

No balance number changes.

## Capabilities

### New Capabilities

### Modified Capabilities
- `ui-shell`: "Why a meter moves", "Trend marks on the meters", "Spoken meter lines", "Rest button and hint".
- `survival-meters`: "What a night's sleep pays is said".
- `inventory-hud`: "A refused dive says why", "The crafting list says how long the work takes".

These are the texts of `por-que-se-mueve`, `al-despertar`, `lo-que-cuesta` and `la-otra-salida` with the corrections in them, so those four and `a-solas` are archived first.

## Impact

- Code: new `rest_forecast.gd`; `rest_keeper.gd`, `sleep_lines.gd`, `tide_keeper.gd`, `hurricane_keeper.gd`, `fire.gd`, `survival_meters.gd`, `meter_context.gd`, `animo_auras.gd`, `oficio.gd`, `sabor.gd`, `puntos.gd`, `meter_why.gd`, `meter_trend.gd`, `meters_hud.gd`, `run_hud.gd`, `player.gd`, `hud_text.tres`, one line of `meter_voices.tres`.
- Nothing new is sent between peers.
