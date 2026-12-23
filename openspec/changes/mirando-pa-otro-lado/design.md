## Decisions

1. **The shell remembers whether the window has the focus** from the two notices Godot sends, and asks the run's menu to open once a solo run stands. Asking the window itself (`is_window_focused`) was rejected: a game opened behind another window, which never had the focus, would begin every run stopped, and so would every test.
2. **`PauseMenu.pause_alone` decides, as it does when a run is left**: nothing opens in co-op, over a screen or over a run that is over.
3. **The drawn player frees its own loose parts as it goes.** Making those parts later, in `_ready`, was rejected: other code reads them from the first moment.

## Reference games

Read in their sources: Shattered Pixel Dungeon stops its music when the desktop window loses the focus (`DesktopWindowListener.focusLost`) and saves the game when the phone puts it away (`GameScene.onPause`); its world takes turns, so nothing passes meanwhile, and neither does it in Brogue CE or DCSS. None of them has this problem to solve. For Don't Starve no reliable word was found of what it does when its window loses the focus. The rule here is the game's own, from `el-mando-entero`; this only closes a gap in it.
