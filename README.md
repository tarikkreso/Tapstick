# Tapstick

Tapstick is a native macOS menu-bar app that follows your cursor with one of six pointer styles. Use it to point something out during a demo or screen share. Share the entire display to include the pointer overlay.

**[Download Tapstick for Mac (.zip)](https://github.com/tarikkreso/Tapstick/releases/latest/download/Tapstick.zip)** · Apple silicon and Intel · macOS 13 or later

## Install on Mac

1. Unzip `Tapstick.zip`, drag `Tapstick.app` into **Applications**, and try opening it.
2. If macOS says it can’t verify the developer or check the app, dismiss the alert. For the copy downloaded from the GitHub link above, open **System Settings → Privacy & Security**, scroll to **Security**, and click **Open Anyway** for Tapstick.
3. Confirm that you want to open Tapstick and authenticate if prompted. If the button has disappeared, try opening Tapstick again and return to **Privacy & Security**. [Apple’s first-launch instructions](https://support.apple.com/en-us/102445)

![Animated preview of the telescoping pointer moving across Tapstick’s Mac settings window and tapping with a ring effect](docs/images/tapstick-mac.gif)

## Pointer styles

Choose **Purple Pop** or **Pink Pop** in Settings for a glossy molded hand on a chrome shaft. Set the angle to 114° to hold it upright as shown.

![Purple and pink molded hand pointers with extended index fingers and thumbs, curled knuckles, and silver shafts](docs/images/molded-hands.png)

![Four Tapstick pointer styles, labeled Telescopic, Hand, Paw, and Arrow](docs/images/pointer-gallery.png)

![Close-up of the Hand pointer showing the index fingernail, curled fingers, shaded palm, and cuff](docs/images/hand-detail.png)

## Run the app

Settings open on first launch. Use the hand icon in the menu bar to reopen them.

| Shortcut | Action |
| --- | --- |
| Control–Option–P | Show or hide the pointer |
| Control–Option–T | Enter or exit presentation mode |

During normal use, clicks pass through to the app underneath. Presentation mode catches mouse clicks so you can tap on a slide without advancing it. The keyboard stays available. Press Control–Option–T to return to normal use.

The telescoping pointer has a rubber tip, polished steel sections, a walnut grip, and a colored collar. Set **Size** from 55% to 500% and rotate the handle with **Angle**. For example, 24° places the handle below and to the right of the tip. Set 156° for the mirror image. The pointer turns inward near display edges.

![Telescoping pointer with a rubber tip, steel shaft, and walnut grip](docs/images/telescoping-pointer.png)

Tapstick hides the macOS cursor while active and restores it when switched off or quit. To keep both visible, turn off **System cursor → Hide while Tapstick is on**. Background cursor hiding uses an optional WindowServer capability and can vary by macOS version.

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
