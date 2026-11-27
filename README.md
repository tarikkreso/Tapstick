# Tapstick

Tapstick is a native macOS menu-bar app that follows your cursor with a telescoping presentation pointer, hand, paw, or arrow. Use it to point something out during a demo or screen share. Share the entire display to include the pointer overlay.

![Telescoping pointer with a rubber tip, steel shaft, and walnut grip](docs/images/telescoping-pointer.png)

## Run the app

Download `Tapstick.zip` from [Releases](https://github.com/tarikkreso/Tapstick/releases), unzip it, and open Tapstick. Settings open on first launch. Use the hand icon in the menu bar to reopen them.

| Shortcut | Action |
| --- | --- |
| Control–Option–P | Show or hide the pointer |
| Control–Option–T | Enter or exit presentation mode |

During normal use, clicks pass through to the app underneath. Presentation mode catches mouse clicks so you can tap on a slide without advancing it. The keyboard stays available. Press Control–Option–T to return to normal use.

The telescoping pointer has a rubber tip, polished steel sections, a walnut grip, and a colored collar. Adjust the pointer size, color, and tap energy in Settings.

After-click effects stay where you clicked as you move the pointer. Choose Ring, Double ripple, Sparks, Focus brackets, Confetti, or Off. Set the animation duration from 0.20 to 1.20 seconds.

![Pointer showing Double ripple, Sparks, and Confetti effects from left to right](docs/images/pointer-click-effects.png)

Choose a built-in sound or load a local audio file.

## Build from source

With Xcode and its macOS SDK installed, run:

```sh
./build.sh
open build/Tapstick.app
```

The build script produces a universal app for Apple silicon and Intel targeting macOS 13 or later. It signs the bundle locally. The downloadable build is ad-hoc signed and has no Apple notarization.
