**Language:** [简体中文](README.zh.md) · [English](README.md) · [日本語](README.ja.md)

**Releases:** [Latest](https://github.com/SashaMC-Minecraft/PixelShooter/releases/latest) · [v2.2](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.2) · [v2.1](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.1) · [v2.0](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v2.0) · [v1.0](https://github.com/SashaMC-Minecraft/PixelShooter/releases/tag/v1.0) · [⚡ One-click Setup](#one-click-setup)

![PixelShooterIcon](icon.png)
# PixelShooter

A zero-dependency Java pixel shooter mini game: single-file source code, chiptune sound effects synthesized at runtime, no external assets, and one-click installers for Windows / macOS / Linux that are ready to play out of the box.

## Gameplay

You pilot a small spaceship and fend off waves of enemy aircraft pouring in from the top of the screen. The longer you survive, the higher your score.

- **5 enemy types**: Grunt (serpentine descent), Dart (fast drifting), Tank (3 HP), Gunner (fires downward), and a **BOSS** that appears every 30 seconds unleashing a three-way bullet storm (its health bar shows at the bottom of the screen)
- **5 power-up drops** with a chance to drop from downed enemies:
  | Icon | Effect |
  | --- | --- |
  | W (yellow) | Weapon upgrade: single shot → double → tri-way spread |
  | R (blue) | Rapid fire for 8 seconds |
  | S (green) | Shield for 10 seconds, immune to collisions and bullets |
  | B (orange) | Screen-clearing bomb, wipes all enemies and enemy bullets |
  | + (pink) | Life +1 (max 5) |
- **Combo system**: consecutive kills raise your score multiplier, up to x4
- **Level progression**: the higher the score, the faster the spawns and the stronger the enemies; BOSS HP scales with the level
- **High-score save**: automatically stored in `~/.pixelshooter_hi.txt` (on Windows, the same file in your user directory)

## Controls

| Key | Action |
| --- | --- |
| ← / → or A / D | Move left / right |
| Space | Fire / start game |
| P or ESC | Pause / resume |
| R | Restart (available anytime: in-game, paused, or after game over) |
| M | Toggle sound |

<a id="one-click-setup"></a>

## ⚡ One-click Setup

Don't want to pick a platform and file yourself? Run the command for your OS — the script **detects your system, reads the latest.yml index and installs the newest build automatically**:

| System | Command |
| --- | --- |
| Windows 10/11 | Download [setup.bat](https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.bat) and double-click it, or in PowerShell: `iwr https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.bat -OutFile setup.bat; .\setup.bat` |
| Linux / macOS | `curl -fsSL https://raw.githubusercontent.com/SashaMC-Minecraft/PixelShooter/main/setup.sh \| bash` |

The scripts read [latest.yml](latest.yml) in the repo root as the download index; if your system has no native package (e.g. Intel Mac), they automatically fall back to the universal JAR.

Manual downloads are described in the next section.

## Download & Install

Go to the [Releases page](https://github.com/SashaMC-Minecraft/PixelShooter/releases/latest) and grab the file for your platform. All installers bundle a Java runtime — **no separate Java installation needed**.

| Platform | File | How to install |
| --- | --- | --- |
| Windows 10/11 (x64) | `PixelShooter-Windows-PatchEXE.zip` | Unzip, then run `PixelShooter\PixelShooter.exe` |
| macOS (Apple Silicon M-series) | `PixelShooter-macOS-AppleSilicon-v2.0.zip` | Unzip, then drag `PixelShooter.app` into Applications |
| macOS (Intel) | Not available | Temporarily unavailable due to build environment limits |
| Linux (Debian / Ubuntu / Deepin) | `pixelshooter_2.0_amd64.deb` | `sudo apt install ./pixelshooter_2.0_amd64.deb` |
| Linux (Fedora / RHEL / openSUSE) | `pixelshooter-2.0-1.x86_64.rpm` | `sudo dnf install ./pixelshooter-2.0-1.x86_64.rpm` |
| Any system with Java 11+ | `PixelShooter-universal.jar` | `java -jar PixelShooter-universal.jar` |

### First launch warnings?

- **macOS**: The app is not notarized by Apple, so the first launch shows "cannot verify developer". Right-click (or two-finger click) the **app icon → Open**, then confirm once; or click "Open Anyway" under System Settings → Privacy & Security.
- **Windows**: The app has no code-signing certificate. If SmartScreen blocks it, click "More info → Run anyway".

### System requirements

- A graphical desktop environment (Windows / macOS / Linux X11 or XWayland); window display is impossible in a pure command-line environment
- If there is no sound card or the audio device is busy, the game mutes itself and keeps running

## Run from source

Only JDK 11 or newer is required (developed and verified on JDK 25):

```bash
git clone https://github.com/SashaMC-Minecraft/PixelShooter.git
cd PixelShooter
javac -encoding UTF-8 -d out src/PixelShooter.java
java -cp out PixelShooter
```

The whole game is one file, `src/PixelShooter.java`. You are welcome to read and modify it.

## Build installers yourself

Use `jpackage` bundled with JDK 16+, for example:

```bash
jar --create --file pkg/PixelShooter.jar --main-class PixelShooter -C out .
jpackage --type app-image --name PixelShooter --app-version 2.0 \
  --input pkg --main-jar PixelShooter.jar --main-class PixelShooter --dest dist
```

Replace `--type` with `msi` (requires the WiX toolset), `deb`, `rpm`, or `dmg` (macOS only) to build the matching installer.

This repository already ships automation in [.github/workflows](.github/workflows): manually run **Build Linux Packages** or **Build macOS Packages** on the Actions page, and the artifacts are published to the latest Release automatically.

## FAQ

- **Window looks blurry**: caused by display scaling; add `-Dsun.java2d.uiScale=1.0` to the launch arguments (installers already include it)
- **Reset the high score**: delete `.pixelshooter_hi.txt` in your user directory and restart
- **Does holding R keep restarting?** No — restart fires once per key press

## License

[MIT](LICENSE) © 2026 SashaMC-Minecraft
