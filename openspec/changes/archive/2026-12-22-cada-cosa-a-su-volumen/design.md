# Design: cada-cosa-a-su-volumen

## Reference games

- **Shattered Pixel Dungeon** (`WndSettings.java`: `AudioTab`, `optMusic`, `optSFX`): music and effects each have a slider and a mute. Borrowed: music apart from effects, in the settings the title and a run share. Added: the ambience, which that game does not have and which here covers the motors and steps a player listens for.
- **DCSS** and **Brogue CE** have no mixer of their own that we found; DCSS plays the sounds a player sets up.
- **Don't Starve Together**: nothing here rests on it.

## Decisions

**D1. One writer for the buses.** A death moment lowers the buses for a beat, and it used to write their volume itself. The player's levels would have been undone by the first fall. `AudioBuses` now holds both and writes their sum.

**D2. Warnings stay effects.** The patrol motor, the drone, the plane and the jet ski loop, but they are on Efectos, as before: turning the sea down makes them clearer.

**D3. The radios are music.** They play tunes all day long, and they are what someone who turns the music off does not want to hear. The arrival's and the loss's short tunes stay effects: they say that something happened.

**D4. "General" in both windows.** "Volumen" in Ajustes is one step away and most players want nothing else. The new window repeats it as "General", since the other three are parts of it.
