# Moonlight Desk

Moonlight Desk is a fork of [Moonlight for iOS](https://github.com/moonlight-stream/moonlight-ios) made for working on a remote PC from an iPhone, rather than for playing games on it. It streams from [Sunshine](https://github.com/LizardByte/Sunshine) exactly as Moonlight does and adds the controls a desktop session needs.

## What it adds

* **A keyboard for desktop work.** A three finger tap shows a translucent keyboard over the stream. It has a row of desktop keys (Esc, Tab, Ctrl, Alt, Win, Fn), a symbols layer with the characters used in code, and a function key layer. Modifiers apply to the next key with one tap and stay locked with a double tap.
* **Full and split layouts.** The full layout covers the lower half of the screen. The split layout puts the keys in two panels at the sides, for typing with both thumbs while the middle of the screen stays visible.
* **An arrow stick.** Dragging it repeats the arrow keys, faster near the rim. With Fn it sends Home, End, Page Up and Page Down.
* **A control bar.** A small floating button opens a bar to show or hide the keyboard, switch its layout, open the iOS keyboard, reset the zoom and leave the stream. The button can be dragged to either side of the screen.
* **Zoom in both touch modes.** Pinching zooms the stream in trackpad mode too. A minimap shows the visible area and moves it when touched. With the full keyboard open, the stream can be moved up so that its lower part clears the keys.
* **Direct connection.** Choosing a PC from the app icon's quick actions, opening `moonlightdesk://connect?host=NAME`, or running the Connect to PC action from the Shortcuts app starts the stream without stopping at the app list. An app already running on the PC is resumed, otherwise Desktop is started.
* **Liquid Glass.** The floating controls use Liquid Glass. It can be turned off in the app settings, and it follows the Reduce Transparency setting.

Text typed without Ctrl, Alt or Win is sent as text, so it does not depend on the keyboard layout of the PC. Shortcuts are sent as key codes, and the PC layout (ABNT2 or US) is chosen in the app settings.

## Installing

Moonlight Desk requires iOS 26. It is installed with [AltStore](https://altstore.io) from this source:

```
https://github.com/JeanxPereira/moonlight-desk/releases/latest/download/source.json
```

The same file is attached to every [release](https://github.com/JeanxPereira/moonlight-desk/releases), next to the `.ipa`.

## License and credits

Moonlight Desk is licensed under the GPLv3, like the project it is based on. The streaming, pairing and input code is the work of the [Moonlight](https://moonlight-stream.org) contributors. The rest of this file is the README of Moonlight for iOS/tvOS.

# Moonlight iOS/tvOS

[![CI](https://github.com/moonlight-stream/moonlight-ios/actions/workflows/ci.yml/badge.svg)](https://github.com/moonlight-stream/moonlight-ios/actions/workflows/ci.yml)

[Moonlight for iOS/tvOS](https://moonlight-stream.org) is an open source client for [Sunshine](https://github.com/LizardByte/Sunshine) and NVIDIA GameStream. Moonlight for iOS/tvOS allows you to stream your full collection of games and apps from your powerful desktop computer to your iOS device or Apple TV.

Moonlight also has a [PC client](https://github.com/moonlight-stream/moonlight-qt) and [Android client](https://github.com/moonlight-stream/moonlight-android).

Check out [the Moonlight wiki](https://github.com/moonlight-stream/moonlight-docs/wiki) for more detailed project information, setup guide, or troubleshooting steps.

[![Moonlight for iOS and tvOS](https://moonlight-stream.org/images/App_Store_Badge_135x40.svg)](https://apps.apple.com/us/app/moonlight-game-streaming/id1000551566)

## Building
* Install Xcode from the [App Store page](https://apps.apple.com/us/app/xcode/id497799835)
* Run `git clone --recursive https://github.com/moonlight-stream/moonlight-ios.git`
  *  If you've already clone the repo without `--recursive`, run `git submodule update --init --recursive`
* Open Moonlight.xcodeproj in Xcode
* To run on a real device, you will need to locally modify the signing options:
    * Click on "Moonlight" at the top of the left sidebar
    * Click on the "Signing & Capabilities" tab
    * Under "Targets", select "Moonlight" (for iOS/iPadOS) or "Moonlight TV" (for tvOS)
    * In the "Team" dropdown, select your name. If your name doesn't appear, you may need to sign into Xcode with your Apple account.
    * Change the "Bundle Identifier" to something different. You can add your name or some random letters to make it unique.
    * Now you can select your Apple device in the top bar as a target and click the Play button to run.
