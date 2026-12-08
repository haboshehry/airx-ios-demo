# AirX iOS demo (SwiftUI, built with xTool)

A native SwiftUI shell of the AirX client: welcome, connect, locations, plans and
account. It talks to the live API (`https://airxway.com`) so the plans and the
country list with flags are real data.

**What it is not:** a VPN. There is no tunnel engine and no `NetworkExtension`
entitlement in this target — that capability is not available to free personal
Apple IDs, and it requires a paid Apple Developer account plus the
`com.apple.developer.networking.networkextension` entitlement.

## Why this instead of the React Native app

xTool compiles Swift packages for iOS and installs them over USB. It does not
build React Native projects, so the RN client in `../` cannot be produced with
it. This demo is a separate, native target that shows the product surface.

## Prerequisites

| Need | Why |
|---|---|
| WSL2 + Ubuntu | xTool runs on Linux; on Windows it uses WSL |
| xTool | `curl -fsSL https://xtool.sh/install.sh \| bash` inside WSL |
| `usbipd-win` (Windows) | to pass the iPhone USB device into WSL |
| Trusted device + Developer Mode | Settings → Privacy & Security → Developer Mode |

## Device passthrough (Windows → WSL)

```powershell
winget install usbipd
usbipd list                       # find the Apple iPhone bus id
usbipd bind   --busid <id>        # once, as admin
usbipd attach --wsl --busid <id>  # every time you reconnect
```

## Build & install

```bash
cd /mnt/c/Users/habos/AccioWork/2026-12-08-17-47-31-494-19c4dc42/vpnapp/app/ios-demo
xtool auth          # sign in with your Apple ID (you type the password)
xtool dev           # builds, signs with your team and installs on the device
```

`xtool dev` needs the device unlocked and trusted; a free Apple ID signs for 7
days per build, so re-run it weekly.

## If you later want the real thing

1. Apple Developer Program (99 USD/year).
2. Enable the Network Extension capability on the App ID.
3. Build the React Native client (`../ios`) with a packet-tunnel provider.
4. Distribute through TestFlight instead of USB installs.
