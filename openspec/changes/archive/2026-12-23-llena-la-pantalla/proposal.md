# llena-la-pantalla

## Why

The picture was always a whole number of the screen's pixels for each of the game's. On a phone 720, 1080 or 1440 pixels tall that fills the glass. But many phones sold now are 1200 to 1344 tall: a Pixel 8 or 9 Pro, most of Xiaomi's better ones. There the picture stays at three times its size, and up to a fifth of the height is black, on a screen where the letters were small to begin with. The buttons, measured in the same pixels, are smaller than on a cheaper phone.

## What Changes

On a phone alone:

- Where the screen has a tenth or more to give over the largest whole number, the picture takes all of it, and the buttons grow with it. On a Pixel 9 Pro everything is 19 % larger; on an 8 Pro, 24 %.
- Between two whole numbers each dot keeps its own colour up to its edge, and only the one pixel of the screen that lies on the edge mixes two. On a screen this fine nobody sees it.
- Every other screen keeps the whole number it had.

## Impact

- Specs: `phone-play`.
- **Windows looks and plays the same**: its scale is `DisplayFit`'s, which does not change.
- `check_android.py` finds the buttons on such a phone too.
