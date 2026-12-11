# Design: el-temblor

## References

- **Don't Starve Together** (mirror `cameras/followcamera.lua` `Shake`, `ShakeAllCameras` with `CAMERASHAKE.FULL`): bosses' slams shake the camera, scaled by distance and settling over a duration. Borrowed: a short shake that settles, only on big impacts. Rejected: shakes for other players' events.
- **Shattered Pixel Dungeon** `scenes/PixelScene.java` `shake` (Camera.shake on heavy hits) and its "screen shake" setting: borrowed the setting to turn it off (ours is "Reducir destellos").
- **Brogue CE** and **DCSS**: no camera shake (turn-based ASCII); their big-hit feedback is message colour, which our hurt cues already do.

## Decisions

- Shake grows with the square of trauma, so small kicks are barely felt and big ones are strong.
- It reads the local meters' health (synced on clients), so it works for host, client and solo alike with nothing sent.
