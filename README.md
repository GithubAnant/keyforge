# Keyforge

Keyforge is a tiny macOS SwiftUI utility for generating a device-scoped Karabiner-Elements rule for the RAPOO 9010M keyboard.

It does not install a keyboard driver and it does not change global macOS keyboard settings. The app writes one Karabiner complex modification guarded by:

- `vendor_id`
- `product_id`
- optional Bluetooth `device_address`
- `is_keyboard: true`
- `is_built_in_keyboard: false`

Before writing `~/.config/karabiner/karabiner.json`, it creates a timestamped backup beside that file.

## Run

```sh
swift run Keyforge
```

## Build a double-clickable app

```sh
sh scripts/build_app.sh
open dist/Keyforge.app
```

Karabiner-Elements must be installed and running for automatic device detection. If its service is not reachable, open Karabiner-Elements once, approve its macOS permissions, reconnect the keyboard, and refresh inside Keyforge.

## RAPOO 9010M Notes

The RAPOO 9010M is a 78-key multi-mode Bluetooth/2.4 GHz keyboard and mouse combo. RAPOO documents Mac compatibility, Bluetooth 4.0/5.0 support, 12 multimedia hotkeys, and `Fn+Q` for Mac mode.

The physical `Fn` key on many non-Apple keyboards is handled by keyboard firmware. If the keyboard does not send an independent Fn event to macOS, Keyforge cannot remap Fn by itself. It can still remap the normal key events and common media events emitted by the keyboard.
